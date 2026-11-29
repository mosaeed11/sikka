import 'package:flutter_test/flutter_test.dart';
import 'package:sikka/features/rides/logic/matching_results_cubit.dart';
import 'package:sikka/features/rides/logic/matching_results_state.dart';

void main() {
  group('MatchingResultsCubit Tests', () {
    late MatchingResultsCubit cubit;

    setUp(() {
      cubit = MatchingResultsCubit();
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
