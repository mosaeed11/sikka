import 'package:flutter_bloc/flutter_bloc.dart';
import 'finance_ui_state.dart';

class FinanceUiCubit extends Cubit<FinanceUiState> {
  final double _baseNet;
  final double _baseGross;

  FinanceUiCubit([FinanceUiState? initialState])
      : _baseNet = initialState?.netEarnings ?? 0.0,
        _baseGross = initialState?.grossEarnings ?? 0.0,
        super(initialState ?? const FinanceUiState());

  void setTimeFilter(FinanceTimeFilter filter) {
    if (_baseGross == 0 && state.grossEarnings == 0) {
      emit(state.copyWith(timeFilter: filter));
      return;
    }

    final baseN = _baseNet > 0 ? _baseNet : state.netEarnings;
    final baseG = _baseGross > 0 ? _baseGross : state.grossEarnings;

    switch (filter) {
      case FinanceTimeFilter.today:
        emit(state.copyWith(
          timeFilter: filter,
          netEarnings: baseN * 0.2,
          grossEarnings: baseG * 0.2,
        ));
        break;
      case FinanceTimeFilter.thisWeek:
        emit(state.copyWith(
          timeFilter: filter,
          netEarnings: baseN,
          grossEarnings: baseG,
        ));
        break;
      case FinanceTimeFilter.thisMonth:
        emit(state.copyWith(
          timeFilter: filter,
          netEarnings: baseN * 3.7,
          grossEarnings: baseG * 3.7,
        ));
        break;
    }
  }

  /// Toggle suspension test mode for UI demonstration
  void toggleSuspensionForDemo(bool suspend) {
    if (suspend) {
      emit(state.copyWith(outstandingCommission: 320.0));
    } else {
      emit(state.copyWith(outstandingCommission: 0.0));
    }
  }

  /// Simulate settling commission
  Future<void> settleCommission() async {
    emit(state.copyWith(isSettling: true));
    await Future.delayed(const Duration(milliseconds: 700));
    emit(state.copyWith(
      isSettling: false,
      outstandingCommission: 0.0,
      isSettledSuccessfully: true,
    ));
  }

  void resetSettlementStatus() {
    emit(state.copyWith(isSettledSuccessfully: false));
  }
}
