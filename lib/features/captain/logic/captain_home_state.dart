import 'package:equatable/equatable.dart';

/// Representation of an active scheduled trip for the Captain
class CaptainUpcomingRide extends Equatable {
  final String time;
  final int expectedEarnings;
  final String pickupPoint;
  final String dropoffPoint;
  final int totalSeats;
  final int bookedSeats;
  final List<String> confirmedPassengers;

  const CaptainUpcomingRide({
    this.time = '٠٨:٣٠ ص',
    this.expectedEarnings = 160,
    this.pickupPoint = 'المعادي (شارع ٩)',
    this.dropoffPoint = 'التجمع الخامس (شارع التسعين الجنوبي)',
    this.totalSeats = 4,
    this.bookedSeats = 3,
    this.confirmedPassengers = const ['كريم م.', 'سلمى ع.', 'محمد ت.'],
  });

  @override
  List<Object?> get props => [
        time,
        expectedEarnings,
        pickupPoint,
        dropoffPoint,
        totalSeats,
        bookedSeats,
        confirmedPassengers,
      ];
}

/// Representation of a live incoming ride request requiring urgent review
class CaptainPendingRequest extends Equatable {
  final String passengerName;
  final String route;
  final String rating;
  final int secondsRemaining;

  const CaptainPendingRequest({
    this.passengerName = 'عمر خالد',
    this.route = 'محطة المترو ← التجمع',
    this.rating = '4.8',
    this.secondsRemaining = 10,
  });

  @override
  List<Object?> get props => [
        passengerName,
        route,
        rating,
        secondsRemaining,
      ];
}

/// Representation of Captain's weekly financial summary metrics
class CaptainFinancialSummary extends Equatable {
  final int weeklyRevenue;
  final int commissionAmount;
  final int netEarnings;
  final int gasGoal;
  final double gasGoalProgress;
  final int weeklyGrowthPercentage;

  const CaptainFinancialSummary({
    this.weeklyRevenue = 850,
    this.commissionAmount = 85,
    this.netEarnings = 765,
    this.gasGoal = 1000,
    this.gasGoalProgress = 0.76,
    this.weeklyGrowthPercentage = 18,
  });

  @override
  List<Object?> get props => [
        weeklyRevenue,
        commissionAmount,
        netEarnings,
        gasGoal,
        gasGoalProgress,
        weeklyGrowthPercentage,
      ];
}

/// State for Screen 05: Captain Home (أهلاً بيك يا كابتن)
class CaptainHomeState extends Equatable {
  final String captainName;
  final bool isOnline;
  final int selectedNavIndex;
  final CaptainPendingRequest? pendingRequest;
  final CaptainUpcomingRide? upcomingRide;
  final CaptainFinancialSummary financialSummary;
  final bool isLoading;

  const CaptainHomeState({
    this.captainName = 'أحمد',
    this.isOnline = true,
    this.selectedNavIndex = 0,
    this.pendingRequest = const CaptainPendingRequest(),
    this.upcomingRide = const CaptainUpcomingRide(),
    this.financialSummary = const CaptainFinancialSummary(),
    this.isLoading = false,
  });

  CaptainHomeState copyWith({
    String? captainName,
    bool? isOnline,
    int? selectedNavIndex,
    CaptainPendingRequest? Function()? pendingRequest,
    CaptainUpcomingRide? Function()? upcomingRide,
    CaptainFinancialSummary? financialSummary,
    bool? isLoading,
  }) {
    return CaptainHomeState(
      captainName: captainName ?? this.captainName,
      isOnline: isOnline ?? this.isOnline,
      selectedNavIndex: selectedNavIndex ?? this.selectedNavIndex,
      pendingRequest: pendingRequest != null ? pendingRequest() : this.pendingRequest,
      upcomingRide: upcomingRide != null ? upcomingRide() : this.upcomingRide,
      financialSummary: financialSummary ?? this.financialSummary,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [
        captainName,
        isOnline,
        selectedNavIndex,
        pendingRequest,
        upcomingRide,
        financialSummary,
        isLoading,
      ];
}
