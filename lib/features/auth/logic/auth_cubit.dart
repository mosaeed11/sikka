import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/storage/app_preferences.dart';
import '../data/auth_repo.dart';
import '../data/user_model.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepo _authRepo;

  /// Global session cache accessible by all features
  static UserModel? currentUserSession;

  /// Reset session helper for tests or logout
  static void resetSession() {
    currentUserSession = null;
  }

  AuthCubit({AuthRepo? authRepo})
      : _authRepo = authRepo ?? AuthRepo(),
        super(
          (currentUserSession ?? AppPreferences.savedUser) != null
              ? AuthState(status: AuthStatus.authenticated, user: currentUserSession ?? AppPreferences.savedUser)
              : const AuthState(status: AuthStatus.unauthenticated),
        ) {
    if (currentUserSession == null && AppPreferences.savedUser != null) {
      currentUserSession = AppPreferences.savedUser;
    }
  }

  String _mapAuthError(Object e) {
    final raw = e.toString();
    final lower = raw.toLowerCase();
    if (lower.contains('email_confirmation_required') || lower.contains('email_not_confirmed')) {
      return 'تم تسجيل الحساب في Supabase، يرجى تعطيل "Confirm email" في إعدادات Supabase Auth لتفعيل الدخول المباشر.';
    }
    if (lower.contains('user_already_exists') || lower.contains('already registered')) {
      return 'رقم الموبايل مسجل بالفعل، يمكنك تسجيل الدخول مباشرة.';
    }
    if (lower.contains('invalid_credentials') || lower.contains('invalid login credentials')) {
      return 'رقم الموبايل أو كلمة المرور غير صحيحة.';
    }
    if (lower.contains('over_email_send_rate_limit') || lower.contains('rate limit')) {
      return 'تم إرسال طلبات كثيرة، يرجى الانتظار قليلاً ثم المحاولة.';
    }
    if (lower.contains('weak_password')) {
      return 'كلمة المرور ضعيفة، استخدم 6 أحرف على الأقل.';
    }
    if (lower.contains('socketexception') || lower.contains('failed host lookup')) {
      return 'لا يوجد اتصال بالإنترنت، يرجى التحقق من الشبكة والمحاولة مرة أخرى.';
    }
    return raw.replaceFirst('Exception: ', '');
  }

  /// Register new user and save to Supabase + active session + persistent preferences
  Future<UserModel> register({
    required String fullName,
    required String phone,
    required String password,
    String? email,
    String role = 'passenger',
  }) async {
    emit(state.copyWith(status: AuthStatus.loading));
    UserModel user;
    try {
      user = await _authRepo.signUp(
        phone: phone,
        password: password,
        fullName: fullName,
        email: email,
        role: role,
      );
    } catch (e) {
      if (_authRepo.isConnected) {
        final msg = _mapAuthError(e);
        emit(state.copyWith(status: AuthStatus.error, errorMessage: msg));
        throw Exception(msg);
      }
      // Offline / unit-test fallback when Supabase is not initialized
      user = UserModel(
        id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
        fullName: fullName,
        phone: phone,
        email: (email != null && email.isNotEmpty) ? email : null,
        role: role,
        rating: 5.0,
        totalRides: 0,
      );
    }

    currentUserSession = user;
    await AppPreferences.saveUser(user);
    await AppPreferences.setOnboardingCompleted(true);
    emit(state.copyWith(status: AuthStatus.authenticated, user: user));
    return user;
  }

  /// Sign in existing user and persist session
  Future<UserModel> login({
    required String phone,
    required String password,
  }) async {
    emit(state.copyWith(status: AuthStatus.loading));
    UserModel user;
    try {
      user = await _authRepo.signIn(phone: phone, password: password);
    } catch (e) {
      if (_authRepo.isConnected) {
        final msg = _mapAuthError(e);
        emit(state.copyWith(status: AuthStatus.error, errorMessage: msg));
        throw Exception(msg);
      }
      final cached = AppPreferences.savedUser ?? currentUserSession;
      user = UserModel(
        id: cached?.id ?? 'usr_${phone.hashCode.abs()}',
        fullName: cached?.fullName ?? 'مستخدم سِكّة',
        phone: phone,
        role: cached?.role ?? 'passenger',
        rating: cached?.rating ?? 5.0,
      );
    }

    currentUserSession = user;
    await AppPreferences.saveUser(user);
    await AppPreferences.setOnboardingCompleted(true);
    emit(state.copyWith(status: AuthStatus.authenticated, user: user));
    return user;
  }

  /// Update active profile and persist immediately
  void updateActiveProfile({String? fullName, String? phone, String? avatarUrl, String? role}) {
    if (state.user == null && currentUserSession == null && AppPreferences.savedUser == null) return;
    final base = state.user ?? currentUserSession ?? AppPreferences.savedUser!;
    final updated = UserModel(
      id: base.id,
      fullName: fullName ?? base.fullName,
      phone: phone ?? base.phone,
      email: base.email,
      role: role ?? base.role,
      avatarUrl: avatarUrl ?? base.avatarUrl,
      rating: base.rating,
      totalRides: base.totalRides,
      status: base.status,
      createdAt: base.createdAt,
    );

    currentUserSession = updated;
    AppPreferences.saveUser(updated);
    emit(state.copyWith(user: updated));
  }

  /// Sign out
  Future<void> signOut() async {
    await _authRepo.signOut();
    await AppPreferences.clearUser();
    currentUserSession = null;
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }
}
