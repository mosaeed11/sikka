import 'dart:math' as math;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/services/road_routing_service.dart';
import '../../../core/storage/app_preferences.dart';
import '../../../core/utils/egyptian_locations.dart';
import '../../../core/utils/sikka_pricing_calculator.dart';
import '../data/rides_repo.dart';
import 'matching_results_state.dart';

class MatchingResultsCubit extends Cubit<MatchingResultsState> {
  final RidesRepo _ridesRepo;

  MatchingResultsCubit({
    RidesRepo? ridesRepo,
    String? pickupQuery,
    String? dropoffQuery,
    int seats = 1,
  })  : _ridesRepo = ridesRepo ?? RidesRepo(),
        super(const MatchingResultsState()) {
    if (pickupQuery != null || dropoffQuery != null) {
      searchLiveRides(pickup: pickupQuery, dropoff: dropoffQuery, seats: seats);
    } else {
      loadMatches();
    }
  }

  static const List<MatchedRideItem> defaultRides = [
    MatchedRideItem(
      id: 'ride_1',
      captainName: 'أحمد م.',
      rating: '4.9',
      tripsCount: '(120+ رحلة)',
      carModel: 'هيونداي إلنترا 2022',
      carPlate: 'أ ب ج ٥٤٣٢',
      fare: 45,
      fareSubtitle: 'أفضل تطابق',
      departureTime: '٠٨:١٥ ص',
      pickupLocation: 'شارع ٩',
      etaText: 'يصل ٠٨:٥٠ ص',
      remainingSeats: 2,
      remainingSeatsText: 'باقي كرسيين بس 💺💺',
      badgeText: 'الأقرب لسكتك وميعادك',
      savingsBadgeText: 'توفير ٦٠٪',
      actionText: 'انضم للرحلة مع أحمد',
      isFeatured: true,
    ),
    MatchedRideItem(
      id: 'ride_2',
      captainName: 'محمود ك.',
      rating: '4.8',
      tripsCount: '(95 رحلة)',
      carModel: 'نيسان صني 2021',
      carPlate: 'س ص ع ١٢٩٨',
      fare: 40,
      fareSubtitle: 'أوفر سعر',
      departureTime: '٠٨:٣٠ ص',
      pickupLocation: 'ميدان فيكتوريا',
      etaText: 'يصل ٠٩:٠٥ ص',
      remainingSeats: 1,
      remainingSeatsText: 'باقي كرسي واحد 💺',
      badgeText: 'أوفر تكلفة',
      savingsBadgeText: 'توفير ٦٥٪',
      actionText: 'انضم للرحلة مع محمود',
      isFeatured: false,
    ),
    MatchedRideItem(
      id: 'ride_3',
      captainName: 'عمر س.',
      rating: '5.0',
      tripsCount: '(210 رحلة)',
      carModel: 'تويوتا كورولا 2023',
      carPlate: 'ط ي ر ٨٧٦٥',
      fare: 50,
      fareSubtitle: 'الأعلى تقييماً',
      departureTime: '٠٨:٤٥ ص',
      pickupLocation: 'مترو ثكنات المعادي',
      etaText: 'يصل ٠٩:٢٠ ص',
      remainingSeats: 3,
      remainingSeatsText: 'باقي ٣ كراسي 💺',
      badgeText: 'كابتن مميز',
      savingsBadgeText: 'توفير ٥٥٪',
      actionText: 'انضم للرحلة مع عمر',
      isFeatured: false,
    ),
  ];

  /// Load initial mock rides
  void loadMatches() {
    emit(state.copyWith(rides: defaultRides, isLoading: false));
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

      if (liveRides.isNotEmpty) {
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
              tripsCount: '(100+ رحلة)',
              carModel: 'سيارة معتمدة',
              carPlate: 'س ك ة ١٢٣٤',
              fare: ride.seatPrice.round(),
              fareSubtitle: 'أفضل تطابق',
              departureTime: '$displayHour:$minute $period',
              pickupLocation: ride.pickupTitle,
              etaText: 'يصل قريباً',
              remainingSeats: ride.availableSeats,
              remainingSeatsText: 'باقي ${ride.availableSeats} مقاعد 💺',
              badgeText: 'متاح الآن',
              savingsBadgeText: 'توفير ٦٠٪',
              actionText: 'انضم للرحلة مع ${ride.captainName.split(' ').first}',
              isFeatured: mappedRides.isEmpty,
            ),
          );
        }
      }

      // If no created rides in DB, generate dynamic matching captains based on the requested route and Sikka pricing formula
      if (mappedRides.isEmpty) {
        mappedRides.addAll(_generateDynamicCaptainsForRoute(
          pickup: pickup,
          dropoff: dropoff,
          seats: seats,
        ));
      }

      emit(state.copyWith(
        isLoading: false,
        rides: mappedRides,
      ));
    } catch (_) {
      emit(state.copyWith(
        isLoading: false,
        rides: defaultRides,
      ));
    }
  }

  List<MatchedRideItem> _generateDynamicCaptainsForRoute({
    String? pickup,
    String? dropoff,
    int seats = 1,
  }) {
    if (pickup == null || dropoff == null || pickup.isEmpty || dropoff.isEmpty) {
      return defaultRides;
    }

    final pLoc = EgyptianLocations.resolveLocation(pickup, isDropoff: false);
    final dLoc = EgyptianLocations.resolveLocation(dropoff, isDropoff: true);
    final roadResult = RoadRoutingService.instance.generateFallbackRoadRoute(
      LatLng(pLoc.lat, pLoc.lng),
      LatLng(dLoc.lat, dLoc.lng),
    );

    final isSummer = AppPreferences.season == 'summer';
    final baseFare = SikkaPricingCalculator.calculateFare(
      distanceKm: roadResult.distanceKm,
      season: isSummer ? SikkaSeason.summer : SikkaSeason.winter,
    ).round();

    final pickupShort = pickup.split('—').first.trim();

    return [
      MatchedRideItem(
        id: 'dyn_ride_1',
        captainName: 'أحمد م.',
        rating: '4.9',
        tripsCount: '(120+ رحلة)',
        carModel: 'هيونداي إلنترا 2022',
        carPlate: 'أ ب ج ٥٤٣٢',
        fare: baseFare,
        fareSubtitle: 'أفضل تطابق',
        departureTime: '٠٨:١٥ ص',
        pickupLocation: pickupShort,
        etaText: 'يصل في موعدك',
        remainingSeats: math.max(seats, 2),
        remainingSeatsText: 'باقي كرسيين بس 💺💺',
        badgeText: 'الأقرب لسكتك وميعادك',
        savingsBadgeText: 'توفير ٦٠٪',
        actionText: 'انضم للرحلة مع أحمد',
        isFeatured: true,
      ),
      MatchedRideItem(
        id: 'dyn_ride_2',
        captainName: 'محمود ك.',
        rating: '4.8',
        tripsCount: '(95 رحلة)',
        carModel: 'نيسان صني 2021',
        carPlate: 'س ص ع ١٢٩٨',
        fare: math.max(15, baseFare - 5),
        fareSubtitle: 'أوفر سعر',
        departureTime: '٠٨:٣٠ ص',
        pickupLocation: pickupShort,
        etaText: 'يصل في موعدك',
        remainingSeats: math.max(seats, 1),
        remainingSeatsText: 'باقي كرسي واحد 💺',
        badgeText: 'أوفر تكلفة',
        savingsBadgeText: 'توفير ٦٥٪',
        actionText: 'انضم للرحلة مع محمود',
        isFeatured: false,
      ),
      MatchedRideItem(
        id: 'dyn_ride_3',
        captainName: 'عمر س.',
        rating: '5.0',
        tripsCount: '(210 رحلة)',
        carModel: 'تويوتا كورولا 2023',
        carPlate: 'ط ي ر ٨٧٦٥',
        fare: baseFare + 5,
        fareSubtitle: 'الأعلى تقييماً',
        departureTime: '٠٨:٤٥ ص',
        pickupLocation: pickupShort,
        etaText: 'يصل في موعدك',
        remainingSeats: 3,
        remainingSeatsText: 'باقي ٣ كراسي 💺',
        badgeText: 'كابتن مميز',
        savingsBadgeText: 'توفير ٥٥٪',
        actionText: 'انضم للرحلة مع عمر',
        isFeatured: false,
      ),
    ];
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
      case MatchingFilter.bestMatch:
        sortedList = List.from(defaultRides);
        break;
    }
    emit(state.copyWith(
      currentFilter: filter,
      rides: sortedList,
    ));
  }

  /// Select a specific ride card
  void selectRide(String rideId) {
    emit(state.copyWith(selectedRideId: rideId));
  }
}
