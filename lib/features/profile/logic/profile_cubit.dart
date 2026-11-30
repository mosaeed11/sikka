import 'package:flutter_bloc/flutter_bloc.dart';
import '../../auth/data/user_model.dart';
import '../data/profile_repo.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final ProfileRepo _profileRepo;

  ProfileCubit({ProfileRepo? profileRepo, UserModel? initialUser})
      : _profileRepo = profileRepo ?? ProfileRepo(),
        super(
          ProfileState(
            user: initialUser ??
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
            isCaptainMode: initialUser?.isCaptain ?? false,
          ),
        );

  /// Toggle role between passenger and captain
  void toggleRole() {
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

    emit(state.copyWith(
      isCaptainMode: nextMode,
      user: updatedUser,
      message: nextMode
          ? 'تم التحويل إلى وضع الكابتن 🚗'
          : 'تم التحويل إلى وضع الراكب 👤',
    ));
  }

  /// Update full name
  Future<void> updateFullName(String newName) async {
    if (newName.trim().isEmpty) return;
    emit(state.copyWith(isLoading: true));
    try {
      final updated = await _profileRepo.updateProfile(
        userId: state.user.id,
        fullName: newName,
      );
      emit(state.copyWith(
        user: updated,
        isLoading: false,
        message: 'تم تحديث الاسم بنجاح',
      ));
    } catch (_) {
      // Fallback local update
      final updatedUser = UserModel(
        id: state.user.id,
        fullName: newName,
        phone: state.user.phone,
        email: state.user.email,
        role: state.user.role,
        avatarUrl: state.user.avatarUrl,
        rating: state.user.rating,
        totalRides: state.user.totalRides,
        status: state.user.status,
      );
      emit(state.copyWith(
        user: updatedUser,
        isLoading: false,
        message: 'تم حفظ الاسم محلياً',
      ));
    }
  }

  /// Logout
  void logout() {
    emit(state.copyWith(
      message: 'تم تسجيل الخروج بنجاح',
    ));
  }
}
