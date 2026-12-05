import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bookings/data/requests_repo.dart';
import '../data/ride_model.dart';
import 'active_ride_state.dart';

class ActiveRideCubit extends Cubit<ActiveRideState> {
  final RequestsRepo _requestsRepo;

  ActiveRideCubit({RideModel? initialRide, RequestsRepo? requestsRepo})
      : _requestsRepo = requestsRepo ?? RequestsRepo(),
        super(
          ActiveRideState(
            ride: initialRide ??
                RideModel(
                  id: '',
                  captainId: '',
                  captainName: 'كابتن سِكّة',
                  captainAvatar: null,
                  captainRating: 5.0,
                  pickupTitle: '',
                  pickupLat: 30.0444,
                  pickupLng: 31.2357,
                  dropoffTitle: '',
                  dropoffLat: 30.0444,
                  dropoffLng: 31.2357,
                  departureTime: DateTime.now(),
                  seatPrice: 0.0,
                  availableSeats: 0,
                  totalSeats: 3,
                ),
            passengers: const [],
          ),
        ) {
    if (initialRide != null && initialRide.id.isNotEmpty) {
      loadRidePassengers(initialRide.id, initialRide.dropoffTitle);
    }
  }

  /// Load real accepted passengers for this active ride from Supabase
  Future<void> loadRidePassengers(String rideId, String dropoffTitle) async {
    try {
      final names = await _requestsRepo.getAcceptedPassengerNamesForRide(rideId);
      if (isClosed || names.isEmpty) return;
      final list = names
          .map((n) => ActivePassenger(
                name: n,
                seat: 'مقعد محجوز',
                isBoarded: state.stage != ActiveRideStage.waitingPickup,
                dropoffTitle: dropoffTitle,
              ))
          .toList();
      emit(state.copyWith(passengers: list));
    } catch (_) {}
  }

  /// Confirm that the passenger has boarded the car
  void confirmBoarded() {
    emit(state.copyWith(
      stage: ActiveRideStage.inProgress,
      distanceRemainingKm: 6.8,
      minutesRemaining: 15,
      alertMessage: 'تم تأكيد ركوبك! نتمنى لك رحلة مريحة وآمنة.',
    ));
  }

  /// Confirm arrival at final destination
  void confirmArrival() {
    emit(state.copyWith(
      stage: ActiveRideStage.arrived,
      distanceRemainingKm: 0.0,
      minutesRemaining: 0,
      alertMessage: 'حمد الله على سلامتك! وصلت إلى وجهتك بسلام.',
    ));
  }

  /// Toggle SOS emergency mode
  void toggleSos() {
    final nextState = !state.isSosActive;
    emit(state.copyWith(
      isSosActive: nextState,
      alertMessage: nextState
          ? 'تم تفعيل وضع الطوارئ ومشاركة موقعك المباشر مع جهات الأمان.'
          : 'تم إيقاف وضع الطوارئ.',
    ));
  }

  /// Toggle off-route deviation warning
  void toggleRouteDeviation() {
    final nextOffRoute = !state.isOffRoute;
    emit(state.copyWith(
      isOffRoute: nextOffRoute,
      alertMessage: nextOffRoute
          ? 'تنبيه: تم رصد انحراف طفيف عن خط السير المتفق عليه.'
          : 'عادت السيارة إلى المسار الرئيسي المعتمد.',
    ));
  }

  /// Update location coordinates
  void updateLocation({
    required double lat,
    required double lng,
    required double remainingKm,
    required int remainingMinutes,
  }) {
    emit(state.copyWith(
      currentLat: lat,
      currentLng: lng,
      distanceRemainingKm: remainingKm,
      minutesRemaining: remainingMinutes,
    ));
  }

  /// Cancel ride
  void cancelRide(String reason) {
    emit(state.copyWith(
      stage: ActiveRideStage.cancelled,
      alertMessage: 'تم إلغاء الرحلة: $reason',
    ));
  }
}
