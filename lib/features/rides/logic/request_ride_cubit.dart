import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/utils/egyptian_locations.dart';
import '../../../core/utils/validators.dart';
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

  /// Update pickup point and recalculate distance, time, and fare
  void updatePickupAddress(String address, [double? lat, double? lng]) {
    final loc = EgyptianLocations.resolveLocation(address, isDropoff: false);
    final pLat = lat ?? loc.lat;
    final pLng = lng ?? loc.lng;

    _recalculateRoute(
      pickupAddr: address,
      pLat: pLat,
      pLng: pLng,
      dropoffAddr: state.dropoffAddress,
      dLat: state.dropoffLat,
      dLng: state.dropoffLng,
    );
  }

  /// Update meeting point
  void updateMeetingPointAddress(String address) {
    emit(state.copyWith(meetingPointAddress: address));
  }

  /// Update drop-off destination and recalculate distance, time, and fare
  void updateDropoffAddress(String address, [double? lat, double? lng]) {
    final loc = EgyptianLocations.resolveLocation(address, isDropoff: true);
    final dLat = lat ?? loc.lat;
    final dLng = lng ?? loc.lng;

    _recalculateRoute(
      pickupAddr: state.pickupAddress,
      pLat: state.pickupLat,
      pLng: state.pickupLng,
      dropoffAddr: address,
      dLat: dLat,
      dLng: dLng,
    );
  }

  /// Swap pickup and destination
  void swapLocations() {
    _recalculateRoute(
      pickupAddr: state.dropoffAddress,
      pLat: state.dropoffLat,
      pLng: state.dropoffLng,
      dropoffAddr: state.pickupAddress,
      dLat: state.pickupLat,
      dLng: state.pickupLng,
    );
  }

  void _recalculateRoute({
    required String pickupAddr,
    required double pLat,
    required double pLng,
    required String dropoffAddr,
    required double dLat,
    required double dLng,
  }) {
    final km = EgyptianLocations.calculateDistanceKm(LatLng(pLat, pLng), LatLng(dLat, dLng));
    final duration = EgyptianLocations.calculateEstimatedMinutes(km);
    final fare = EgyptianLocations.calculateSuggestedFare(km);

    const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    String toArabicDigits(String input) => input.split('').map((c) {
      final i = int.tryParse(c);
      return i != null ? arabicDigits[i] : c;
    }).join();

    final formattedDist = '${toArabicDigits(km.toStringAsFixed(0))} كم';
    final formattedDuration = '${toArabicDigits(duration.toString())} دقيقة';
    final validationError = Validators.validateEndpoints(pickupAddr, dropoffAddr);

    emit(state.copyWith(
      pickupAddress: pickupAddr,
      pickupLat: pLat,
      pickupLng: pLng,
      dropoffAddress: dropoffAddr,
      dropoffLat: dLat,
      dropoffLng: dLng,
      estimatedDistance: formattedDist,
      estimatedDuration: formattedDuration,
      farePerSeat: fare,
      errorMessage: validationError,
    ));
  }
}
