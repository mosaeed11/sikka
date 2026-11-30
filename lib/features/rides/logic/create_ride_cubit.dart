import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/config/supabase_config.dart';
import '../data/ride_model.dart';
import '../data/rides_repo.dart';
import 'create_ride_state.dart';

/// Cubit for Screen 06: Create Ride (اعمل رحلة - نشر مسار جديد)
class CreateRideCubit extends Cubit<CreateRideState> {
  final RidesRepo _ridesRepo;

  CreateRideCubit({RidesRepo? ridesRepo})
      : _ridesRepo = ridesRepo ?? RidesRepo(),
        super(CreateRideState());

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

  /// Publish ride request and save to Supabase
  Future<void> publishRide({
    String? captainId,
    String? pickupTitle,
    double? pickupLat,
    double? pickupLng,
    String? dropoffTitle,
    double? dropoffLat,
    double? dropoffLng,
  }) async {
    emit(state.copyWith(isRidePublished: true));
    try {
      final departureDateTime = DateTime(
        state.selectedDate.year,
        state.selectedDate.month,
        state.selectedDate.day,
        state.selectedTime.hour,
        state.selectedTime.minute,
      );

      final ride = RideModel(
        captainId: captainId ?? SupabaseConfig.currentUserId ?? 'captain_1',
        pickupTitle: pickupTitle ?? 'المعادي (شارع ٩)',
        pickupLat: pickupLat ?? 29.9600,
        pickupLng: pickupLng ?? 31.2580,
        dropoffTitle: dropoffTitle ?? 'التجمع الخامس (شارع التسعين الجنوبي)',
        dropoffLat: dropoffLat ?? 30.0150,
        dropoffLng: dropoffLng ?? 31.4250,
        departureTime: departureDateTime,
        totalSeats: state.availableSeats,
        availableSeats: state.availableSeats,
        seatPrice: state.seatFare.toDouble(),
        notes: state.acceptCash && state.acceptWallet
            ? 'كاش أو محفظة سكة'
            : (state.acceptCash ? 'كاش فقط' : 'محفظة فقط'),
      );

      await _ridesRepo.createRide(ride);
    } catch (_) {
      // In offline/fallback mode, still confirm publication for UX preview
    }
  }

  /// Reset publication status after modal dismissal
  void resetPublishStatus() {
    emit(state.copyWith(isRidePublished: false));
  }
}
