import 'package:flutter_test/flutter_test.dart';
import 'package:sikka/features/captain/logic/captain_earnings_cubit.dart';

void main() {
  group('CaptainEarningsCubit', () {
    late CaptainEarningsCubit cubit;

    setUp(() {
      cubit = CaptainEarningsCubit();
    });

    tearDown(() {
      cubit.close();
    });

    test('initial state has clean zero defaults without dummy data', () {
      expect(cubit.state.selectedPeriodIndex, 0);
      expect(cubit.state.isSettled, false);
      expect(cubit.state.outstandingDue, 0);
      expect(cubit.state.netEarnings, '٠');
      expect(cubit.state.grossRevenue, '٠');
      expect(cubit.state.platformFee, '٠');
      expect(cubit.state.averagePerRide, '٠');
      expect(cubit.state.completedRidesCount, 0);
      expect(cubit.state.creditLimit, 500);
      expect(cubit.state.settlementDay, 'الخميس');
    });

    test('selectPeriod switches period index correctly', () {
      cubit.selectPeriod(1);
      expect(cubit.state.selectedPeriodIndex, 1);
      cubit.selectPeriod(2);
      expect(cubit.state.selectedPeriodIndex, 2);
      cubit.selectPeriod(0);
      expect(cubit.state.selectedPeriodIndex, 0);
    });

    test('settleOutstandingDues sets isSettled to true and outstandingDue to 0', () {
      cubit.settleOutstandingDues();
      expect(cubit.state.isSettled, true);
      expect(cubit.state.outstandingDue, 0);
    });

    test('resetSettlement restores settlement state to unpaid', () {
      cubit.settleOutstandingDues();
      expect(cubit.state.isSettled, true);
      cubit.resetSettlement();
      expect(cubit.state.isSettled, false);
      expect(cubit.state.outstandingDue, 0);
    });
  });
}
