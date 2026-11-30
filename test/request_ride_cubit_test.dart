import 'package:flutter_test/flutter_test.dart';
import 'package:sikka/features/rides/logic/request_ride_cubit.dart';

void main() {
  group('RequestRideCubit Tests', () {
    late RequestRideCubit cubit;

    setUp(() {
      cubit = RequestRideCubit();
    });

    tearDown(() {
      cubit.close();
    });

    test('initial state has default timing and 1 passenger', () {
      expect(cubit.state.isInstant, isTrue);
      expect(cubit.state.passengerCount, 1);
      expect(cubit.state.pickupAddress, 'المعادي — ميدان الحرية');
      expect(cubit.state.dropoffAddress, 'التجمع الخامس — كونكورد بلازا');
      expect(cubit.state.farePerSeat, 45);
      expect(cubit.state.totalEstimatedFare, 45);
    });

    test('setTimingMode updates isInstant', () {
      cubit.setTimingMode(isInstant: false);
      expect(cubit.state.isInstant, isFalse);

      cubit.setTimingMode(isInstant: true);
      expect(cubit.state.isInstant, isTrue);
    });

    test('setPassengerCount updates count and total fare', () {
      cubit.setPassengerCount(2);
      expect(cubit.state.passengerCount, 2);
      expect(cubit.state.totalEstimatedFare, 90);

      cubit.setPassengerCount(3);
      expect(cubit.state.passengerCount, 3);
      expect(cubit.state.totalEstimatedFare, 135);

      // Boundaries (count < 1 or > 3 ignored)
      cubit.setPassengerCount(0);
      expect(cubit.state.passengerCount, 3);

      cubit.setPassengerCount(5);
      expect(cubit.state.passengerCount, 3);
    });

    test('updatePickupAddress and updateDropoffAddress update state', () {
      cubit.updatePickupAddress('مدينة نصر');
      expect(cubit.state.pickupAddress, 'مدينة نصر');

      cubit.updateDropoffAddress('الشيخ زايد');
      expect(cubit.state.dropoffAddress, 'الشيخ زايد');
    });
  });
}
