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

  /// Sign up with phone, password, full name, and role
  Future<UserModel> signUp({
    required String phone,
    required String password,
    required String fullName,
    String role = 'passenger',
  }) async {
    if (!isConnected) {
      debugPrint('ℹ️ AuthRepo: Running in offline/mock mode for signUp');
      return UserModel(
        id: 'mock_user_${DateTime.now().millisecondsSinceEpoch}',
        fullName: fullName,
        phone: phone,
        role: role,
      );
    }

    try {
      final response = await _client!.auth.signUp(
        phone: phone,
        password: password,
        data: {
          'full_name': fullName,
          'role': role,
        },
      );

      final user = response.user;
      if (user == null) {
        throw Exception('فشل إنشاء الحساب، يرجى المحاولة مرة أخرى.');
      }

      // Ensure profile row exists
      final profileData = await _client
          .from('profiles')
          .upsert({
            'id': user.id,
            'full_name': fullName,
            'phone': phone,
            'role': role,
          })
          .select()
          .single();

      return UserModel.fromMap(profileData);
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
      final response = await _client!.auth.signInWithPassword(
        phone: phone,
        password: password,
      );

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
            phone: '01012345678',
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
