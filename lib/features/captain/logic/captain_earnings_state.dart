import 'package:equatable/equatable.dart';

enum EarningsPeriod {
  thisWeek,
  currentMonth,
  totalRides,
}

/// State for Screen 8: Captain Earnings & Wallet (إيراداتي ومحفظتي)
class CaptainEarningsState extends Equatable {
  final int selectedPeriodIndex;
  final bool isSettled;
  final int outstandingDue;
  final String netEarnings;
  final String grossRevenue;
  final String platformFee;
  final String averagePerRide;
  final int completedRidesCount;
  final int creditLimit;
  final String settlementDay;

  const CaptainEarningsState({
    this.selectedPeriodIndex = 0,
    this.isSettled = false,
    this.outstandingDue = 85,
    this.netEarnings = '٢,٢٠٥',
    this.grossRevenue = '٢,٤٥٠',
    this.platformFee = '-٢٤٥',
    this.averagePerRide = '١٢٢٫٥',
    this.completedRidesCount = 18,
    this.creditLimit = 500,
    this.settlementDay = 'الخميس',
  });

  CaptainEarningsState copyWith({
    int? selectedPeriodIndex,
    bool? isSettled,
    int? outstandingDue,
    String? netEarnings,
    String? grossRevenue,
    String? platformFee,
    String? averagePerRide,
    int? completedRidesCount,
    int? creditLimit,
    String? settlementDay,
  }) {
    return CaptainEarningsState(
      selectedPeriodIndex: selectedPeriodIndex ?? this.selectedPeriodIndex,
      isSettled: isSettled ?? this.isSettled,
      outstandingDue: outstandingDue ?? this.outstandingDue,
      netEarnings: netEarnings ?? this.netEarnings,
      grossRevenue: grossRevenue ?? this.grossRevenue,
      platformFee: platformFee ?? this.platformFee,
      averagePerRide: averagePerRide ?? this.averagePerRide,
      completedRidesCount: completedRidesCount ?? this.completedRidesCount,
      creditLimit: creditLimit ?? this.creditLimit,
      settlementDay: settlementDay ?? this.settlementDay,
    );
  }

  @override
  List<Object?> get props => [
        selectedPeriodIndex,
        isSettled,
        outstandingDue,
        netEarnings,
        grossRevenue,
        platformFee,
        averagePerRide,
        completedRidesCount,
        creditLimit,
        settlementDay,
      ];
}
