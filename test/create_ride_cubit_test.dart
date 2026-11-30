import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sikka/features/rides/logic/create_ride_cubit.dart';

void main() {
  group('CreateRideCubit Tests', () {
    late CreateRideCubit cubit;

    setUp(() {
      cubit = CreateRideCubit();
    });

    tearDown(() {
      cubit.close();
    });

    test('initial state has 3 seats, scheduled mode, cash and wallet enabled', () {
      expect(cubit.state.isScheduled, true);
      expect(cubit.state.availableSeats, 3);
      expect(cubit.state.seatFare, 50);
      expect(cubit.state.acceptCash, true);
      expect(cubit.state.acceptWallet, true);
      expect(cubit.state.isRidePublished, false);
      expect(cubit.state.totalExpectedFare, 150);
      expect(cubit.state.platformFee, 15);
      expect(cubit.state.netEarnings, 135);
    });

    test('setScheduled toggles timing mode', () {
      cubit.setScheduled(false);
      expect(cubit.state.isScheduled, false);

      cubit.setScheduled(true);
      expect(cubit.state.isScheduled, true);
    });

    test('setTime and setDate update departure schedule', () {
      const newTime = TimeOfDay(hour: 9, minute: 15);
      cubit.setTime(newTime);
      expect(cubit.state.selectedTime, newTime);

      final newDate = DateTime(2026, 6, 1);
      cubit.setDate(newDate);
      expect(cubit.state.selectedDate, newDate);
    });

    test('incrementSeats increases availableSeats up to max 4', () {
      expect(cubit.state.availableSeats, 3);

      cubit.incrementSeats();
      expect(cubit.state.availableSeats, 4);
      expect(cubit.state.totalExpectedFare, 200);

      // Should not exceed 4
      cubit.incrementSeats();
      expect(cubit.state.availableSeats, 4);
    });

    test('decrementSeats decreases availableSeats down to min 1', () {
      cubit.decrementSeats();
      expect(cubit.state.availableSeats, 2);

      cubit.decrementSeats();
      expect(cubit.state.availableSeats, 1);

      // Should not go below 1
      cubit.decrementSeats();
      expect(cubit.state.availableSeats, 1);
    });

    test('toggle payment methods switches cash and wallet acceptance', () {
      cubit.toggleAcceptCash();
      expect(cubit.state.acceptCash, false);

      cubit.toggleAcceptWallet();
      expect(cubit.state.acceptWallet, false);
    });

    test('publishRide and resetPublishStatus update publication state', () async {
      await cubit.publishRide();
      expect(cubit.state.isRidePublished, true);

      cubit.resetPublishStatus();
      expect(cubit.state.isRidePublished, false);
    });
  });
}
