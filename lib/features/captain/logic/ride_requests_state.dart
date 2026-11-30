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
  final int requestFare;
  final int requestSeats;
  final String requestPassengerName;
  final String queuedPassengerName;
  final String requestPickup;
  final String requestDropoff;

  const RideRequestsState({
    this.secondsLeft = 5,
    this.primaryRequestStatus = RideRequestStatus.pending,
    this.totalCapacity = 3,
    this.currentlyBooked = 2,
    this.confirmedPassengers = const ['كريم م.', 'أحمد س.'],
    this.requestFare = 50,
    this.requestSeats = 1,
    this.requestPassengerName = 'عمر خالد',
    this.queuedPassengerName = 'سارة محمود',
    this.requestPickup = 'محطة مترو المعادي (على طريقك تماماً)',
    this.requestDropoff = 'شارع التسعين - عند الداون تاون',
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
    int? requestFare,
    int? requestSeats,
    String? requestPassengerName,
    String? queuedPassengerName,
    String? requestPickup,
    String? requestDropoff,
  }) {
    return RideRequestsState(
      secondsLeft: secondsLeft ?? this.secondsLeft,
      primaryRequestStatus: primaryRequestStatus ?? this.primaryRequestStatus,
      totalCapacity: totalCapacity ?? this.totalCapacity,
      currentlyBooked: currentlyBooked ?? this.currentlyBooked,
      confirmedPassengers: confirmedPassengers ?? this.confirmedPassengers,
      requestFare: requestFare ?? this.requestFare,
      requestSeats: requestSeats ?? this.requestSeats,
      requestPassengerName: requestPassengerName ?? this.requestPassengerName,
      queuedPassengerName: queuedPassengerName ?? this.queuedPassengerName,
      requestPickup: requestPickup ?? this.requestPickup,
      requestDropoff: requestDropoff ?? this.requestDropoff,
    );
  }

  @override
  List<Object?> get props => [
        secondsLeft,
        primaryRequestStatus,
        totalCapacity,
        currentlyBooked,
        confirmedPassengers,
        requestFare,
        requestSeats,
        requestPassengerName,
        queuedPassengerName,
        requestPickup,
        requestDropoff,
      ];
}
