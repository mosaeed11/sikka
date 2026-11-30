import 'package:equatable/equatable.dart';
import '../data/ride_model.dart';

enum ActiveRideStage {
  waitingPickup, // في انتظار وصول الكابتن
  inProgress,    // في الطريق إلى الوجهة
  arrived,       // وصلت بالسلامة
  cancelled,     // تم إلغاء الرحلة
}

class ActivePassenger extends Equatable {
  final String name;
  final String seat;
  final bool isBoarded;
  final String dropoffTitle;

  const ActivePassenger({
    required this.name,
    required this.seat,
    this.isBoarded = false,
    required this.dropoffTitle,
  });

  ActivePassenger copyWith({
    String? name,
    String? seat,
    bool? isBoarded,
    String? dropoffTitle,
  }) {
    return ActivePassenger(
      name: name ?? this.name,
      seat: seat ?? this.seat,
      isBoarded: isBoarded ?? this.isBoarded,
      dropoffTitle: dropoffTitle ?? this.dropoffTitle,
    );
  }

  @override
  List<Object?> get props => [name, seat, isBoarded, dropoffTitle];
}

class ActiveRideState extends Equatable {
  final RideModel ride;
  final ActiveRideStage stage;
  final double currentLat;
  final double currentLng;
  final double distanceRemainingKm;
  final int minutesRemaining;
  final bool isOffRoute;
  final bool isSosActive;
  final List<ActivePassenger> passengers;
  final bool isLoading;
  final String? alertMessage;

  const ActiveRideState({
    required this.ride,
    this.stage = ActiveRideStage.waitingPickup,
    this.currentLat = 29.9650,
    this.currentLng = 31.2650,
    this.distanceRemainingKm = 1.4,
    this.minutesRemaining = 8,
    this.isOffRoute = false,
    this.isSosActive = false,
    this.passengers = const [],
    this.isLoading = false,
    this.alertMessage,
  });

  ActiveRideState copyWith({
    RideModel? ride,
    ActiveRideStage? stage,
    double? currentLat,
    double? currentLng,
    double? distanceRemainingKm,
    int? minutesRemaining,
    bool? isOffRoute,
    bool? isSosActive,
    List<ActivePassenger>? passengers,
    bool? isLoading,
    String? alertMessage,
  }) {
    return ActiveRideState(
      ride: ride ?? this.ride,
      stage: stage ?? this.stage,
      currentLat: currentLat ?? this.currentLat,
      currentLng: currentLng ?? this.currentLng,
      distanceRemainingKm: distanceRemainingKm ?? this.distanceRemainingKm,
      minutesRemaining: minutesRemaining ?? this.minutesRemaining,
      isOffRoute: isOffRoute ?? this.isOffRoute,
      isSosActive: isSosActive ?? this.isSosActive,
      passengers: passengers ?? this.passengers,
      isLoading: isLoading ?? this.isLoading,
      alertMessage: alertMessage,
    );
  }

  @override
  List<Object?> get props => [
        ride,
        stage,
        currentLat,
        currentLng,
        distanceRemainingKm,
        minutesRemaining,
        isOffRoute,
        isSosActive,
        passengers,
        isLoading,
        alertMessage,
      ];
}
