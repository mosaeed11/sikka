import 'package:equatable/equatable.dart';

enum PaymentMethod {
  cash,
  wallet,
}

/// State for Screen 04: Ride Details (تفاصيل الرحلة)
class RideDetailsState extends Equatable {
  final int selectedSeatIndex;
  final PaymentMethod paymentMethod;
  final int fare;
  final bool isBookingSubmitted;
  final bool isLoading;
  final String? errorMessage;

  const RideDetailsState({
    this.selectedSeatIndex = 1,
    this.paymentMethod = PaymentMethod.cash,
    this.fare = 45,
    this.isBookingSubmitted = false,
    this.isLoading = false,
    this.errorMessage,
  });

  RideDetailsState copyWith({
    int? selectedSeatIndex,
    PaymentMethod? paymentMethod,
    int? fare,
    bool? isBookingSubmitted,
    bool? isLoading,
    String? errorMessage,
  }) {
    return RideDetailsState(
      selectedSeatIndex: selectedSeatIndex ?? this.selectedSeatIndex,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      fare: fare ?? this.fare,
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
        isBookingSubmitted,
        isLoading,
        errorMessage,
      ];
}
