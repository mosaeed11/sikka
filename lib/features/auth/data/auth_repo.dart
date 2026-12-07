import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/storage/app_preferences.dart';
import 'user_model.dart';

/// Repository handling all Supabase Authentication and Profile operations
class AuthRepo {
  final SupabaseClient? _client;

  AuthRepo({SupabaseClient? client})
      : _client = client ?? (SupabaseConfig.isInitialized ? SupabaseConfig.client : null);

  bool get isConnected => _client != null && SupabaseConfig.isInitialized;

  String _normalizeEgyptianDigits(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('0020')) return digits.substring(2);
    if (digits.startsWith('20') && digits.length >= 12) return digits;
    if (digits.length == 11 && digits.startsWith('01')) return '2$digits';
    if (digits.length == 10 && digits.startsWith('1')) return '20$digits';
    return digits.isNotEmpty ? digits : 'user';
  }

  String _phoneToAuthEmail(String phone) {
    return '${_normalizeEgyptianDigits(phone)}@sikka.app';
  }

  bool _isPhoneProviderDisabled(Object error) {
    final msg = error.toString().toLowerCase();
    return msg.contains('phone_provider_disabled') ||
        msg.contains('phone signups are disabled') ||
        msg.contains('phone logins are disabled');
  }

  /// Sign up with phone, password, full name, and role
  Future<UserModel> signUp({
    required String phone,
    required String password,
    required String fullName,
    String? email,
    String role = 'passenger',
  }) async {
    if (!isConnected) {
      debugPrint('ℹ️ AuthRepo: Running in offline/mock mode for signUp');
      return UserModel(
        id: 'user_${DateTime.now().millisecondsSinceEpoch}',
        fullName: fullName,
        phone: phone,
        email: (email != null && email.isNotEmpty) ? email : null,
        role: role,
      );
    }

    try {
      AuthResponse response;
      try {
        response = await _client!.auth.signUp(
          phone: phone,
          password: password,
          data: {
            'full_name': fullName,
            'phone': phone,
            if (email != null && email.isNotEmpty) 'contact_email': email,
            'role': role,
          },
        );
      } catch (e) {
        if (!_isPhoneProviderDisabled(e)) rethrow;
        // Fallback to deterministic phone->email auth when Supabase Phone SMS provider is disabled
        final authEmail = _phoneToAuthEmail(phone);
        response = await _client!.auth.signUp(
          email: authEmail,
          password: password,
          data: {
            'full_name': fullName,
            'phone': phone,
            if (email != null && email.isNotEmpty) 'contact_email': email,
            'role': role,
          },
        );
      }

      final user = response.user;
      if (user == null) {
        throw Exception('فشل إنشاء الحساب، يرجى المحاولة مرة أخرى.');
      }

      // If Email Auto-Confirm is disabled in Supabase Dashboard, session will be null
      if (response.session == null) {
        throw const AuthException(
          'تم إنشاء الحساب في Supabase بنجاح، لكن يلزم إيقاف "Confirm email" من لوحة تحكم Supabase (Authentication > Providers > Email) لتسجيل الدخول مباشرة.',
          code: 'email_confirmation_required',
        );
      }

      // Ensure profile row exists and contains phone/role
      try {
        final profileData = await _client
            .from('profiles')
            .upsert({
              'id': user.id,
              'full_name': fullName,
              'phone': phone,
              if (email != null && email.isNotEmpty) 'email': email,
              'role': role,
            })
            .select()
            .single();

        return UserModel.fromMap(profileData);
      } catch (e) {
        debugPrint('Warning upserting profile after signUp: $e');
      }

      return UserModel(
        id: user.id,
        fullName: fullName,
        phone: phone,
        email: (email != null && email.isNotEmpty) ? email : user.email,
        role: role,
      );
    } catch (e) {
      debugPrint('Error in AuthRepo.signUp: $e');
      rethrow;
    }
  }

  /// Sign in with phone and password
  Future<UserModel> signIn({
    required String phone,
    required String password,
  }) async {
    if (!isConnected) {
      debugPrint('ℹ️ AuthRepo: Running in offline mode for signIn');
      final saved = AppPreferences.getUser();
      return UserModel(
        id: saved?.id ?? 'user_${DateTime.now().millisecondsSinceEpoch}',
        fullName: saved?.fullName ?? 'مستخدم سِكّة',
        phone: phone,
        role: saved?.role ?? 'passenger',
        isCaptainVerified: saved?.isCaptainVerified ?? false,
        captainStatus: saved?.captainStatus ?? 'pending',
      );
    }

    try {
      AuthResponse response;
      try {
        response = await _client!.auth.signInWithPassword(
          phone: phone,
          password: password,
        );
      } catch (e) {
        if (!_isPhoneProviderDisabled(e)) rethrow;
        response = await _client!.auth.signInWithPassword(
          email: _phoneToAuthEmail(phone),
          password: password,
        );
      }

      final user = response.user;
      if (user == null) {
        throw Exception('فشل تسجيل الدخول، تأكد من صحة البيانات.');
      }

      return await getMyProfile(user.id);
    } catch (e) {
      debugPrint('Error in AuthRepo.signIn: $e');
      rethrow;
    }
  }

  /// Verify OTP code sent to phone
  Future<UserModel> verifyOtp({
    required String phone,
    required String token,
  }) async {
    if (!isConnected) {
      final saved = AppPreferences.getUser();
      return UserModel(
        id: saved?.id ?? 'user_${DateTime.now().millisecondsSinceEpoch}',
        fullName: saved?.fullName ?? 'مستخدم سِكّة',
        phone: phone,
        role: saved?.role ?? 'passenger',
        isCaptainVerified: saved?.isCaptainVerified ?? false,
        captainStatus: saved?.captainStatus ?? 'pending',
      );
    }

    try {
      final response = await _client!.auth.verifyOTP(
        phone: phone,
        token: token,
        type: OtpType.sms,
      );

      final user = response.user;
      if (user == null) {
        throw Exception('رمز التحقق غير صحيح أو منتهي الصلاحية.');
      }

      return await getMyProfile(user.id);
    } catch (e) {
      debugPrint('Error in AuthRepo.verifyOtp: $e');
      rethrow;
    }
  }

  /// Fetch user profile by ID
  Future<UserModel> getMyProfile(String userId) async {
    if (!isConnected) {
      final saved = AppPreferences.getUser();
      return saved ??
          UserModel(
            id: userId,
            fullName: 'مستخدم سِكّة',
            role: 'passenger',
            rating: 5.0,
          );
    }

    try {
      final data = await _client!
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();

      if (data == null) {
        return UserModel(id: userId, fullName: 'مستخدم سِكّة');
      }

      return UserModel.fromMap(data);
    } catch (e) {
      debugPrint('Error in AuthRepo.getMyProfile: $e');
      return UserModel(id: userId, fullName: 'مستخدم سِكّة');
    }
  }

  /// Sign out current user session
  Future<void> signOut() async {
    if (isConnected) {
      await _client!.auth.signOut();
    }
  }

  /// Current authenticated user ID (or null)
  String? get currentUserId => isConnected ? _client!.auth.currentUser?.id : null;
}
