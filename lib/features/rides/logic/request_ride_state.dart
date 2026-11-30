import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/utils/sikka_pricing_calculator.dart';

enum PinTarget {
  pickup,
  dropoff;

  bool get isPickup => this == PinTarget.pickup;
  bool get isDropoff => this == PinTarget.dropoff;
  String get labelArabic => this == PinTarget.pickup ? 'نقطة الانطلاق (البداية)' : 'نقطة الوصول (النهاية)';
}

/// State for Screen 02: Request Ride (حدد سِكّتك)
class RequestRideState extends Equatable {
  final bool isInstant;
  final int passengerCount;
  final bool isSummerSeason;
  final PinTarget activePinTarget;
  final String pickupAddress;
  final double pickupLat;
  final double pickupLng;
  final String meetingPointAddress;
  final double meetingPointLat;
  final double meetingPointLng;
  final String walkingAdvice;
  final String dropoffAddress;
  final double dropoffLat;
  final double dropoffLng;
  final String estimatedDuration;
  final String estimatedDistance;
  final int farePerSeat;
  final SikkaFareBreakdown? fareBreakdown;
  final List<LatLng> routePoints;
  final bool isLoading;
  final String? errorMessage;

  const RequestRideState({
    this.isInstant = true,
    this.passengerCount = 1,
    this.isSummerSeason = false,
    this.activePinTarget = PinTarget.pickup,
    this.pickupAddress = 'المعادي — ميدان الحرية',
    this.pickupLat = 29.9602,
    this.pickupLng = 31.2569,
    this.meetingPointAddress = 'شارع ٩ الرئيسي',
    this.meetingPointLat = 29.9715,
    this.meetingPointLng = 31.2820,
    this.walkingAdvice = 'وفرنا وقت الكابتن ومنعنا الدخول في شوارع ضيقة لسلاسة السِكّة.',
    this.dropoffAddress = 'التجمع الخامس — كونكورد بلازا',
    this.dropoffLat = 30.0240,
    this.dropoffLng = 31.4720,
    this.estimatedDuration = '٣٥ دقيقة',
    this.estimatedDistance = '٢٤ كم',
    this.farePerSeat = 45,
    this.fareBreakdown,
    this.routePoints = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  LatLng get pickupPoint => LatLng(pickupLat, pickupLng);
  LatLng get dropoffPoint => LatLng(dropoffLat, dropoffLng);
  LatLng get meetingPoint => LatLng(
        meetingPointLat != 0 ? meetingPointLat : (pickupLat + dropoffLat) / 2 + 0.003,
        meetingPointLng != 0 ? meetingPointLng : (pickupLng + dropoffLng) / 2 + 0.005,
      );

  List<LatLng> get effectiveRoutePoints =>
      routePoints.isNotEmpty ? routePoints : [pickupPoint, dropoffPoint];

  int get totalEstimatedFare => farePerSeat * passengerCount;

  RequestRideState copyWith({
    bool? isInstant,
    int? passengerCount,
    bool? isSummerSeason,
    PinTarget? activePinTarget,
    String? pickupAddress,
    double? pickupLat,
    double? pickupLng,
    String? meetingPointAddress,
    double? meetingPointLat,
    double? meetingPointLng,
    String? walkingAdvice,
    String? dropoffAddress,
    double? dropoffLat,
    double? dropoffLng,
    String? estimatedDuration,
    String? estimatedDistance,
    int? farePerSeat,
    SikkaFareBreakdown? fareBreakdown,
    List<LatLng>? routePoints,
    bool? isLoading,
    String? errorMessage,
  }) {
    return RequestRideState(
      isInstant: isInstant ?? this.isInstant,
      passengerCount: passengerCount ?? this.passengerCount,
      isSummerSeason: isSummerSeason ?? this.isSummerSeason,
      activePinTarget: activePinTarget ?? this.activePinTarget,
      pickupAddress: pickupAddress ?? this.pickupAddress,
      pickupLat: pickupLat ?? this.pickupLat,
      pickupLng: pickupLng ?? this.pickupLng,
      meetingPointAddress: meetingPointAddress ?? this.meetingPointAddress,
      meetingPointLat: meetingPointLat ?? this.meetingPointLat,
      meetingPointLng: meetingPointLng ?? this.meetingPointLng,
      walkingAdvice: walkingAdvice ?? this.walkingAdvice,
      dropoffAddress: dropoffAddress ?? this.dropoffAddress,
      dropoffLat: dropoffLat ?? this.dropoffLat,
      dropoffLng: dropoffLng ?? this.dropoffLng,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
      estimatedDistance: estimatedDistance ?? this.estimatedDistance,
      farePerSeat: farePerSeat ?? this.farePerSeat,
      fareBreakdown: fareBreakdown ?? this.fareBreakdown,
      routePoints: routePoints ?? this.routePoints,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        isInstant,
        passengerCount,
        isSummerSeason,
        activePinTarget,
        pickupAddress,
        pickupLat,
        pickupLng,
        meetingPointAddress,
        meetingPointLat,
        meetingPointLng,
        walkingAdvice,
        dropoffAddress,
        dropoffLat,
        dropoffLng,
        estimatedDuration,
        estimatedDistance,
        farePerSeat,
        fareBreakdown,
        routePoints,
        isLoading,
        errorMessage,
      ];
}
