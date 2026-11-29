import 'package:equatable/equatable.dart';

/// State for Screen 02: Request Ride (حدد سِكّتك)
class RequestRideState extends Equatable {
  final bool isInstant;
  final int passengerCount;
  final String pickupAddress;
  final String meetingPointAddress;
  final String dropoffAddress;
  final String estimatedDuration;
  final String estimatedDistance;
  final int farePerSeat;
  final bool isLoading;
  final String? errorMessage;

  const RequestRideState({
    this.isInstant = true,
    this.passengerCount = 1,
    this.pickupAddress = 'المعادي — ميدان الحرية',
    this.meetingPointAddress = 'شارع ٩ (نقطة الالتقاء)',
    this.dropoffAddress = 'التجمع الخامس — كونكورد بلازا',
    this.estimatedDuration = '٣٥ دقيقة',
    this.estimatedDistance = '٢٤ كم',
    this.farePerSeat = 45,
    this.isLoading = false,
    this.errorMessage,
  });

  int get totalEstimatedFare => farePerSeat * passengerCount;

  RequestRideState copyWith({
    bool? isInstant,
    int? passengerCount,
    String? pickupAddress,
    String? meetingPointAddress,
    String? dropoffAddress,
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
      meetingPointAddress: meetingPointAddress ?? this.meetingPointAddress,
      dropoffAddress: dropoffAddress ?? this.dropoffAddress,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
      estimatedDistance: estimatedDistance ?? this.estimatedDistance,
      farePerSeat: farePerSeat ?? this.farePerSeat,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        isInstant,
        passengerCount,
        pickupAddress,
        meetingPointAddress,
        dropoffAddress,
        estimatedDuration,
        estimatedDistance,
        farePerSeat,
        isLoading,
        errorMessage,
      ];
}
