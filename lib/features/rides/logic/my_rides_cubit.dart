import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/ride_model.dart';
import '../data/rides_repo.dart';
import 'my_rides_state.dart';

class MyRidesCubit extends Cubit<MyRidesState> {
  final RidesRepo _ridesRepo;
  RidesRepo get ridesRepo => _ridesRepo;

  MyRidesCubit({RidesRepo? ridesRepo, List<RideModel>? initialUpcoming, List<RideModel>? initialCompleted})
      : _ridesRepo = ridesRepo ?? RidesRepo(),
        super(
          MyRidesState(
            upcomingRides: initialUpcoming ?? const [],
            completedRides: initialCompleted ?? const [],
          ),
        );

  /// Change active tab
  void selectTab(MyRidesTab tab) {
    emit(state.copyWith(selectedTab: tab));
  }

  /// Cancel upcoming ride
  void cancelRide(String rideId) {
    final updatedUpcoming = state.upcomingRides.where((r) => r.id != rideId).toList();
    emit(state.copyWith(
      upcomingRides: updatedUpcoming,
      message: 'تم إلغاء الرحلة بنجاح',
    ));
  }

  /// Load user's rides from Supabase backend
  Future<void> loadUserRides({String? userId}) async {
    try {
      final allRides = await _ridesRepo.searchRides();
      final upcoming = allRides.where((r) => r.status == 'scheduled' || r.status == 'ongoing').toList();
      final completed = allRides.where((r) => r.status == 'completed').toList();

      emit(state.copyWith(
        upcomingRides: upcoming,
        completedRides: completed,
      ));
    } catch (_) {}
  }
}
