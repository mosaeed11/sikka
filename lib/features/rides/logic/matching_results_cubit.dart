import 'package:flutter_bloc/flutter_bloc.dart';
import 'matching_results_state.dart';

class MatchingResultsCubit extends Cubit<MatchingResultsState> {
  MatchingResultsCubit() : super(const MatchingResultsState()) {
    loadMatches();
  }

  static const List<MatchedRideItem> _defaultRides = [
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
    emit(state.copyWith(rides: _defaultRides));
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
        sortedList = List.from(_defaultRides);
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
