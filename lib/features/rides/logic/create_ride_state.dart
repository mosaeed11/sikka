import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// State for Screen 06: Create Ride (اعمل رحلة)
class CreateRideState extends Equatable {
  final bool isScheduled; // true: لاحقًا (مجدول), false: دلوقتي (فوري)
  final TimeOfDay selectedTime;
  final DateTime selectedDate;
  final int availableSeats; // 1 to 4
  final int seatFare; // 50 EGP
  final bool acceptCash;
  final bool acceptWallet;
  final bool isRidePublished;
  final bool isLoading;

  CreateRideState({
    this.isScheduled = true,
    this.selectedTime = const TimeOfDay(hour: 8, minute: 30),
    DateTime? selectedDate,
    this.availableSeats = 3,
    this.seatFare = 50,
    this.acceptCash = true,
    this.acceptWallet = true,
    this.isRidePublished = false,
    this.isLoading = false,
  }) : selectedDate = selectedDate ?? DateTime(2026, 5, 12);

  int get totalExpectedFare => availableSeats * seatFare;
  int get platformFee => (totalExpectedFare * 0.10).round();
  int get netEarnings => totalExpectedFare - platformFee;

  CreateRideState copyWith({
    bool? isScheduled,
    TimeOfDay? selectedTime,
    DateTime? selectedDate,
    int? availableSeats,
    int? seatFare,
    bool? acceptCash,
    bool? acceptWallet,
    bool? isRidePublished,
    bool? isLoading,
  }) {
    return CreateRideState(
      isScheduled: isScheduled ?? this.isScheduled,
      selectedTime: selectedTime ?? this.selectedTime,
      selectedDate: selectedDate ?? this.selectedDate,
      availableSeats: availableSeats ?? this.availableSeats,
      seatFare: seatFare ?? this.seatFare,
      acceptCash: acceptCash ?? this.acceptCash,
      acceptWallet: acceptWallet ?? this.acceptWallet,
      isRidePublished: isRidePublished ?? this.isRidePublished,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [
        isScheduled,
        selectedTime,
        selectedDate,
        availableSeats,
        seatFare,
        acceptCash,
        acceptWallet,
        isRidePublished,
        isLoading,
      ];
}
