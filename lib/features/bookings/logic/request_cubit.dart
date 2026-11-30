import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/requests_repo.dart';
import 'request_state.dart';

/// Cubit managing the 10-second passenger booking countdown and response state
class RequestCubit extends Cubit<RequestState> {
  final RequestsRepo _requestsRepo;
  Timer? _timer;

  RequestCubit({
    RequestsRepo? requestsRepo,
    bool autoStartTimer = true,
    RequestState? initialState,
  })  : _requestsRepo = requestsRepo ?? RequestsRepo(),
        super(initialState ?? const RequestState()) {
    if (autoStartTimer && state.isPending) {
      startCountdown();
    }
  }

  /// Start the 10-second countdown timer
  void startCountdown() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (isClosed) {
        timer.cancel();
        return;
      }
      if (state.secondsRemaining > 1) {
        emit(state.copyWith(secondsRemaining: state.secondsRemaining - 1));
      } else {
        timer.cancel();
        emit(state.copyWith(
          secondsRemaining: 0,
          status: RequestBookingStatus.expired,
        ));
      }
    });
  }

  /// Manual tick for testing countdown
  void tick() {
    if (state.secondsRemaining > 1) {
      emit(state.copyWith(secondsRemaining: state.secondsRemaining - 1));
    } else if (state.secondsRemaining == 1) {
      emit(state.copyWith(
        secondsRemaining: 0,
        status: RequestBookingStatus.expired,
      ));
    }
  }

  /// Send booking request to Supabase
  Future<void> sendBookingRequest({
    required String rideId,
    required String passengerId,
    required int seatsCount,
    required double totalFare,
    String paymentMethod = 'cash',
  }) async {
    emit(state.copyWith(
      status: RequestBookingStatus.sending,
      rideId: rideId,
      seatsBooked: seatsCount,
      totalFare: totalFare,
      paymentMethod: paymentMethod,
    ));

    try {
      final request = await _requestsRepo.sendRequest(
        rideId: rideId,
        passengerId: passengerId,
        seatsCount: seatsCount,
        totalFare: totalFare,
        paymentMethod: paymentMethod,
      );

      emit(state.copyWith(
        status: RequestBookingStatus.pending,
        requestId: request.id,
        secondsRemaining: 10,
      ));
      startCountdown();
    } catch (_) {
      // Offline fallback
      emit(state.copyWith(
        status: RequestBookingStatus.pending,
        requestId: 'mock_req_${DateTime.now().millisecondsSinceEpoch}',
        secondsRemaining: 10,
      ));
      startCountdown();
    }
  }

  /// Mark request as accepted by captain
  void acceptRequest() {
    _timer?.cancel();
    emit(state.copyWith(
      status: RequestBookingStatus.accepted,
      secondsRemaining: 0,
    ));
  }

  /// Mark request as rejected by captain
  void rejectRequest() {
    _timer?.cancel();
    emit(state.copyWith(
      status: RequestBookingStatus.rejected,
      secondsRemaining: 0,
    ));
  }

  /// Cancel the pending booking by passenger
  void cancelBooking() {
    _timer?.cancel();
    emit(state.copyWith(
      status: RequestBookingStatus.cancelled,
      secondsRemaining: 0,
    ));
  }

  /// Retry sending request / find another captain
  void retryRequest() {
    _timer?.cancel();
    emit(state.copyWith(
      status: RequestBookingStatus.pending,
      secondsRemaining: 10,
    ));
    startCountdown();
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
