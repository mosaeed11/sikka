import 'package:equatable/equatable.dart';
import '../data/ride_model.dart';

/// Data model representing an upcoming confirmed ride for the passenger
class UpcomingRideInfo extends Equatable {
  final String id;
  final String captainName;
  final String captainPhone;
  final String captainRating;
  final String carModel;
  final String carColor;
  final String carPlate;
  final String departureTime;
  final String from;
  final String to;
  final int fare;
  final String status;

  const UpcomingRideInfo({
    required this.id,
    required this.captainName,
    required this.captainPhone,
    required this.captainRating,
    required this.carModel,
    required this.carColor,
    required this.carPlate,
    required this.departureTime,
    required this.from,
    required this.to,
    required this.fare,
    this.status = 'مؤكدة',
  });

  @override
  List<Object?> get props => [
        id,
        captainName,
        captainPhone,
        captainRating,
        carModel,
        carColor,
        carPlate,
        departureTime,
        from,
        to,
        fare,
        status,
      ];
}

/// Data model representing a previous ride item in history
class PreviousRideInfo extends Equatable {
  final String destination;
  final String date;
  final int fare;
  final String captainName;

  const PreviousRideInfo({
    required this.destination,
    required this.date,
    required this.fare,
    required this.captainName,
  });

  @override
  List<Object?> get props => [destination, date, fare, captainName];
}

/// State for Passenger HomeScreen
class PassengerHomeState extends Equatable {
  final int currentNavIndex;
  final String pickupQuery;
  final String destinationQuery;
  final String selectedQuickChip;
  final UpcomingRideInfo? upcomingRide;
  final List<PreviousRideInfo> previousRides;
  final List<RideModel> activeNearbyRides;
  final bool isLoading;
  final String? errorMessage;

  const PassengerHomeState({
    this.currentNavIndex = 0,
    this.pickupQuery = 'المعادي — محطة المترو',
    this.destinationQuery = '',
    this.selectedQuickChip = '',
    this.upcomingRide,
    this.previousRides = const [],
    this.activeNearbyRides = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  PassengerHomeState copyWith({
    int? currentNavIndex,
    String? pickupQuery,
    String? destinationQuery,
    String? selectedQuickChip,
    UpcomingRideInfo? upcomingRide,
    List<PreviousRideInfo>? previousRides,
    List<RideModel>? activeNearbyRides,
    bool? isLoading,
    String? errorMessage,
  }) {
    return PassengerHomeState(
      currentNavIndex: currentNavIndex ?? this.currentNavIndex,
      pickupQuery: pickupQuery ?? this.pickupQuery,
      destinationQuery: destinationQuery ?? this.destinationQuery,
      selectedQuickChip: selectedQuickChip ?? this.selectedQuickChip,
      upcomingRide: upcomingRide ?? this.upcomingRide,
      previousRides: previousRides ?? this.previousRides,
      activeNearbyRides: activeNearbyRides ?? this.activeNearbyRides,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        currentNavIndex,
        pickupQuery,
        destinationQuery,
        selectedQuickChip,
        upcomingRide,
        previousRides,
        activeNearbyRides,
        isLoading,
        errorMessage,
      ];
}
