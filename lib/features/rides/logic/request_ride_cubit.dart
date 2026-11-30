import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/storage/app_preferences.dart';
import '../../../core/utils/corridor_matcher.dart';
import '../../../core/utils/egyptian_locations.dart';
import '../../../core/utils/sikka_pricing_calculator.dart';
import '../../../core/utils/validators.dart';
import 'request_ride_state.dart';

/// Cubit for Screen 02: Request Ride (حدد سِكّتك)
class RequestRideCubit extends Cubit<RequestRideState> {
  RequestRideCubit({
    String? initialPickup,
    String? initialDropoff,
  }) : super(const RequestRideState()) {
    final season = AppPreferences.season;
    if (season == 'summer') {
      emit(state.copyWith(isSummerSeason: true));
    }
    if (initialPickup != null && initialPickup.isNotEmpty) {
      updatePickupAddress(initialPickup);
    }
    if (initialDropoff != null && initialDropoff.isNotEmpty) {
      updateDropoffAddress(initialDropoff);
    }
  }

  /// Switch between instant (دلوقتي) and scheduled (لاحقًا)
  void setTimingMode({required bool isInstant}) {
    emit(state.copyWith(isInstant: isInstant));
  }

  /// Change passenger count (1, 2, or 3)
  void setPassengerCount(int count) {
    if (count < 1 || count > 3) return;
    emit(state.copyWith(passengerCount: count));
  }

  /// Toggle or set active pin target (pickup vs dropoff)
  void setPinTarget(PinTarget target) {
    emit(state.copyWith(activePinTarget: target));
  }

  /// Toggle season between winter (❄️ default) and summer (☀️ AC)
  void toggleSeason() {
    final newSeason = !state.isSummerSeason;
    AppPreferences.setSeason(newSeason ? 'summer' : 'winter');
    emit(state.copyWith(isSummerSeason: newSeason));
    _recalculateRoute(
      pickupAddr: state.pickupAddress,
      pLat: state.pickupLat,
      pLng: state.pickupLng,
      dropoffAddr: state.dropoffAddress,
      dLat: state.dropoffLat,
      dLng: state.dropoffLng,
    );
  }

  /// User taps on map or drags pin to set coordinate freely
  void updatePinLocation(LatLng point) {
    if (state.activePinTarget.isPickup) {
      final snapResult = CorridorMatcher.snapToNearestCorridor(point);
      final resolvedName = CorridorMatcher.resolveAreaName(point);
      _recalculateRoute(
        pickupAddr: resolvedName,
        pLat: point.latitude,
        pLng: point.longitude,
        dropoffAddr: state.dropoffAddress,
        dLat: state.dropoffLat,
        dLng: state.dropoffLng,
        meetingAddr: snapResult.meetingAddress,
        mLat: snapResult.meetingLatLng.latitude,
        mLng: snapResult.meetingLatLng.longitude,
        advice: snapResult.note,
      );
    } else {
      final resolvedName = CorridorMatcher.resolveAreaName(point);
      _recalculateRoute(
        pickupAddr: state.pickupAddress,
        pLat: state.pickupLat,
        pLng: state.pickupLng,
        dropoffAddr: resolvedName,
        dLat: point.latitude,
        dLng: point.longitude,
      );
    }
  }

  /// Update pickup point and recalculate distance, time, and fare
  void updatePickupAddress(String address, [double? lat, double? lng]) {
    final loc = EgyptianLocations.resolveLocation(address, isDropoff: false);
    final pLat = lat ?? loc.lat;
    final pLng = lng ?? loc.lng;
    final snapResult = CorridorMatcher.snapToNearestCorridor(LatLng(pLat, pLng));

    _recalculateRoute(
      pickupAddr: address,
      pLat: pLat,
      pLng: pLng,
      dropoffAddr: state.dropoffAddress,
      dLat: state.dropoffLat,
      dLng: state.dropoffLng,
      meetingAddr: snapResult.meetingAddress,
      mLat: snapResult.meetingLatLng.latitude,
      mLng: snapResult.meetingLatLng.longitude,
      advice: snapResult.note,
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
    final snapResult = CorridorMatcher.snapToNearestCorridor(LatLng(state.dropoffLat, state.dropoffLng));
    _recalculateRoute(
      pickupAddr: state.dropoffAddress,
      pLat: state.dropoffLat,
      pLng: state.dropoffLng,
      dropoffAddr: state.pickupAddress,
      dLat: state.pickupLat,
      dLng: state.pickupLng,
      meetingAddr: snapResult.meetingAddress,
      mLat: snapResult.meetingLatLng.latitude,
      mLng: snapResult.meetingLatLng.longitude,
      advice: snapResult.note,
    );
  }

  void _recalculateRoute({
    required String pickupAddr,
    required double pLat,
    required double pLng,
    required String dropoffAddr,
    required double dLat,
    required double dLng,
    String? meetingAddr,
    double? mLat,
    double? mLng,
    String? advice,
  }) {
    final km = EgyptianLocations.calculateDistanceKm(LatLng(pLat, pLng), LatLng(dLat, dLng));
    final duration = EgyptianLocations.calculateEstimatedMinutes(km);

    // Calculate fare per seat using official Sikka Pricing Formula (default 3 passenger carpool)
    final breakdown = SikkaPricingCalculator.calculateBreakdown(
      distanceKm: km,
      season: state.isSummerSeason ? SikkaSeason.summer : SikkaSeason.winter,
      passengerCount: SikkaPricingCalculator.defaultPassengerCount,
    );
    final fare = breakdown.finalPassengerFare.round();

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
      meetingPointAddress: meetingAddr ?? state.meetingPointAddress,
      meetingPointLat: mLat ?? state.meetingPointLat,
      meetingPointLng: mLng ?? state.meetingPointLng,
      walkingAdvice: advice ?? state.walkingAdvice,
      estimatedDistance: formattedDist,
      estimatedDuration: formattedDuration,
      farePerSeat: fare,
      fareBreakdown: breakdown,
      errorMessage: validationError,
    ));
  }
}
