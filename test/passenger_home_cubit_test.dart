import 'package:flutter_test/flutter_test.dart';
import 'package:sikka/features/rides/logic/passenger_home_cubit.dart';

void main() {
  group('PassengerHomeCubit Tests', () {
    late PassengerHomeCubit cubit;

    setUp(() {
      cubit = PassengerHomeCubit();
    });

    tearDown(() {
      cubit.close();
    });

    test('initial state loads upcoming ride and previous rides', () {
      expect(cubit.state.currentNavIndex, 0);
      expect(cubit.state.destinationQuery, isEmpty);
      expect(cubit.state.selectedQuickChip, isEmpty);
      expect(cubit.state.upcomingRide, isNotNull);
      expect(cubit.state.upcomingRide!.captainName, 'كابتن محمود عادل');
      expect(cubit.state.previousRides, isNotEmpty);
      expect(cubit.state.isLoading, isFalse);
    });

    test('changeNavIndex updates currentNavIndex', () {
      cubit.changeNavIndex(2);
      expect(cubit.state.currentNavIndex, 2);

      cubit.changeNavIndex(1);
      expect(cubit.state.currentNavIndex, 1);
    });

    test('updateDestinationQuery updates destinationQuery', () {
      cubit.updateDestinationQuery('التجمع الخامس');
      expect(cubit.state.destinationQuery, 'التجمع الخامس');
    });

    test('selectQuickDestination updates selectedQuickChip and destinationQuery', () {
      cubit.selectQuickDestination('الشيخ زايد');
      expect(cubit.state.selectedQuickChip, 'الشيخ زايد');
      expect(cubit.state.destinationQuery, 'الشيخ زايد');
    });
  });
}
