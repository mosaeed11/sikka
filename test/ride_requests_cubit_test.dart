import 'package:flutter_test/flutter_test.dart';
import 'package:sikka/features/captain/logic/ride_requests_cubit.dart';
import 'package:sikka/features/captain/logic/ride_requests_state.dart';

void main() {
  group('RideRequestsCubit', () {
    late RideRequestsCubit cubit;

    setUp(() {
      cubit = RideRequestsCubit(autoStartTimer: false);
    });

    tearDown(() {
      cubit.close();
    });

    test('initial state is correct', () {
      expect(cubit.state.secondsLeft, 5);
      expect(cubit.state.primaryRequestStatus, RideRequestStatus.pending);
      expect(cubit.state.isAccepted, false);
      expect(cubit.state.isRejected, false);
      expect(cubit.state.currentlyBooked, 2);
      expect(cubit.state.activeBookedSeats, 2);
      expect(cubit.state.totalCapacity, 3);
      expect(cubit.state.isFull, false);
      expect(cubit.state.confirmedPassengers, ['كريم م.', 'أحمد س.']);
    });

    test('acceptRequest updates state correctly and marks full', () {
      cubit.acceptRequest();
      expect(cubit.state.isAccepted, true);
      expect(cubit.state.isRejected, false);
      expect(cubit.state.activeBookedSeats, 3);
      expect(cubit.state.isFull, true);
      expect(cubit.state.confirmedPassengers, [
        'كريم م.',
        'أحمد س.',
        'عمر خالد (جديد)',
      ]);
    });

    test('rejectRequest marks request as rejected', () {
      cubit.rejectRequest();
      expect(cubit.state.isRejected, true);
      expect(cubit.state.isAccepted, false);
      expect(cubit.state.activeBookedSeats, 2);
      expect(cubit.state.isFull, false);
    });

    test('tick decrements secondsLeft', () {
      expect(cubit.state.secondsLeft, 5);
      cubit.tick();
      expect(cubit.state.secondsLeft, 4);
      cubit.tick();
      expect(cubit.state.secondsLeft, 3);
    });

    test('countdown timer ticks down automatically when started', () async {
      cubit.startCountdown();
      await Future.delayed(const Duration(milliseconds: 1100));
      expect(cubit.state.secondsLeft, lessThanOrEqualTo(4));
    });
  });
}
