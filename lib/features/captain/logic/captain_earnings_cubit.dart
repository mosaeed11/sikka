import 'package:flutter_bloc/flutter_bloc.dart';
import 'captain_earnings_state.dart';

/// Cubit for Screen 8: Captain Earnings & Wallet (إيراداتي ومحفظتي)
class CaptainEarningsCubit extends Cubit<CaptainEarningsState> {
  CaptainEarningsCubit() : super(const CaptainEarningsState());

  /// Select period filter (0 -> هذا الأسبوع, 1 -> الشهر الحالي, 2 -> إجمالي الرحلات)
  void selectPeriod(int index) {
    if (index == state.selectedPeriodIndex) return;

    // Dynamically adjust statistics based on selected period
    if (index == 0) {
      // هذا الأسبوع
      emit(state.copyWith(
        selectedPeriodIndex: 0,
        netEarnings: '٢,٢٠٥',
        grossRevenue: '٢,٤٥٠',
        platformFee: '-٢٤٥',
        averagePerRide: '١٢٢٫٥',
        completedRidesCount: 18,
      ));
    } else if (index == 1) {
      // الشهر الحالي
      emit(state.copyWith(
        selectedPeriodIndex: 1,
        netEarnings: '٨,٩٢٠',
        grossRevenue: '٩,٩١٠',
        platformFee: '-٩٩٠',
        averagePerRide: '١٢٥٫٠',
        completedRidesCount: 72,
      ));
    } else {
      // إجمالي الرحلات
      emit(state.copyWith(
        selectedPeriodIndex: 2,
        netEarnings: '٣٤,٥٠٠',
        grossRevenue: '٣٨,٣٣٠',
        platformFee: '-٣,٨٣٠',
        averagePerRide: '١٢٠٫٠',
        completedRidesCount: 288,
      ));
    }
  }

  /// Settle outstanding platform commission dues (via InstaPay or card)
  void settleOutstandingDues() {
    emit(state.copyWith(
      isSettled: true,
      outstandingDue: 0,
    ));
  }

  /// Reset settlement (for testing/mocking)
  void resetSettlement() {
    emit(state.copyWith(
      isSettled: false,
      outstandingDue: 85,
    ));
  }
}
