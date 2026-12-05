import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/storage/app_preferences.dart';
import '../../auth/data/user_model.dart';
import '../../auth/logic/auth_cubit.dart';
import '../../captain/data/captain_repo.dart';
import '../data/profile_repo.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final ProfileRepo _profileRepo;
  final CaptainRepo _captainRepo;

  ProfileCubit({
    ProfileRepo? profileRepo,
    CaptainRepo? captainRepo,
    UserModel? initialUser,
  })  : _profileRepo = profileRepo ?? ProfileRepo(),
        _captainRepo = captainRepo ?? CaptainRepo(),
        super(
          ProfileState(
            user: initialUser ??
                AuthCubit.currentUserSession ??
                AppPreferences.savedUser ??
                const UserModel(
                  id: '',
                  fullName: 'مستخدم سِكّة',
                  role: 'passenger',
                  rating: 5.0,
                  totalRides: 0,
                  status: 'active',
                ),
            isCaptainMode: (initialUser ?? AuthCubit.currentUserSession ?? AppPreferences.savedUser)?.isCaptain ?? false,
            isVerified: (initialUser ?? AuthCubit.currentUserSession ?? AppPreferences.savedUser)?.isCaptainVerified ?? false,
          ),
        ) {
    loadProfileDetails();
  }

  /// Load captain vehicle details from Supabase for the active user
  Future<void> loadProfileDetails() async {
    final uid = state.user.id.isNotEmpty
        ? state.user.id
        : (AuthCubit.currentUserSession?.id ?? AppPreferences.savedUser?.id ?? SupabaseConfig.currentUserId ?? '');
    if (uid.isEmpty) return;

    try {
      final vehicle = await _captainRepo.getMyVehicle(uid);
      if (isClosed) return;
      emit(state.copyWith(
        vehicle: vehicle,
        isVerified: state.user.isCaptainVerified || (vehicle?.isApproved ?? false),
      ));
    } catch (_) {}
  }

  /// Check whether current user is verified as a Captain
  Future<bool> checkCaptainVerified() async {
    final uid = state.user.id.isNotEmpty
        ? state.user.id
        : (AuthCubit.currentUserSession?.id ?? AppPreferences.savedUser?.id ?? '');

    if (uid.isEmpty) return false;

    if (state.user.isCaptainVerified || state.user.captainStatus == 'approved') {
      return true;
    }

    final verified = await _captainRepo.isCaptainVerified(uid);
    if (isClosed) return verified;

    if (verified) {
      final updatedUser = state.user.copyWith(
        isCaptainVerified: true,
        captainStatus: 'approved',
      );
      emit(state.copyWith(user: updatedUser, isVerified: true));
      await AppPreferences.saveUser(updatedUser);
      return true;
    }

    return false;
  }

  /// Toggle role between passenger and captain (verifies captain status first)
  Future<bool> toggleRole({bool force = false}) async {
    final nextMode = !state.isCaptainMode;

    if (nextMode && !force) {
      final isVerified = await checkCaptainVerified();
      if (isClosed) return false;
      if (!isVerified) {
        emit(state.copyWith(
          message: 'عذراً، لم يتم التحقق من حسابك ككابتن بعد.',
        ));
        return false;
      }
    }

    final updatedRole = nextMode ? 'captain' : 'passenger';
    final updatedUser = state.user.copyWith(
      role: updatedRole,
    );

    AuthCubit().updateActiveProfile(role: updatedRole);
    await AppPreferences.saveUser(updatedUser);
    if (isClosed) return true;

    emit(state.copyWith(
      isCaptainMode: nextMode,
      user: updatedUser,
      message: nextMode
          ? 'تم التحويل إلى وضع الكابتن 🚗'
          : 'تم التحويل إلى وضع الراكب 👤',
    ));
    return true;
  }

  /// Update full profile data (Full Name and Egyptian Mobile Phone)
  Future<void> updateProfile({String? fullName, String? phone}) async {
    final newName = fullName?.trim() ?? state.user.fullName;
    final newPhone = phone?.trim() ?? state.user.phone;
    if (newName.isEmpty) return;

    emit(state.copyWith(isLoading: true));

    final updatedUser = state.user.copyWith(
      fullName: newName,
      phone: newPhone,
    );

    await AppPreferences.saveUser(updatedUser);
    AuthCubit().updateActiveProfile(
      fullName: newName,
      phone: newPhone,
    );

    try {
      await _profileRepo.updateProfile(
        userId: state.user.id,
        fullName: newName,
        phone: newPhone,
      );
    } catch (_) {}

    if (isClosed) return;
    emit(state.copyWith(
      user: updatedUser,
      isLoading: false,
      message: 'تم حفظ البيانات بنجاح',
    ));
  }

  /// Update full name
  Future<void> updateFullName(String newName) async {
    await updateProfile(fullName: newName);
  }

  /// Update phone number
  Future<void> updatePhone(String newPhone) async {
    await updateProfile(phone: newPhone);
  }

  /// Logout
  Future<void> logout() async {
    await AppPreferences.clearUser();
    AuthCubit().signOut();
    if (isClosed) return;
    emit(state.copyWith(
      message: 'تم تسجيل الخروج بنجاح',
    ));
  }
}
