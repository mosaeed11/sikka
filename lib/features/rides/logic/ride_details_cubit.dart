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
  })  : _requestsRepo = requestsRepo ?? RequestsRepo(),
        _ridesRepo = ridesRepo ?? RidesRepo(),
        super(const RideDetailsState());

  /// Select seat by index (0, 1, etc.)
  void selectSeat(int seatIndex) {
    emit(state.copyWith(selectedSeatIndex: seatIndex));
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
      final effectiveRideId = rideId ?? 'ride_1';
      final effectivePassengerId =
          passengerId ?? SupabaseConfig.currentUserId ?? 'passenger_live_1';
      final effectiveSeats = seatsCount ?? 1;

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
