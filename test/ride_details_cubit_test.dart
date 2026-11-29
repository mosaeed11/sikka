import 'package:flutter_test/flutter_test.dart';
import 'package:sikka/features/rides/logic/ride_details_cubit.dart';
import 'package:sikka/features/rides/logic/ride_details_state.dart';

void main() {
  group('RideDetailsCubit Tests', () {
    late RideDetailsCubit cubit;

    setUp(() {
      cubit = RideDetailsCubit();
    });

    tearDown(() {
      cubit.close();
    });

    test('initial state has seat 1, cash payment, and fare 45', () {
      expect(cubit.state.selectedSeatIndex, 1);
      expect(cubit.state.paymentMethod, PaymentMethod.cash);
      expect(cubit.state.fare, 45);
      expect(cubit.state.isBookingSubmitted, false);
      expect(cubit.state.isLoading, false);
    });

    test('selectSeat updates selectedSeatIndex', () {
      cubit.selectSeat(0);
      expect(cubit.state.selectedSeatIndex, 0);

      cubit.selectSeat(2);
      expect(cubit.state.selectedSeatIndex, 2);
    });

    test('selectPaymentMethod switches between cash and wallet', () {
      cubit.selectPaymentMethod(PaymentMethod.wallet);
      expect(cubit.state.paymentMethod, PaymentMethod.wallet);

      cubit.selectPaymentMethod(PaymentMethod.cash);
      expect(cubit.state.paymentMethod, PaymentMethod.cash);
    });

    test('submitBooking and resetBookingStatus update booking submission state', () {
      expect(cubit.state.isBookingSubmitted, false);

      cubit.submitBooking();
      expect(cubit.state.isBookingSubmitted, true);

      cubit.resetBookingStatus();
      expect(cubit.state.isBookingSubmitted, false);
    });
  });
}
