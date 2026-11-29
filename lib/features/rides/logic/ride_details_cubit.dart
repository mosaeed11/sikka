import 'package:flutter_bloc/flutter_bloc.dart';
import 'ride_details_state.dart';

/// Cubit for Screen 04: Ride Details (تفاصيل الرحلة)
class RideDetailsCubit extends Cubit<RideDetailsState> {
  RideDetailsCubit() : super(const RideDetailsState());

  /// Select seat by index (0, 1, etc.)
  void selectSeat(int seatIndex) {
    emit(state.copyWith(selectedSeatIndex: seatIndex));
  }

  /// Change preferred payment method (Cash vs Wallet)
  void selectPaymentMethod(PaymentMethod method) {
    emit(state.copyWith(paymentMethod: method));
  }

  /// Submit booking request
  void submitBooking() {
    emit(state.copyWith(isBookingSubmitted: true));
  }

  /// Reset or dismiss booking state
  void resetBookingStatus() {
    emit(state.copyWith(isBookingSubmitted: false));
  }
}
