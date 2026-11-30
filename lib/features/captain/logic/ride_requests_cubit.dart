import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bookings/data/requests_repo.dart';
import 'ride_requests_state.dart';

/// Cubit for Screen 07: Ride Requests (طلبات الركوب وقاعدة الـ 10 ثواني)
class RideRequestsCubit extends Cubit<RideRequestsState> {
  final RequestsRepo _requestsRepo;
  Timer? _timer;
  StreamSubscription? _requestsSubscription;

  RideRequestsCubit({
    RequestsRepo? requestsRepo,
    RideRequestsState? initialState,
    bool autoStartTimer = true,
  })  : _requestsRepo = requestsRepo ?? RequestsRepo(),
        super(initialState ?? const RideRequestsState()) {
    if (autoStartTimer) {
      startCountdown();
    }
  }

  /// Start 10-second countdown timer for incoming request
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

  /// Manual tick for testing countdown behavior
  void tick() {
    if (state.secondsLeft > 0) {
      emit(state.copyWith(secondsLeft: state.secondsLeft - 1));
    }
  }

  /// Accept incoming primary request and update Supabase
  Future<void> acceptRequest({String? requestId}) async {
    _timer?.cancel();
    final updatedPassengers = List<String>.from(state.confirmedPassengers)..add('عمر خالد (جديد)');
    emit(state.copyWith(
      primaryRequestStatus: RideRequestStatus.accepted,
      confirmedPassengers: updatedPassengers,
    ));

    try {
      await _requestsRepo.respondToRequest(
        requestId: requestId ?? 'req_live_1',
        accept: true,
      );
    } catch (_) {
      // Offline fallback already updated in state
    }
  }

  /// Reject incoming primary request and update Supabase
  Future<void> rejectRequest({String? requestId}) async {
    _timer?.cancel();
    emit(state.copyWith(primaryRequestStatus: RideRequestStatus.rejected));

    try {
      await _requestsRepo.respondToRequest(
        requestId: requestId ?? 'req_live_1',
        accept: false,
      );
    } catch (_) {
      // Offline fallback already updated in state
    }
  }

  /// Listen to live incoming requests for a ride from Supabase Realtime
  void listenToLiveRequests(String rideId) {
    _requestsSubscription?.cancel();
    final stream = _requestsRepo.watchIncomingRequests(rideId);
    if (stream != null) {
      _requestsSubscription = stream.listen((events) {
        if (events.isNotEmpty && !isClosed) {
          emit(state.copyWith(
            secondsLeft: 10,
            primaryRequestStatus: RideRequestStatus.pending,
          ));
          startCountdown();
        }
      });
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    _requestsSubscription?.cancel();
    return super.close();
  }
}
