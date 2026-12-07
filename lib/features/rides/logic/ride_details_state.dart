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
  final String lastRequestId;
  final String captainName;
  final double captainRating;
  final String carModel;
  final String carColor;
  final String carPlate;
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
    this.rideId = '',
    this.lastRequestId = '',
    this.captainName = 'كابتن سِكّة',
    this.captainRating = 5.0,
    this.carModel = '',
    this.carColor = '',
    this.carPlate = '',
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
    String? lastRequestId,
    String? captainName,
    double? captainRating,
    String? carModel,
    String? carColor,
    String? carPlate,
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
      lastRequestId: lastRequestId ?? this.lastRequestId,
      captainName: captainName ?? this.captainName,
      captainRating: captainRating ?? this.captainRating,
      carModel: carModel ?? this.carModel,
      carColor: carColor ?? this.carColor,
      carPlate: carPlate ?? this.carPlate,
      pickupLocation: pickupLocation ?? this.pickupLocation,
      dropoffLocation: dropoffLocation ?? this.dropoffLocation,
      isBookingSubmitted: isBookingSubmitted ?? this.isBookingSubmitted,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        selectedSeatIndex,
        paymentMethod,
        fare,
        seatsCount,
        rideId,
        lastRequestId,
        captainName,
        captainRating,
        carModel,
        carColor,
        carPlate,
        pickupLocation,
        dropoffLocation,
        isBookingSubmitted,
        isLoading,
        errorMessage,
      ];
}
