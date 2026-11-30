import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/ride_model.dart';
import 'active_ride_state.dart';

class ActiveRideCubit extends Cubit<ActiveRideState> {
  ActiveRideCubit({RideModel? initialRide})
      : super(
          ActiveRideState(
            ride: initialRide ??
                RideModel(
                  id: 'ride_active_01',
                  captainId: 'captain_01',
                  captainName: 'أحمد محمد',
                  captainAvatar: null,
                  captainRating: 4.9,
                  pickupTitle: 'محطة مترو المعادي',
                  pickupLat: 29.9600,
                  pickupLng: 31.2580,
                  dropoffTitle: 'ميدان التحرير، وسط البلد',
                  dropoffLat: 30.0444,
                  dropoffLng: 31.2357,
                  departureTime: DateTime.now().add(const Duration(minutes: 5)),
                  seatPrice: 45.0,
                  availableSeats: 1,
                  totalSeats: 3,
                ),
            passengers: const [
              ActivePassenger(
                name: 'محمد سعيد',
                seat: 'مقعد أمامي',
                isBoarded: true,
                dropoffTitle: 'ميدان التحرير',
              ),
              ActivePassenger(
                name: 'كريم عادل',
                seat: 'مقعد خلفي يمين',
                isBoarded: false,
                dropoffTitle: 'الدقي',
              ),
            ],
          ),
        );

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
          ? 'تنبيه: تم رصد انحراف طفيف عن خط السير المتفق عليه (طريق النصر).'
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
