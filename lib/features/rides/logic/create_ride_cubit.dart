import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'create_ride_state.dart';

/// Cubit for Screen 06: Create Ride (اعمل رحلة)
class CreateRideCubit extends Cubit<CreateRideState> {
  CreateRideCubit() : super(CreateRideState());

  /// Toggle scheduled vs instant timing mode
  void setScheduled(bool isScheduled) {
    emit(state.copyWith(isScheduled: isScheduled));
  }

  /// Set planned departure time
  void setTime(TimeOfDay time) {
    emit(state.copyWith(selectedTime: time));
  }

  /// Set planned departure date
  void setDate(DateTime date) {
    emit(state.copyWith(selectedDate: date));
  }

  /// Increment available seats count (up to 4)
  void incrementSeats() {
    if (state.availableSeats < 4) {
      emit(state.copyWith(availableSeats: state.availableSeats + 1));
    }
  }

  /// Decrement available seats count (min 1)
  void decrementSeats() {
    if (state.availableSeats > 1) {
      emit(state.copyWith(availableSeats: state.availableSeats - 1));
    }
  }

  /// Toggle acceptance of cash payment
  void toggleAcceptCash() {
    emit(state.copyWith(acceptCash: !state.acceptCash));
  }

  /// Toggle acceptance of Sikka wallet payment
  void toggleAcceptWallet() {
    emit(state.copyWith(acceptWallet: !state.acceptWallet));
  }

  /// Publish ride request
  void publishRide() {
    emit(state.copyWith(isRidePublished: true));
  }

  /// Reset publication status after modal dismissal
  void resetPublishStatus() {
    emit(state.copyWith(isRidePublished: false));
  }
}
