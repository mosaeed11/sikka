import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/storage/app_preferences.dart';
import '../../auth/logic/auth_cubit.dart';
import '../data/rides_repo.dart';
import 'passenger_home_state.dart';

class PassengerHomeCubit extends Cubit<PassengerHomeState> {
  final RidesRepo _ridesRepo;

  PassengerHomeCubit({RidesRepo? ridesRepo})
      : _ridesRepo = ridesRepo ?? RidesRepo(),
        super(const PassengerHomeState()) {
    loadHomeData();
  }

  /// Change bottom navigation index
  void changeNavIndex(int index) {
    emit(state.copyWith(currentNavIndex: index));
  }

  /// Update pickup starting point query text
  void updatePickupQuery(String query) {
    emit(state.copyWith(pickupQuery: query));
  }

  /// Update destination search query text
  void updateDestinationQuery(String query) {
    emit(state.copyWith(destinationQuery: query));
  }

  /// Swap pickup and destination locations
  void swapQueries() {
    final currentPickup = state.pickupQuery;
    final currentDest = state.destinationQuery.isEmpty ? 'التجمع الخامس — شارع التسعين' : state.destinationQuery;
    emit(state.copyWith(
      pickupQuery: currentDest,
      destinationQuery: currentPickup,
    ));
  }

  /// Select one of the quick destination chips
  void selectQuickDestination(String destination) {
    emit(state.copyWith(
      selectedQuickChip: destination,
      destinationQuery: destination,
    ));
  }

  /// Load initial real data for passenger home view
  void loadHomeData() {
    emit(state.copyWith(
      isLoading: false,
      upcomingRide: null,
      previousRides: const [],
    ));
    fetchLiveRides();
  }

  /// Fetch live data from Supabase backend
  Future<void> fetchLiveRides() async {
    emit(state.copyWith(isLoading: true));
    try {
      final user = AuthCubit.currentUserSession ?? AppPreferences.savedUser;
      final userId = user?.id ?? SupabaseConfig.currentUserId ?? '';

      final nearbyRides = await _ridesRepo.searchRides();
      final bookedRides = userId.isNotEmpty
          ? await _ridesRepo.getPassengerBookedRides(userId)
          : const [];

      if (isClosed) return;

      final activeUpcoming = bookedRides
          .where((r) => r.status == 'scheduled' || r.status == 'ongoing')
          .toList();
      final completedList = bookedRides
          .where((r) => r.status == 'completed')
          .toList();

      UpcomingRideInfo? upcomingInfo;
      if (activeUpcoming.isNotEmpty) {
        final firstRide = activeUpcoming.first;
        final hour = firstRide.departureTime.hour;
        final minute = firstRide.departureTime.minute.toString().padLeft(2, '0');
        final period = hour >= 12 ? 'م' : 'ص';
        final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);

        upcomingInfo = UpcomingRideInfo(
          id: firstRide.id,
          captainName: firstRide.captainName,
          captainPhone: '',
          captainRating: firstRide.captainRating.toStringAsFixed(1),
          carModel: firstRide.carModel.isNotEmpty ? firstRide.carModel : 'سيارة معتمدة',
          carColor: firstRide.carColor,
          carPlate: firstRide.carPlate,
          departureTime: '$displayHour:$minute $period',
          from: firstRide.pickupTitle,
          to: firstRide.dropoffTitle,
          fare: firstRide.seatPrice.round(),
          status: 'مؤكدة',
        );
      }

      final previousInfo = completedList
          .map((r) => PreviousRideInfo(
                destination: r.dropoffTitle,
                date: '${r.departureTime.day}/${r.departureTime.month}',
                fare: r.seatPrice.round(),
                captainName: r.captainName,
              ))
          .toList();

      emit(state.copyWith(
        isLoading: false,
        upcomingRide: upcomingInfo,
        previousRides: previousInfo,
        activeNearbyRides: nearbyRides,
      ));
    } catch (_) {
      if (!isClosed) {
        emit(state.copyWith(
          isLoading: false,
          upcomingRide: null,
          previousRides: const [],
          activeNearbyRides: const [],
        ));
      }
    }
  }
}
