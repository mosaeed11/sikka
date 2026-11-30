import 'package:equatable/equatable.dart';

enum FinanceTimeFilter {
  today,
  thisWeek,
  thisMonth,
}

class FinanceTripLedgerItem extends Equatable {
  final String id;
  final String routeTitle;
  final String dateText;
  final double grossFare;
  final double commissionDeducted;
  final bool isSettled;

  const FinanceTripLedgerItem({
    required this.id,
    required this.routeTitle,
    required this.dateText,
    required this.grossFare,
    required this.commissionDeducted,
    this.isSettled = false,
  });

  @override
  List<Object?> get props => [
        id,
        routeTitle,
        dateText,
        grossFare,
        commissionDeducted,
        isSettled,
      ];
}

class FinanceUiState extends Equatable {
  final FinanceTimeFilter timeFilter;
  final double netEarnings;
  final double grossEarnings;
  final double outstandingCommission;
  final double maxAllowedDebtThreshold;
  final int completedRides;
  final int sharedKm;
  final double commissionRate; // 10%
  final double captainRetentionRate; // 90%
  final List<FinanceTripLedgerItem> recentTrips;
  final bool isSettling;
  final bool isSettledSuccessfully;

  const FinanceUiState({
    this.timeFilter = FinanceTimeFilter.thisWeek,
    this.netEarnings = 0.0,
    this.grossEarnings = 0.0,
    this.outstandingCommission = 0.0,
    this.maxAllowedDebtThreshold = 250.0,
    this.completedRides = 0,
    this.sharedKm = 0,
    this.commissionRate = 0.10, // 10%
    this.captainRetentionRate = 0.90, // 90%
    this.recentTrips = const [],
    this.isSettling = false,
    this.isSettledSuccessfully = false,
  });

  bool get isSuspended => outstandingCommission > maxAllowedDebtThreshold;

  FinanceUiState copyWith({
    FinanceTimeFilter? timeFilter,
    double? netEarnings,
    double? grossEarnings,
    double? outstandingCommission,
    double? maxAllowedDebtThreshold,
    int? completedRides,
    int? sharedKm,
    double? commissionRate,
    double? captainRetentionRate,
    List<FinanceTripLedgerItem>? recentTrips,
    bool? isSettling,
    bool? isSettledSuccessfully,
  }) {
    return FinanceUiState(
      timeFilter: timeFilter ?? this.timeFilter,
      netEarnings: netEarnings ?? this.netEarnings,
      grossEarnings: grossEarnings ?? this.grossEarnings,
      outstandingCommission:
          outstandingCommission ?? this.outstandingCommission,
      maxAllowedDebtThreshold:
          maxAllowedDebtThreshold ?? this.maxAllowedDebtThreshold,
      completedRides: completedRides ?? this.completedRides,
      sharedKm: sharedKm ?? this.sharedKm,
      commissionRate: commissionRate ?? this.commissionRate,
      captainRetentionRate: captainRetentionRate ?? this.captainRetentionRate,
      recentTrips: recentTrips ?? this.recentTrips,
      isSettling: isSettling ?? this.isSettling,
      isSettledSuccessfully:
          isSettledSuccessfully ?? this.isSettledSuccessfully,
    );
  }

  @override
  List<Object?> get props => [
        timeFilter,
        netEarnings,
        grossEarnings,
        outstandingCommission,
        maxAllowedDebtThreshold,
        completedRides,
        sharedKm,
        commissionRate,
        captainRetentionRate,
        recentTrips,
        isSettling,
        isSettledSuccessfully,
      ];
}
