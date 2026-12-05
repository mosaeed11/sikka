import 'package:equatable/equatable.dart';

enum RideRequestStatus {
  pending,
  accepted,
  rejected,
  expired,
}

/// State for Screen 07: Ride Requests (طلبات الركوب)
class RideRequestsState extends Equatable {
  final bool hasPendingRequest;
  final String? pendingRequestId;
  final String? activeRideId;
  final String rideTitle;
  final int secondsLeft;
  final RideRequestStatus primaryRequestStatus;
  final int totalCapacity;
  final int currentlyBooked;
  final List<String> confirmedPassengers;
  final int requestFare;
  final int requestSeats;
  final String requestPassengerName;
  final double requestPassengerRating;
  final String queuedPassengerName;
  final int queuedRequestFare;
  final int queuedRequestSeats;
  final String requestPickup;
  final String requestDropoff;
  final bool isLoading;

  const RideRequestsState({
    this.hasPendingRequest = false,
    this.pendingRequestId,
    this.activeRideId,
    this.rideTitle = 'لا توجد رحلة نشطة حالياً',
    this.secondsLeft = 10,
    this.primaryRequestStatus = RideRequestStatus.pending,
    this.totalCapacity = 4,
    this.currentlyBooked = 0,
    this.confirmedPassengers = const [],
    this.requestFare = 0,
    this.requestSeats = 1,
    this.requestPassengerName = '',
    this.requestPassengerRating = 5.0,
    this.queuedPassengerName = '',
    this.queuedRequestFare = 0,
    this.queuedRequestSeats = 1,
    this.requestPickup = '',
    this.requestDropoff = '',
    this.isLoading = false,
  });

  bool get isAccepted => primaryRequestStatus == RideRequestStatus.accepted;
  bool get isRejected => primaryRequestStatus == RideRequestStatus.rejected;
  int get activeBookedSeats => isAccepted ? currentlyBooked + requestSeats : currentlyBooked;
  bool get isFull => totalCapacity > 0 && activeBookedSeats >= totalCapacity;

  RideRequestsState copyWith({
    bool? hasPendingRequest,
    String? pendingRequestId,
    String? activeRideId,
    String? rideTitle,
    int? secondsLeft,
    RideRequestStatus? primaryRequestStatus,
    int? totalCapacity,
    int? currentlyBooked,
    List<String>? confirmedPassengers,
    int? requestFare,
    int? requestSeats,
    String? requestPassengerName,
    double? requestPassengerRating,
    String? queuedPassengerName,
    int? queuedRequestFare,
    int? queuedRequestSeats,
    String? requestPickup,
    String? requestDropoff,
    bool? isLoading,
  }) {
    return RideRequestsState(
      hasPendingRequest: hasPendingRequest ?? this.hasPendingRequest,
      pendingRequestId: pendingRequestId ?? this.pendingRequestId,
      activeRideId: activeRideId ?? this.activeRideId,
      rideTitle: rideTitle ?? this.rideTitle,
      secondsLeft: secondsLeft ?? this.secondsLeft,
      primaryRequestStatus: primaryRequestStatus ?? this.primaryRequestStatus,
      totalCapacity: totalCapacity ?? this.totalCapacity,
      currentlyBooked: currentlyBooked ?? this.currentlyBooked,
      confirmedPassengers: confirmedPassengers ?? this.confirmedPassengers,
      requestFare: requestFare ?? this.requestFare,
      requestSeats: requestSeats ?? this.requestSeats,
      requestPassengerName: requestPassengerName ?? this.requestPassengerName,
      requestPassengerRating: requestPassengerRating ?? this.requestPassengerRating,
      queuedPassengerName: queuedPassengerName ?? this.queuedPassengerName,
      queuedRequestFare: queuedRequestFare ?? this.queuedRequestFare,
      queuedRequestSeats: queuedRequestSeats ?? this.queuedRequestSeats,
      requestPickup: requestPickup ?? this.requestPickup,
      requestDropoff: requestDropoff ?? this.requestDropoff,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [
        hasPendingRequest,
        pendingRequestId,
        activeRideId,
        rideTitle,
        secondsLeft,
        primaryRequestStatus,
        totalCapacity,
        currentlyBooked,
        confirmedPassengers,
        requestFare,
        requestSeats,
        requestPassengerName,
        requestPassengerRating,
        queuedPassengerName,
        queuedRequestFare,
        queuedRequestSeats,
        requestPickup,
        requestDropoff,
        isLoading,
      ];
}
