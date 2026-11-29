import 'package:flutter_bloc/flutter_bloc.dart';
import 'request_ride_state.dart';

/// Cubit for Screen 02: Request Ride (حدد سِكّتك)
class RequestRideCubit extends Cubit<RequestRideState> {
  RequestRideCubit() : super(const RequestRideState());

  /// Switch between instant (دلوقتي) and scheduled (لاحقًا)
  void setTimingMode({required bool isInstant}) {
    emit(state.copyWith(isInstant: isInstant));
  }

  /// Change passenger count (1, 2, or 3)
  void setPassengerCount(int count) {
    if (count < 1 || count > 3) return;
    emit(state.copyWith(passengerCount: count));
  }

  /// Update pickup point
  void updatePickupAddress(String address) {
    emit(state.copyWith(pickupAddress: address));
  }

  /// Update meeting point
  void updateMeetingPointAddress(String address) {
    emit(state.copyWith(meetingPointAddress: address));
  }

  /// Update drop-off destination
  void updateDropoffAddress(String address) {
    emit(state.copyWith(dropoffAddress: address));
  }
}
