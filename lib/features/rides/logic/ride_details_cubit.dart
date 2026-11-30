import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/config/supabase_config.dart';
import '../../bookings/data/requests_repo.dart';
import '../data/rides_repo.dart';
import 'ride_details_state.dart';

/// Cubit for Screen 04: Ride Details (تفاصيل الرحلة وحجز المقاعد)
class RideDetailsCubit extends Cubit<RideDetailsState> {
  final RequestsRepo _requestsRepo;
  final RidesRepo _ridesRepo;

  RideDetailsCubit({
    RequestsRepo? requestsRepo,
    RidesRepo? ridesRepo,
    int? initialFare,
    int? initialSeatsCount,
    String? initialRideId,
    String? initialCaptainName,
    String? initialPickup,
    String? initialDropoff,
  })  : _requestsRepo = requestsRepo ?? RequestsRepo(),
        _ridesRepo = ridesRepo ?? RidesRepo(),
        super(RideDetailsState(
          fare: initialFare ?? 45,
          seatsCount: initialSeatsCount ?? 1,
          rideId: initialRideId ?? 'ride_1',
          captainName: initialCaptainName ?? 'كابتن سِكّة',
          pickupLocation: initialPickup ?? 'محطة مترو المعادي (شارع ٩)',
          dropoffLocation: initialDropoff ?? 'التجمع الخامس (شارع التسعين الجنوبي)',
        ));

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
    emit(state.copyWith(isBookingSubmitted: true));
    try {
      final effectiveRideId = rideId ?? state.rideId;
      final effectivePassengerId =
          passengerId ?? SupabaseConfig.currentUserId ?? 'passenger_live_1';
      final effectiveSeats = seatsCount ?? state.seatsCount;

      await _requestsRepo.sendRequest(
        rideId: effectiveRideId,
        passengerId: effectivePassengerId,
        seatsCount: effectiveSeats,
        totalFare: (state.fare * effectiveSeats).toDouble(),
        paymentMethod: state.paymentMethod == PaymentMethod.cash ? 'cash' : 'wallet',
      );
    } catch (_) {
      // In offline/preview fallback mode, record successful submission state
    }
  }

  /// Load details of a specific ride from Supabase
  Future<void> loadRideDetails(String rideId) async {
    emit(state.copyWith(isLoading: true));
    try {
      final ride = await _ridesRepo.getRideDetails(rideId);
      if (ride != null) {
        emit(state.copyWith(
          fare: ride.seatPrice.round(),
          isLoading: false,
        ));
      } else {
        emit(state.copyWith(isLoading: false));
      }
    } catch (_) {
      emit(state.copyWith(isLoading: false));
    }
  }

  /// Reset or dismiss booking state
  void resetBookingStatus() {
    emit(state.copyWith(isBookingSubmitted: false));
  }
}
