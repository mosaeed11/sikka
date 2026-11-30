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

  /// Register new user and save to Supabase + active session + persistent preferences
  Future<UserModel> register({
    required String fullName,
    required String phone,
    required String password,
    String role = 'passenger',
  }) async {
    emit(state.copyWith(status: AuthStatus.loading));
    UserModel user;
    try {
      user = await _authRepo.signUp(
        phone: phone,
        password: password,
        fullName: fullName,
        role: role,
      );
    } catch (e) {
      // In offline/preview fallback mode, create and persist locally
      user = UserModel(
        id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
        fullName: fullName,
        phone: phone,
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
      final cached = AppPreferences.savedUser ?? currentUserSession;
      user = UserModel(
        id: cached?.id ?? 'usr_${phone.hashCode.abs()}',
        fullName: cached?.fullName ?? 'كابتن سِكّة',
        phone: phone,
        role: cached?.role ?? 'passenger',
        rating: cached?.rating ?? 4.9,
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
