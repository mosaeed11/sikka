import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'ride_requests_state.dart';

/// Cubit for Screen 07: Ride Requests (طلبات الركوب)
class RideRequestsCubit extends Cubit<RideRequestsState> {
  Timer? _timer;

  RideRequestsCubit({bool autoStartTimer = true}) : super(const RideRequestsState()) {
    if (autoStartTimer) {
      startCountdown();
    }
  }

  /// Start 10-second countdown timer
  void startCountdown() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (isClosed) {
        timer.cancel();
        return;
      }
      if (state.secondsLeft > 1) {
        emit(state.copyWith(secondsLeft: state.secondsLeft - 1));
      } else {
        timer.cancel();
        emit(state.copyWith(
          secondsLeft: 0,
          primaryRequestStatus: state.primaryRequestStatus == RideRequestStatus.pending
              ? RideRequestStatus.expired
              : state.primaryRequestStatus,
        ));
      }
    });
  }

  /// Manual tick for testing
  void tick() {
    if (state.secondsLeft > 0) {
      emit(state.copyWith(secondsLeft: state.secondsLeft - 1));
    }
  }

  /// Accept incoming primary request
  void acceptRequest() {
    _timer?.cancel();
    final updatedPassengers = List<String>.from(state.confirmedPassengers)..add('عمر خالد (جديد)');
    emit(state.copyWith(
      primaryRequestStatus: RideRequestStatus.accepted,
      confirmedPassengers: updatedPassengers,
    ));
  }

  /// Reject incoming primary request
  void rejectRequest() {
    _timer?.cancel();
    emit(state.copyWith(primaryRequestStatus: RideRequestStatus.rejected));
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
