import 'package:equatable/equatable.dart';

enum RideRequestStatus {
  pending,
  accepted,
  rejected,
  expired,
}

/// State for Screen 07: Ride Requests (طلبات الركوب)
class RideRequestsState extends Equatable {
  final int secondsLeft;
  final RideRequestStatus primaryRequestStatus;
  final int totalCapacity;
  final int currentlyBooked;
  final List<String> confirmedPassengers;

  const RideRequestsState({
    this.secondsLeft = 5,
    this.primaryRequestStatus = RideRequestStatus.pending,
    this.totalCapacity = 3,
    this.currentlyBooked = 2,
    this.confirmedPassengers = const ['كريم م.', 'أحمد س.'],
  });

  bool get isAccepted => primaryRequestStatus == RideRequestStatus.accepted;
  bool get isRejected => primaryRequestStatus == RideRequestStatus.rejected;
  int get activeBookedSeats => isAccepted ? currentlyBooked + 1 : currentlyBooked;
  bool get isFull => activeBookedSeats >= totalCapacity;

  RideRequestsState copyWith({
    int? secondsLeft,
    RideRequestStatus? primaryRequestStatus,
    int? totalCapacity,
    int? currentlyBooked,
    List<String>? confirmedPassengers,
  }) {
    return RideRequestsState(
      secondsLeft: secondsLeft ?? this.secondsLeft,
      primaryRequestStatus: primaryRequestStatus ?? this.primaryRequestStatus,
      totalCapacity: totalCapacity ?? this.totalCapacity,
      currentlyBooked: currentlyBooked ?? this.currentlyBooked,
      confirmedPassengers: confirmedPassengers ?? this.confirmedPassengers,
    );
  }

  @override
  List<Object?> get props => [
        secondsLeft,
        primaryRequestStatus,
        totalCapacity,
        currentlyBooked,
        confirmedPassengers,
      ];
}
