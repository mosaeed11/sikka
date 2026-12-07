import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/rides_repo.dart';
import 'matching_results_state.dart';

class MatchingResultsCubit extends Cubit<MatchingResultsState> {
  final RidesRepo _ridesRepo;

  MatchingResultsCubit({
    RidesRepo? ridesRepo,
    String? pickupQuery,
    String? dropoffQuery,
    int seats = 1,
    List<MatchedRideItem>? initialRides,
  })  : _ridesRepo = ridesRepo ?? RidesRepo(),
        super(MatchingResultsState(rides: initialRides ?? const [])) {
    if (initialRides == null && (pickupQuery != null || dropoffQuery != null)) {
      searchLiveRides(pickup: pickupQuery, dropoff: dropoffQuery, seats: seats);
    }
  }

  /// Load matches
  void loadMatches({String? pickup, String? dropoff, int seats = 1}) {
    searchLiveRides(pickup: pickup, dropoff: dropoff, seats: seats);
  }

  /// Search and load live matching rides from Supabase backend
  Future<void> searchLiveRides({String? pickup, String? dropoff, int seats = 1}) async {
    emit(state.copyWith(isLoading: true));
    try {
      final liveRides = await _ridesRepo.searchRides(
        pickupQuery: pickup,
        dropoffQuery: dropoff,
        seatsRequired: seats,
      );

      final List<MatchedRideItem> mappedRides = [];

      for (final ride in liveRides) {
        final hour = ride.departureTime.hour;
        final minute = ride.departureTime.minute.toString().padLeft(2, '0');
        final period = hour >= 12 ? 'م' : 'ص';
        final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);

        mappedRides.add(
          MatchedRideItem(
            id: ride.id,
            captainName: ride.captainName,
            rating: ride.captainRating.toStringAsFixed(1),
            tripsCount: 'كابتن موثق',
            carModel: ride.carModel.isNotEmpty ? ride.carModel : 'سيارة معتمدة',
            carPlate: ride.carPlate,
            fare: ride.seatPrice.round(),
            fareSubtitle: 'سعر المقعد',
            departureTime: '$displayHour:$minute $period',
            pickupLocation: ride.pickupTitle,
            etaText: 'يصل في موعده',
            remainingSeats: ride.availableSeats,
            remainingSeatsText: 'باقي ${ride.availableSeats} مقاعد 💺',
            badgeText: 'متاح الآن',
            savingsBadgeText: 'توفير ٦٠٪',
            actionText: 'انضم للرحلة مع ${ride.captainName.split(' ').first}',
            isFeatured: mappedRides.isEmpty,
          ),
        );
      }

      emit(state.copyWith(
        isLoading: false,
        rides: mappedRides,
      ));
    } catch (_) {
      emit(state.copyWith(
        isLoading: false,
        rides: const [],
      ));
    }
  }

  /// Select a ride by ID
  void selectRide(String rideId) {
    emit(state.copyWith(selectedRideId: rideId));
  }

  /// Change sorting/filter (e.g. cheapest, fastest, topRated, bestMatch)
  void changeFilter(MatchingFilter filter) {
    List<MatchedRideItem> sortedList = List.from(state.rides);
    switch (filter) {
      case MatchingFilter.cheapest:
        sortedList.sort((a, b) => a.fare.compareTo(b.fare));
        break;
      case MatchingFilter.topRated:
        sortedList.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case MatchingFilter.fastest:
        sortedList.sort((a, b) => a.departureTime.compareTo(b.departureTime));
        break;
      case MatchingFilter.bestMatch:
        break;
    }

    emit(state.copyWith(
      currentFilter: filter,
      rides: sortedList,
    ));
  }
}
