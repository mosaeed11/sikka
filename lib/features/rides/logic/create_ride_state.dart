import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

/// State for Screen 06: Create Ride (اعمل رحلة)
class CreateRideState extends Equatable {
  final bool isScheduled; // true: لاحقًا (مجدول), false: دلوقتي (فوري)
  final TimeOfDay selectedTime;
  final DateTime selectedDate;
  final String pickupTitle;
  final double pickupLat;
  final double pickupLng;
  final String dropoffTitle;
  final double dropoffLat;
  final double dropoffLng;
  final int availableSeats; // 1 to 4
  final int seatFare; // EGP
  final bool acceptCash;
  final bool acceptWallet;
  final bool isRidePublished;
  final bool isLoading;
  final List<LatLng> routePoints;
  final String vehicleModel;
  final String vehicleColor;
  final String vehiclePlate;

  CreateRideState({
    this.isScheduled = true,
    this.selectedTime = const TimeOfDay(hour: 8, minute: 30),
    DateTime? selectedDate,
    this.pickupTitle = 'المعادي — محطة مترو المعادي',
    this.pickupLat = 29.9602,
    this.pickupLng = 31.2569,
    this.dropoffTitle = 'التجمع الخامس — كونكورد بلازا',
    this.dropoffLat = 30.0240,
    this.dropoffLng = 31.4720,
    this.availableSeats = 3,
    this.seatFare = 50,
    this.acceptCash = true,
    this.acceptWallet = true,
    this.isRidePublished = false,
    this.isLoading = false,
    this.routePoints = const [],
    this.vehicleModel = '',
    this.vehicleColor = '',
    this.vehiclePlate = '',
  }) : selectedDate = selectedDate ?? DateTime.now().add(const Duration(days: 1));

  String get vehicleSummary {
    if (vehicleModel.isEmpty) return 'المركبة المسجلة';
    return vehicleColor.isNotEmpty ? '$vehicleModel • $vehicleColor' : vehicleModel;
  }

  LatLng get pickupPoint => LatLng(pickupLat, pickupLng);
  LatLng get dropoffPoint => LatLng(dropoffLat, dropoffLng);
  LatLng get midPoint => LatLng(
        (pickupLat + dropoffLat) / 2,
        (pickupLng + dropoffLng) / 2,
      );

  List<LatLng> get effectiveRoutePoints =>
      routePoints.isNotEmpty ? routePoints : [pickupPoint, midPoint, dropoffPoint];

  int get totalExpectedFare => availableSeats * seatFare;
  int get platformFee => (totalExpectedFare * 0.10).round();
  int get netEarnings => totalExpectedFare - platformFee;

  CreateRideState copyWith({
    bool? isScheduled,
    TimeOfDay? selectedTime,
    DateTime? selectedDate,
    String? pickupTitle,
    double? pickupLat,
    double? pickupLng,
    String? dropoffTitle,
    double? dropoffLat,
    double? dropoffLng,
    int? availableSeats,
    int? seatFare,
    bool? acceptCash,
    bool? acceptWallet,
    bool? isRidePublished,
    bool? isLoading,
    List<LatLng>? routePoints,
    String? vehicleModel,
    String? vehicleColor,
    String? vehiclePlate,
  }) {
    return CreateRideState(
      isScheduled: isScheduled ?? this.isScheduled,
      selectedTime: selectedTime ?? this.selectedTime,
      selectedDate: selectedDate ?? this.selectedDate,
      pickupTitle: pickupTitle ?? this.pickupTitle,
      pickupLat: pickupLat ?? this.pickupLat,
      pickupLng: pickupLng ?? this.pickupLng,
      dropoffTitle: dropoffTitle ?? this.dropoffTitle,
      dropoffLat: dropoffLat ?? this.dropoffLat,
      dropoffLng: dropoffLng ?? this.dropoffLng,
      availableSeats: availableSeats ?? this.availableSeats,
      seatFare: seatFare ?? this.seatFare,
      acceptCash: acceptCash ?? this.acceptCash,
      acceptWallet: acceptWallet ?? this.acceptWallet,
      isRidePublished: isRidePublished ?? this.isRidePublished,
      isLoading: isLoading ?? this.isLoading,
      routePoints: routePoints ?? this.routePoints,
      vehicleModel: vehicleModel ?? this.vehicleModel,
      vehicleColor: vehicleColor ?? this.vehicleColor,
      vehiclePlate: vehiclePlate ?? this.vehiclePlate,
    );
  }

  @override
  List<Object?> get props => [
        isScheduled,
        selectedTime,
        selectedDate,
        pickupTitle,
        pickupLat,
        pickupLng,
        dropoffTitle,
        dropoffLat,
        dropoffLng,
        availableSeats,
        seatFare,
        acceptCash,
        acceptWallet,
        isRidePublished,
        isLoading,
        routePoints,
        vehicleModel,
        vehicleColor,
        vehiclePlate,
      ];
}
