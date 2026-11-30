import 'package:equatable/equatable.dart';

enum MatchingFilter {
  bestMatch, // الأقرب / الأفضل
  cheapest,  // الأوفر
  fastest,   // الأسرع
  topRated,  // الأعلى تقييماً
}

class MatchedRideItem extends Equatable {
  final String id;
  final String captainName;
  final String rating;
  final String tripsCount;
  final String carModel;
  final String carPlate;
  final int fare;
  final String fareSubtitle;
  final String departureTime;
  final String pickupLocation;
  final String etaText;
  final int remainingSeats;
  final String remainingSeatsText;
  final String badgeText;
  final String savingsBadgeText;
  final String actionText;
  final bool isFeatured;

  const MatchedRideItem({
    required this.id,
    required this.captainName,
    required this.rating,
    required this.tripsCount,
    required this.carModel,
    required this.carPlate,
    required this.fare,
    required this.fareSubtitle,
    required this.departureTime,
    required this.pickupLocation,
    required this.etaText,
    required this.remainingSeats,
    required this.remainingSeatsText,
    required this.badgeText,
    required this.savingsBadgeText,
    required this.actionText,
    this.isFeatured = false,
  });

  @override
  List<Object?> get props => [
        id,
        captainName,
        rating,
        tripsCount,
        carModel,
        carPlate,
        fare,
        fareSubtitle,
        departureTime,
        pickupLocation,
        etaText,
        remainingSeats,
        remainingSeatsText,
        badgeText,
        savingsBadgeText,
        actionText,
        isFeatured,
      ];
}

class MatchingResultsState extends Equatable {
  final MatchingFilter currentFilter;
  final List<MatchedRideItem> rides;
  final String? selectedRideId;
  final bool isLoading;
  final String? errorMessage;

  const MatchingResultsState({
    this.currentFilter = MatchingFilter.bestMatch,
    this.rides = const [],
    this.selectedRideId,
    this.isLoading = false,
    this.errorMessage,
  });

  MatchingResultsState copyWith({
    MatchingFilter? currentFilter,
    List<MatchedRideItem>? rides,
    String? selectedRideId,
    bool? isLoading,
    String? errorMessage,
  }) {
    return MatchingResultsState(
      currentFilter: currentFilter ?? this.currentFilter,
      rides: rides ?? this.rides,
      selectedRideId: selectedRideId ?? this.selectedRideId,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        currentFilter,
        rides,
        selectedRideId,
        isLoading,
        errorMessage,
      ];
}
