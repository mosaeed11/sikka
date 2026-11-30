import 'package:flutter_test/flutter_test.dart';
import 'package:sikka/features/rides/logic/matching_results_cubit.dart';
import 'package:sikka/features/rides/logic/matching_results_state.dart';

final List<MatchedRideItem> _testRides = [
  const MatchedRideItem(
    id: 'ride_1',
    captainName: 'أحمد م.',
    rating: '4.9',
    tripsCount: '(120+ رحلة)',
    fare: 45,
    fareSubtitle: 'أفضل تطابق',
    departureTime: '٠٨:١٥ ص',
    carModel: 'هيونداي إلنترا 2022',
    carPlate: 'أ ب ج ٥٤٣٢',
    pickupLocation: 'شارع ٩',
    etaText: 'يصل ٠٨:٥٠ ص',
    remainingSeats: 2,
    remainingSeatsText: 'باقي كرسيين بس 💺💺',
    badgeText: 'الأقرب لسكتك وميعادك',
    savingsBadgeText: 'توفير ٦٠٪',
    actionText: 'انضم للرحلة مع أحمد',
    isFeatured: true,
  ),
  const MatchedRideItem(
    id: 'ride_2',
    captainName: 'محمود ك.',
    rating: '4.8',
    tripsCount: '(95 رحلة)',
    fare: 40,
    fareSubtitle: 'أوفر سعر',
    departureTime: '٠٨:٣٠ ص',
    carModel: 'نيسان صني 2021',
    carPlate: 'س ص ع ١٢٩٨',
    pickupLocation: 'ميدان فيكتوريا',
    etaText: 'يصل ٠٩:٠٥ ص',
    remainingSeats: 1,
    remainingSeatsText: 'باقي كرسي واحد 💺',
    badgeText: 'أوفر تكلفة',
    savingsBadgeText: 'توفير ٦٥٪',
    actionText: 'انضم للرحلة مع محمود',
    isFeatured: false,
  ),
  const MatchedRideItem(
    id: 'ride_3',
    captainName: 'عمر س.',
    rating: '5.0',
    tripsCount: '(210 رحلة)',
    fare: 50,
    fareSubtitle: 'الأعلى تقييماً',
    departureTime: '٠٨:٤٥ ص',
    carModel: 'تويوتا كورولا 2023',
    carPlate: 'ط ي ر ٨٧٦٥',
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

void main() {
  group('MatchingResultsCubit Tests', () {
    late MatchingResultsCubit cubit;

    setUp(() {
      cubit = MatchingResultsCubit(initialRides: _testRides);
    });

    tearDown(() {
      cubit.close();
    });

    test('initial state loads 3 matched rides with bestMatch filter', () {
      expect(cubit.state.currentFilter, MatchingFilter.bestMatch);
      expect(cubit.state.rides.length, 3);
      expect(cubit.state.rides.first.captainName, 'أحمد م.');
      expect(cubit.state.selectedRideId, isNull);
    });

    test('changeFilter to cheapest sorts rides by fare ascending', () {
      cubit.changeFilter(MatchingFilter.cheapest);
      expect(cubit.state.currentFilter, MatchingFilter.cheapest);
      expect(cubit.state.rides.first.fare, lessThanOrEqualTo(cubit.state.rides.last.fare));
      expect(cubit.state.rides.first.captainName, 'محمود ك.');
    });

    test('changeFilter to topRated sorts rides by rating descending', () {
      cubit.changeFilter(MatchingFilter.topRated);
      expect(cubit.state.currentFilter, MatchingFilter.topRated);
      expect(cubit.state.rides.first.captainName, 'عمر س.');
    });

    test('selectRide updates selectedRideId in state', () {
      cubit.selectRide('ride_1');
      expect(cubit.state.selectedRideId, 'ride_1');

      cubit.selectRide('ride_2');
      expect(cubit.state.selectedRideId, 'ride_2');
    });
  });
}
