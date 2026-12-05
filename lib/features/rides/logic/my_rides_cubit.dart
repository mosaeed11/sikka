import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/storage/app_preferences.dart';
import '../../auth/logic/auth_cubit.dart';
import '../data/ride_model.dart';
import '../data/rides_repo.dart';
import 'my_rides_state.dart';

class MyRidesCubit extends Cubit<MyRidesState> {
  final RidesRepo _ridesRepo;
  RidesRepo get ridesRepo => _ridesRepo;

  MyRidesCubit({
    RidesRepo? ridesRepo,
    List<RideModel>? initialUpcoming,
    List<RideModel>? initialCompleted,
    bool? isCaptain,
  })  : _ridesRepo = ridesRepo ?? RidesRepo(),
        super(
          MyRidesState(
            upcomingRides: initialUpcoming ?? const [],
            completedRides: initialCompleted ?? const [],
            isCaptain: isCaptain ??
                (AuthCubit.currentUserSession ?? AppPreferences.savedUser)?.isCaptain ??
                false,
          ),
        ) {
    if (initialUpcoming == null && initialCompleted == null) {
      loadUserRides();
    }
  }

  /// Change active tab
  void selectTab(MyRidesTab tab) {
    emit(state.copyWith(selectedTab: tab));
  }

  /// Cancel upcoming ride
  Future<void> cancelRide(String rideId) async {
    await _ridesRepo.cancelRide(rideId);
    if (isClosed) return;
    final updatedUpcoming = state.upcomingRides.where((r) => r.id != rideId).toList();
    emit(state.copyWith(
      upcomingRides: updatedUpcoming,
      message: 'تم إلغاء الرحلة بنجاح',
    ));
  }

  /// Load user's rides from Supabase backend (Captain created rides or Passenger bookings)
  Future<void> loadUserRides({String? userId, bool? asCaptain}) async {
    final user = AuthCubit.currentUserSession ?? AppPreferences.savedUser;
    final captainMode = asCaptain ?? user?.isCaptain ?? state.isCaptain;
    final effectiveId = userId ??
        user?.id ??
        SupabaseConfig.currentUserId ??
        (captainMode ? 'captain_1' : 'user_01');

    emit(state.copyWith(isLoading: true, isCaptain: captainMode));

    try {
      final allRides = captainMode
          ? await _ridesRepo.getCaptainAllRides(effectiveId)
          : await _ridesRepo.getPassengerBookedRides(effectiveId);

      if (isClosed) return;

      final upcoming = allRides
          .where((r) => r.status == 'scheduled' || r.status == 'ongoing')
          .toList();
      final completed = allRides
          .where((r) => r.status == 'completed' || r.status == 'cancelled')
          .toList();

      emit(state.copyWith(
        upcomingRides: upcoming,
        completedRides: completed,
        isCaptain: captainMode,
        isLoading: false,
      ));
    } catch (_) {
      if (!isClosed) {
        emit(state.copyWith(isLoading: false));
      }
    }
  }
}
