import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/storage/app_preferences.dart';
import '../../auth/logic/auth_cubit.dart';
import '../../auth/logic/register_ui_state.dart';
import 'profile_ui_state.dart';

class ProfileUiCubit extends Cubit<ProfileUiState> {
  ProfileUiCubit({SikkaUserRole initialRole = SikkaUserRole.captain})
      : super(
          ProfileUiState(
            activeRole: initialRole,
            fullName: (AuthCubit.currentUserSession ?? AppPreferences.savedUser)?.fullName ?? '',
            phoneNumber: (AuthCubit.currentUserSession ?? AppPreferences.savedUser)?.phone ?? '',
            rating: (AuthCubit.currentUserSession ?? AppPreferences.savedUser)?.rating ?? 5.0,
            totalRides: (AuthCubit.currentUserSession ?? AppPreferences.savedUser)?.totalRides ?? 0,
            isCaptainApproved: (AuthCubit.currentUserSession ?? AppPreferences.savedUser)?.isCaptainVerified ?? false,
          ),
        );

  void switchRole(SikkaUserRole role) {
    emit(state.copyWith(activeRole: role));
  }

  void updateName(String name) {
    emit(state.copyWith(fullName: name));
  }
}
