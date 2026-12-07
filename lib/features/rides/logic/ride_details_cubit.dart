import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/storage/app_preferences.dart';
import '../../auth/logic/auth_cubit.dart';
import '../../bookings/data/requests_repo.dart';
import '../../captain/data/captain_repo.dart';
import '../data/rides_repo.dart';
import 'ride_details_state.dart';

/// Cubit for Screen 04: Ride Details (تفاصيل الرحلة وحجز المقاعد)
class RideDetailsCubit extends Cubit<RideDetailsState> {
  final RequestsRepo _requestsRepo;
  final RidesRepo _ridesRepo;
  final CaptainRepo _captainRepo;

  RideDetailsCubit({
    RequestsRepo? requestsRepo,
    RidesRepo? ridesRepo,
    CaptainRepo? captainRepo,
    int? initialFare,
    int? initialSeatsCount,
    String? initialRideId,
    String? initialCaptainName,
    String? initialPickup,
    String? initialDropoff,
  })  : _requestsRepo = requestsRepo ?? RequestsRepo(),
        _ridesRepo = ridesRepo ?? RidesRepo(),
        _captainRepo = captainRepo ?? CaptainRepo(),
        super(RideDetailsState(
          fare: initialFare ?? 45,
          seatsCount: initialSeatsCount ?? 1,
          rideId: initialRideId ?? '',
          captainName: initialCaptainName ?? 'كابتن سِكّة',
          pickupLocation: initialPickup ?? 'محطة مترو المعادي (شارع ٩)',
          dropoffLocation: initialDropoff ?? 'التجمع الخامس (شارع التسعين الجنوبي)',
        )) {
    if (initialRideId != null && initialRideId.isNotEmpty) {
      loadRideDetails(initialRideId);
    }
  }

  /// Select seat by index (0, 1, etc.)
  void selectSeat(int seatIndex) {
    emit(state.copyWith(selectedSeatIndex: seatIndex));
  }

  /// Change number of booked seats
  void setSeatsCount(int count) {
    if (count < 1) return;
    emit(state.copyWith(seatsCount: count));
  }

  /// Update fare per seat
  void setFare(int fare) {
    if (fare <= 0) return;
    emit(state.copyWith(fare: fare));
  }

  /// Change preferred payment method (Cash vs Wallet)
  void selectPaymentMethod(PaymentMethod method) {
    emit(state.copyWith(paymentMethod: method));
  }

  /// Submit booking request to Supabase
  Future<void> submitBooking({
    String? rideId,
    String? passengerId,
    int? seatsCount,
  }) async {
    emit(state.copyWith(isLoading: true));
    String requestId = '';
    try {
      final user = AuthCubit.currentUserSession ?? AppPreferences.savedUser;
      final effectiveRideId = rideId ?? state.rideId;
      final effectivePassengerId =
          passengerId ?? SupabaseConfig.currentUserId ?? user?.id ?? '';
      final effectiveSeats = seatsCount ?? state.seatsCount;

      final req = await _requestsRepo.sendRequest(
        rideId: effectiveRideId,
        passengerId: effectivePassengerId,
        passengerName: user?.fullName ?? 'راكب سِكّة',
        seatsCount: effectiveSeats,
        totalFare: (state.fare * effectiveSeats).toDouble(),
        paymentMethod: state.paymentMethod == PaymentMethod.cash ? 'cash' : 'wallet',
      );
      requestId = req.id;
    } catch (_) {
      // Offline preview state updated
    }
    if (!isClosed) {
      emit(state.copyWith(
        isLoading: false,
        isBookingSubmitted: true,
        lastRequestId: requestId.isNotEmpty ? requestId : state.lastRequestId,
      ));
    }
  }

  /// Load details of a specific ride and its captain vehicle from Supabase
  Future<void> loadRideDetails(String rideId) async {
    if (rideId.isEmpty) return;
    emit(state.copyWith(isLoading: true));
    try {
      final ride = await _ridesRepo.getRideDetails(rideId);
      if (isClosed) return;
      if (ride != null) {
        final vehicle = ride.captainId.isNotEmpty
            ? await _captainRepo.getMyVehicle(ride.captainId)
            : null;
        if (isClosed) return;

        emit(state.copyWith(
          rideId: ride.id,
          captainName: ride.captainName,
          captainRating: ride.captainRating,
          carModel: vehicle?.vehicleModel ?? ride.carModel,
          carColor: vehicle?.vehicleColor ?? ride.carColor,
          carPlate: vehicle?.licensePlate ?? ride.carPlate,
          pickupLocation: ride.pickupTitle,
          dropoffLocation: ride.dropoffTitle,
          fare: ride.seatPrice.round(),
          isLoading: false,
        ));
      } else {
        emit(state.copyWith(isLoading: false));
      }
    } catch (_) {
      if (!isClosed) emit(state.copyWith(isLoading: false));
    }
  }

  /// Reset or dismiss booking state
  void resetBookingStatus() {
    emit(state.copyWith(isBookingSubmitted: false));
  }
}
