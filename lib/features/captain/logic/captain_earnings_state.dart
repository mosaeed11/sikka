import 'package:equatable/equatable.dart';
import '../../wallet/data/payment_model.dart';

enum EarningsPeriod {
  thisWeek,
  currentMonth,
  totalRides,
}

/// State for Captain Earnings & Wallet (إيراداتي ومحفظتي)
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
  final List<PaymentModel> recentTransactions;

  const CaptainEarningsState({
    this.selectedPeriodIndex = 0,
    this.isSettled = false,
    this.outstandingDue = 0,
    this.netEarnings = '٠',
    this.grossRevenue = '٠',
    this.platformFee = '٠',
    this.averagePerRide = '٠',
    this.completedRidesCount = 0,
    this.creditLimit = 500,
    this.settlementDay = 'الخميس',
    this.recentTransactions = const [],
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
    List<PaymentModel>? recentTransactions,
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
      recentTransactions: recentTransactions ?? this.recentTransactions,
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
        recentTransactions,
      ];
}
