import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/storage/app_preferences.dart';
import '../../auth/logic/auth_cubit.dart';
import '../../bookings/data/requests_repo.dart';
import '../../rides/data/rides_repo.dart';
import 'ride_requests_state.dart';

/// Cubit for Screen 07: Ride Requests (طلبات الركوب وقاعدة الـ 10 ثواني)
class RideRequestsCubit extends Cubit<RideRequestsState> {
  final RequestsRepo _requestsRepo;
  final RidesRepo _ridesRepo;
  Timer? _timer;
  StreamSubscription? _requestsSubscription;

  RideRequestsCubit({
    RequestsRepo? requestsRepo,
    RidesRepo? ridesRepo,
    RideRequestsState? initialState,
    bool autoStartTimer = true,
  })  : _requestsRepo = requestsRepo ?? RequestsRepo(),
        _ridesRepo = ridesRepo ?? RidesRepo(),
        super(initialState ?? const RideRequestsState()) {
    if (initialState == null) {
      loadLiveRequests(autoStartTimer: autoStartTimer);
    } else if (autoStartTimer && initialState.hasPendingRequest) {
      startCountdown();
    }
  }

  /// Load captain's active ride, confirmed passengers, and pending requests from Supabase
  Future<void> loadLiveRequests({
    String? captainId,
    bool autoStartTimer = true,
  }) async {
    final user = AuthCubit.currentUserSession ?? AppPreferences.savedUser;
    final cid = captainId ?? user?.id ?? SupabaseConfig.currentUserId ?? '';
    if (cid.isEmpty) return;

    emit(state.copyWith(isLoading: true));
    try {
      final activeRides = await _ridesRepo.getCaptainActiveRides(cid);
      if (isClosed) return;

      if (activeRides.isEmpty) {
        emit(state.copyWith(
          isLoading: false,
          hasPendingRequest: false,
          rideTitle: 'لا توجد رحلة نشطة حالياً',
        ));
        return;
      }

      final ride = activeRides.first;
      final pending = await _requestsRepo.getPendingRequestsForRide(ride.id);
      final acceptedNames = await _requestsRepo.getAcceptedPassengerNamesForRide(ride.id);
      if (isClosed) return;

      final hour = ride.departureTime.hour;
      final minute = ride.departureTime.minute.toString().padLeft(2, '0');
      final period = hour >= 12 ? 'م' : 'ص';
      final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
      final rideTitle = '$displayHour:$minute $period • ${ride.pickupTitle} ← ${ride.dropoffTitle}';

      if (pending.isNotEmpty) {
        final firstReq = pending.first;
        final queuedReq = pending.length > 1 ? pending[1] : null;

        emit(state.copyWith(
          isLoading: false,
          hasPendingRequest: true,
          pendingRequestId: firstReq.id,
          activeRideId: ride.id,
          rideTitle: rideTitle,
          secondsLeft: 10,
          primaryRequestStatus: RideRequestStatus.pending,
          totalCapacity: ride.totalSeats,
          currentlyBooked: ride.totalSeats - ride.availableSeats,
          confirmedPassengers: acceptedNames,
          requestFare: firstReq.totalFare.round(),
          requestSeats: firstReq.seatsCount,
          requestPassengerName: firstReq.passengerName,
          requestPassengerRating: firstReq.passengerRating,
          requestPickup: ride.pickupTitle,
          requestDropoff: ride.dropoffTitle,
          queuedPassengerName: queuedReq?.passengerName ?? '',
          queuedRequestFare: queuedReq?.totalFare.round() ?? 0,
          queuedRequestSeats: queuedReq?.seatsCount ?? 1,
        ));

        if (autoStartTimer) startCountdown();
      } else {
        emit(state.copyWith(
          isLoading: false,
          hasPendingRequest: false,
          activeRideId: ride.id,
          rideTitle: rideTitle,
          totalCapacity: ride.totalSeats,
          currentlyBooked: ride.totalSeats - ride.availableSeats,
          confirmedPassengers: acceptedNames,
        ));
      }

      listenToLiveRequests(ride.id);
    } catch (_) {
      if (!isClosed) emit(state.copyWith(isLoading: false));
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
    final name = state.requestPassengerName.isNotEmpty
        ? state.requestPassengerName
        : 'راكب سِكّة';
    final updatedPassengers = List<String>.from(state.confirmedPassengers)..add(name);
    emit(state.copyWith(
      primaryRequestStatus: RideRequestStatus.accepted,
      confirmedPassengers: updatedPassengers,
    ));

    final effectiveReqId = requestId ?? state.pendingRequestId;
    if (effectiveReqId != null && effectiveReqId.isNotEmpty) {
      try {
        await _requestsRepo.respondToRequest(
          requestId: effectiveReqId,
          accept: true,
        );
      } catch (_) {}
    }
  }

  /// Reject incoming primary request and update Supabase
  Future<void> rejectRequest({String? requestId}) async {
    _timer?.cancel();
    emit(state.copyWith(primaryRequestStatus: RideRequestStatus.rejected));

    final effectiveReqId = requestId ?? state.pendingRequestId;
    if (effectiveReqId != null && effectiveReqId.isNotEmpty) {
      try {
        await _requestsRepo.respondToRequest(
          requestId: effectiveReqId,
          accept: false,
        );
      } catch (_) {}
    }
  }

  /// Listen to live incoming requests for a ride from Supabase Realtime
  void listenToLiveRequests(String rideId) {
    _requestsSubscription?.cancel();
    final stream = _requestsRepo.watchIncomingRequests(rideId);
    if (stream != null) {
      _requestsSubscription = stream.listen((events) {
        if (events.isNotEmpty && !isClosed) {
          loadLiveRequests();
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
