import 'package:equatable/equatable.dart';

enum PaymentMethod {
  cash,
  wallet,
}

/// State for Screen 04: Ride Details (تفاصيل الرحلة)
class RideDetailsState extends Equatable {
  final int selectedSeatIndex;
  final PaymentMethod paymentMethod;
  final int fare; // سعر المقعد الواحد
  final int seatsCount; // عدد المقاعد المحجوزة
  final String rideId;
  final String captainName;
  final String pickupLocation;
  final String dropoffLocation;
  final bool isBookingSubmitted;
  final bool isLoading;
  final String? errorMessage;

  const RideDetailsState({
    this.selectedSeatIndex = 1,
    this.paymentMethod = PaymentMethod.cash,
    this.fare = 45,
    this.seatsCount = 1,
    this.rideId = 'ride_1',
    this.captainName = 'كابتن سِكّة',
    this.pickupLocation = 'محطة مترو المعادي (شارع ٩)',
    this.dropoffLocation = 'التجمع الخامس (شارع التسعين الجنوبي)',
    this.isBookingSubmitted = false,
    this.isLoading = false,
    this.errorMessage,
  });

  /// حساب التكلفة الإجمالية بناءً على عدد المقاعد والمسافة
  int get totalFare => fare * (seatsCount > 0 ? seatsCount : 1);

  RideDetailsState copyWith({
    int? selectedSeatIndex,
    PaymentMethod? paymentMethod,
    int? fare,
    int? seatsCount,
    String? rideId,
    String? captainName,
    String? pickupLocation,
    String? dropoffLocation,
    bool? isBookingSubmitted,
    bool? isLoading,
    String? errorMessage,
  }) {
    return RideDetailsState(
      selectedSeatIndex: selectedSeatIndex ?? this.selectedSeatIndex,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      fare: fare ?? this.fare,
      seatsCount: seatsCount ?? this.seatsCount,
      rideId: rideId ?? this.rideId,
      captainName: captainName ?? this.captainName,
      pickupLocation: pickupLocation ?? this.pickupLocation,
      dropoffLocation: dropoffLocation ?? this.dropoffLocation,
      isBookingSubmitted: isBookingSubmitted ?? this.isBookingSubmitted,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        selectedSeatIndex,
        paymentMethod,
        fare,
        seatsCount,
        rideId,
        captainName,
        pickupLocation,
        dropoffLocation,
        isBookingSubmitted,
        isLoading,
        errorMessage,
      ];
}
