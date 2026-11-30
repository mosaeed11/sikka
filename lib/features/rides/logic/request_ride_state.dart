import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

/// State for Screen 02: Request Ride (حدد سِكّتك)
class RequestRideState extends Equatable {
  final bool isInstant;
  final int passengerCount;
  final String pickupAddress;
  final double pickupLat;
  final double pickupLng;
  final String meetingPointAddress;
  final String dropoffAddress;
  final double dropoffLat;
  final double dropoffLng;
  final String estimatedDuration;
  final String estimatedDistance;
  final int farePerSeat;
  final bool isLoading;
  final String? errorMessage;

  const RequestRideState({
    this.isInstant = true,
    this.passengerCount = 1,
    this.pickupAddress = 'المعادي — ميدان الحرية',
    this.pickupLat = 29.9602,
    this.pickupLng = 31.2569,
    this.meetingPointAddress = 'شارع ٩ الرئيسي',
    this.dropoffAddress = 'التجمع الخامس — كونكورد بلازا',
    this.dropoffLat = 30.0240,
    this.dropoffLng = 31.4720,
    this.estimatedDuration = '٣٥ دقيقة',
    this.estimatedDistance = '٢٤ كم',
    this.farePerSeat = 45,
    this.isLoading = false,
    this.errorMessage,
  });

  LatLng get pickupPoint => LatLng(pickupLat, pickupLng);
  LatLng get dropoffPoint => LatLng(dropoffLat, dropoffLng);
  LatLng get meetingPoint => LatLng(
        (pickupLat + dropoffLat) / 2 + 0.003,
        (pickupLng + dropoffLng) / 2 + 0.005,
      );

  int get totalEstimatedFare => farePerSeat * passengerCount;

  RequestRideState copyWith({
    bool? isInstant,
    int? passengerCount,
    String? pickupAddress,
    double? pickupLat,
    double? pickupLng,
    String? meetingPointAddress,
    String? dropoffAddress,
    double? dropoffLat,
    double? dropoffLng,
    String? estimatedDuration,
    String? estimatedDistance,
    int? farePerSeat,
    bool? isLoading,
    String? errorMessage,
  }) {
    return RequestRideState(
      isInstant: isInstant ?? this.isInstant,
      passengerCount: passengerCount ?? this.passengerCount,
      pickupAddress: pickupAddress ?? this.pickupAddress,
      pickupLat: pickupLat ?? this.pickupLat,
      pickupLng: pickupLng ?? this.pickupLng,
      meetingPointAddress: meetingPointAddress ?? this.meetingPointAddress,
      dropoffAddress: dropoffAddress ?? this.dropoffAddress,
      dropoffLat: dropoffLat ?? this.dropoffLat,
      dropoffLng: dropoffLng ?? this.dropoffLng,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
      estimatedDistance: estimatedDistance ?? this.estimatedDistance,
      farePerSeat: farePerSeat ?? this.farePerSeat,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        isInstant,
        passengerCount,
        pickupAddress,
        pickupLat,
        pickupLng,
        meetingPointAddress,
        dropoffAddress,
        dropoffLat,
        dropoffLng,
        estimatedDuration,
        estimatedDistance,
        farePerSeat,
        isLoading,
        errorMessage,
      ];
}
