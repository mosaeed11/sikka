import 'package:equatable/equatable.dart';

enum SikkaSeason {
  winter,
  summer;

  bool get isSummer => this == SikkaSeason.summer;
  bool get isWinter => this == SikkaSeason.winter;

  String get labelArabic => this == SikkaSeason.summer ? 'صيف (مع تكييف ☀️)' : 'شتاء (بدون تكييف ❄️)';
}

/// Detailed pricing breakdown based on Sikka economic carpooling model
class SikkaFareBreakdown extends Equatable {
  final double distanceKm;
  final SikkaSeason season;
  final int passengerCount;
  final double fuelCostPerKm;
  final double maintenanceCostPerKm;
  final double totalCarCostPerKm;
  final double carCostTrip;
  final double driverIncentiveTrip;
  final double tripCostWithIncentive;
  final double costPerPassengerBeforeCommission;
  final double platformCommission;
  final double finalPassengerFare;
  final double captainShare;

  const SikkaFareBreakdown({
    required this.distanceKm,
    required this.season,
    required this.passengerCount,
    required this.fuelCostPerKm,
    required this.maintenanceCostPerKm,
    required this.totalCarCostPerKm,
    required this.carCostTrip,
    required this.driverIncentiveTrip,
    required this.tripCostWithIncentive,
    required this.costPerPassengerBeforeCommission,
    required this.platformCommission,
    required this.finalPassengerFare,
    required this.captainShare,
  });

  @override
  List<Object?> get props => [
        distanceKm,
        season,
        passengerCount,
        fuelCostPerKm,
        totalCarCostPerKm,
        finalPassengerFare,
      ];
}

/// Dynamic Sikka Pricing Calculator
/// Implements the official Sikka Carpooling Formula:
/// - 92 Octane Fuel: 22.25 EGP / L
/// - Vehicle consumption: 12 km / L (1.854 EGP/km in Winter, +10% AC = 2.039 EGP/km in Summer)
/// - Maintenance + Depreciation: 0.70 EGP / km
/// - Total Car Cost: Winter = 2.554 EGP/km, Summer = 2.739 EGP/km
/// - Driver incentive: +20% on car cost (Winter = 3.065 EGP/km, Summer = 3.2875 EGP/km)
/// - Divided by passengers (Default 3 passengers)
/// - Platform commission: +10%
/// Example 100 km / 3 passengers:
/// - Winter: ≈ 112 EGP / passenger
/// - Summer: ≈ 121 EGP / passenger
class SikkaPricingCalculator {
  // Sikka Constants
  static const double fuelPricePerLiter = 22.25;
  static const double vehicleKmPerLiter = 12.0;
  static const double maintenancePerKm = 0.70;
  static const double summerAcFuelIncrease = 0.10; // +10% in summer
  static const double driverIncentiveRatio = 0.20; // +20% incentive
  static const double platformCommissionRatio = 0.10; // 10% platform share
  static const int defaultPassengerCount = 3;
  static const double minimumFare = 15.0; // Floor price for very short corridor trips

  /// Calculate passenger fare directly for a given distance
  static double calculateFare({
    required double distanceKm,
    SikkaSeason season = SikkaSeason.winter,
    int passengerCount = defaultPassengerCount,
  }) {
    if (distanceKm <= 0) return 0.0;
    final breakdown = calculateBreakdown(
      distanceKm: distanceKm,
      season: season,
      passengerCount: passengerCount,
    );
    return breakdown.finalPassengerFare;
  }

  /// Compute the complete detailed economic breakdown
  static SikkaFareBreakdown calculateBreakdown({
    required double distanceKm,
    SikkaSeason season = SikkaSeason.winter,
    int passengerCount = defaultPassengerCount,
  }) {
    final effectivePassengers = passengerCount > 0 ? passengerCount : defaultPassengerCount;

    // 1. Fuel cost per km
    final baseFuelCostPerKm = fuelPricePerLiter / vehicleKmPerLiter; // 1.854166...
    final fuelCostPerKm = season.isSummer
        ? baseFuelCostPerKm * (1.0 + summerAcFuelIncrease) // 2.039583...
        : baseFuelCostPerKm;

    // 2. Total vehicle operational cost per km
    final totalCarCostPerKm = fuelCostPerKm + maintenancePerKm; // Winter: 2.554..., Summer: 2.739...

    // 3. Trip total car cost for the full distance
    final carCostTrip = totalCarCostPerKm * distanceKm;

    // 4. Driver incentive (+20% of car cost)
    final driverIncentiveTrip = carCostTrip * driverIncentiveRatio;
    final tripCostWithIncentive = carCostTrip + driverIncentiveTrip; // carCostTrip * 1.20

    // 5. Divide across passenger pool (3 passengers)
    final costPerPassengerBeforeCommission = tripCostWithIncentive / effectivePassengers;

    // 6. Platform commission (+10%)
    final commissionAmount = costPerPassengerBeforeCommission * platformCommissionRatio;
    final rawPassengerFare = costPerPassengerBeforeCommission + commissionAmount;

    // Apply minimum fare threshold & round to nearest integer for clean Egyptian cash/wallet handling
    final finalFareRounded = rawPassengerFare < minimumFare
        ? minimumFare
        : rawPassengerFare.roundToDouble();

    // Captain receives remaining share (90% of passenger fare)
    final captainShare = finalFareRounded * (1.0 - platformCommissionRatio);

    return SikkaFareBreakdown(
      distanceKm: distanceKm,
      season: season,
      passengerCount: effectivePassengers,
      fuelCostPerKm: double.parse(fuelCostPerKm.toStringAsFixed(3)),
      maintenanceCostPerKm: maintenancePerKm,
      totalCarCostPerKm: double.parse(totalCarCostPerKm.toStringAsFixed(3)),
      carCostTrip: double.parse(carCostTrip.toStringAsFixed(2)),
      driverIncentiveTrip: double.parse(driverIncentiveTrip.toStringAsFixed(2)),
      tripCostWithIncentive: double.parse(tripCostWithIncentive.toStringAsFixed(2)),
      costPerPassengerBeforeCommission: double.parse(costPerPassengerBeforeCommission.toStringAsFixed(2)),
      platformCommission: double.parse(commissionAmount.toStringAsFixed(2)),
      finalPassengerFare: finalFareRounded,
      captainShare: double.parse(captainShare.toStringAsFixed(2)),
    );
  }
}
