import 'package:flutter_test/flutter_test.dart';
import 'package:sikka/features/bookings/logic/request_cubit.dart';
import 'package:sikka/features/bookings/logic/request_state.dart';

void main() {
  group('RequestCubit Tests', () {
    late RequestCubit cubit;

    setUp(() {
      cubit = RequestCubit(autoStartTimer: false);
    });

    tearDown(() {
      cubit.close();
    });

    test('initial state has default 10-second countdown and pending status', () {
      expect(cubit.state.secondsRemaining, 10);
      expect(cubit.state.status, RequestBookingStatus.pending);
      expect(cubit.state.isPending, isTrue);
      expect(cubit.state.isAccepted, isFalse);
      expect(cubit.state.captainName, 'كابتن سِكّة');
      expect(cubit.state.seatsBooked, 1);
      expect(cubit.state.totalFare, 45.0);
    });

    test('tick decrements secondsRemaining until zero and expires', () {
      for (int i = 0; i < 9; i++) {
        cubit.tick();
      }
      expect(cubit.state.secondsRemaining, 1);
      expect(cubit.state.isPending, isTrue);

      cubit.tick();
      expect(cubit.state.secondsRemaining, 0);
      expect(cubit.state.status, RequestBookingStatus.expired);
      expect(cubit.state.isExpired, isTrue);
    });

    test('acceptRequest updates status to accepted and resets seconds', () {
      cubit.acceptRequest();
      expect(cubit.state.status, RequestBookingStatus.accepted);
      expect(cubit.state.isAccepted, isTrue);
      expect(cubit.state.secondsRemaining, 0);
    });

    test('rejectRequest updates status to rejected and resets seconds', () {
      cubit.rejectRequest();
      expect(cubit.state.status, RequestBookingStatus.rejected);
      expect(cubit.state.isRejected, isTrue);
      expect(cubit.state.secondsRemaining, 0);
    });

    test('cancelBooking updates status to cancelled', () {
      cubit.cancelBooking();
      expect(cubit.state.status, RequestBookingStatus.cancelled);
      expect(cubit.state.isCancelled, isTrue);
    });

    test('retryRequest resets countdown to 10 seconds and status to pending', () {
      cubit.acceptRequest();
      expect(cubit.state.isAccepted, isTrue);

      cubit.retryRequest();
      expect(cubit.state.isPending, isTrue);
      expect(cubit.state.secondsRemaining, 10);
    });
  });
}
