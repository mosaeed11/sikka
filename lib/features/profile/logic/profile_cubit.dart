import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/storage/app_preferences.dart';
import '../../auth/data/user_model.dart';
import '../../auth/logic/auth_cubit.dart';
import '../data/profile_repo.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final ProfileRepo _profileRepo;

  ProfileCubit({ProfileRepo? profileRepo, UserModel? initialUser})
      : _profileRepo = profileRepo ?? ProfileRepo(),
        super(
          ProfileState(
            user: initialUser ??
                AuthCubit.currentUserSession ??
                AppPreferences.savedUser ??
                const UserModel(
                  id: 'user_01',
                  fullName: 'محمد سعيد',
                  phone: '01012345678',
                  email: 'mosaeed@sikka.app',
                  role: 'passenger',
                  rating: 4.92,
                  totalRides: 54,
                  status: 'active',
                ),
            isCaptainMode: (initialUser ?? AuthCubit.currentUserSession ?? AppPreferences.savedUser)?.isCaptain ?? false,
          ),
        );

  /// Toggle role between passenger and captain
  Future<void> toggleRole() async {
    final nextMode = !state.isCaptainMode;
    final updatedRole = nextMode ? 'captain' : 'passenger';
    final updatedUser = UserModel(
      id: state.user.id,
      fullName: state.user.fullName,
      phone: state.user.phone,
      email: state.user.email,
      role: updatedRole,
      avatarUrl: state.user.avatarUrl,
      rating: state.user.rating,
      totalRides: state.user.totalRides,
      status: state.user.status,
    );

    AuthCubit().updateActiveProfile(role: updatedRole);
    await AppPreferences.saveUser(updatedUser);

    emit(state.copyWith(
      isCaptainMode: nextMode,
      user: updatedUser,
      message: nextMode
          ? 'تم التحويل إلى وضع الكابتن 🚗'
          : 'تم التحويل إلى وضع الراكب 👤',
    ));
  }

  /// Update full profile data (Full Name and Egyptian Mobile Phone)
  Future<void> updateProfile({String? fullName, String? phone}) async {
    final newName = fullName?.trim() ?? state.user.fullName;
    final newPhone = phone?.trim() ?? state.user.phone;
    if (newName.isEmpty) return;

    emit(state.copyWith(isLoading: true));

    final updatedUser = UserModel(
      id: state.user.id,
      fullName: newName,
      phone: newPhone,
      email: state.user.email,
      role: state.user.role,
      avatarUrl: state.user.avatarUrl,
      rating: state.user.rating,
      totalRides: state.user.totalRides,
      status: state.user.status,
    );

    // Save persistently to SharedPreferences
    await AppPreferences.saveUser(updatedUser);

    // Update in-memory session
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
    emit(state.copyWith(
      message: 'تم تسجيل الخروج بنجاح',
    ));
  }
}
