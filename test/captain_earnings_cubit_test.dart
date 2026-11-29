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

    test('initial state has correct default values', () {
      expect(cubit.state.selectedPeriodIndex, 0);
      expect(cubit.state.isSettled, false);
      expect(cubit.state.outstandingDue, 85);
      expect(cubit.state.netEarnings, '٢,٢٠٥');
      expect(cubit.state.grossRevenue, '٢,٤٥٠');
      expect(cubit.state.platformFee, '-٢٤٥');
      expect(cubit.state.averagePerRide, '١٢٢٫٥');
      expect(cubit.state.completedRidesCount, 18);
      expect(cubit.state.creditLimit, 500);
      expect(cubit.state.settlementDay, 'الخميس');
    });

    test('selectPeriod switches to monthly period stats', () {
      cubit.selectPeriod(1);
      expect(cubit.state.selectedPeriodIndex, 1);
      expect(cubit.state.netEarnings, '٨,٩٢٠');
      expect(cubit.state.grossRevenue, '٩,٩١٠');
      expect(cubit.state.platformFee, '-٩٩٠');
      expect(cubit.state.averagePerRide, '١٢٥٫٠');
      expect(cubit.state.completedRidesCount, 72);
    });

    test('selectPeriod switches to total rides stats', () {
      cubit.selectPeriod(2);
      expect(cubit.state.selectedPeriodIndex, 2);
      expect(cubit.state.netEarnings, '٣٤,٥٠٠');
      expect(cubit.state.grossRevenue, '٣٨,٣٣٠');
      expect(cubit.state.platformFee, '-٣,٨٣٠');
      expect(cubit.state.averagePerRide, '١٢٠٫٠');
      expect(cubit.state.completedRidesCount, 288);
    });

    test('selectPeriod switches back to weekly stats', () {
      cubit.selectPeriod(1);
      cubit.selectPeriod(0);
      expect(cubit.state.selectedPeriodIndex, 0);
      expect(cubit.state.netEarnings, '٢,٢٠٥');
      expect(cubit.state.grossRevenue, '٢,٤٥٠');
      expect(cubit.state.completedRidesCount, 18);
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
      expect(cubit.state.outstandingDue, 85);
    });
  });
}
