import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sikka/core/storage/app_preferences.dart';
import 'package:sikka/core/utils/corridor_matcher.dart';
import 'package:sikka/core/utils/sikka_pricing_calculator.dart';
import 'package:sikka/features/auth/data/user_model.dart';
import 'package:sikka/features/auth/logic/auth_cubit.dart';
import 'package:sikka/features/profile/logic/profile_cubit.dart';
import 'package:sikka/features/rides/logic/passenger_home_cubit.dart';
import 'package:sikka/features/rides/logic/request_ride_cubit.dart';
import 'package:sikka/features/rides/logic/request_ride_state.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppPreferences.init();
    AuthCubit.resetSession();
  });

  tearDown(() {
    AuthCubit.resetSession();
  });

  group('1. Sikka Economic Pricing Formula Verification', () {
    test('100 km Winter with 3 passengers matches user exact expectation (≈ 112 EGP)', () {
      final breakdown = SikkaPricingCalculator.calculateBreakdown(
        distanceKm: 100.0,
        season: SikkaSeason.winter,
        passengerCount: 3,
      );

      // 1. Fuel cost per km: 22.25 / 12 = 1.854
      expect(breakdown.fuelCostPerKm, closeTo(1.854, 0.005));

      // 2. Total car cost per km: 1.854 + 0.70 = 2.554
      expect(breakdown.totalCarCostPerKm, closeTo(2.554, 0.005));

      // 3. Trip car cost: 100 * 2.554 = 255.4
      expect(breakdown.carCostTrip, closeTo(255.4, 0.5));

      // 4. Trip cost with 20% driver incentive: 255.4 * 1.20 = 306.5
      expect(breakdown.tripCostWithIncentive, closeTo(306.5, 0.5));

      // 5. Cost per passenger before commission: 306.5 / 3 = 102.2
      expect(breakdown.costPerPassengerBeforeCommission, closeTo(102.2, 0.5));

      // 6. With 10% platform commission: 102.2 * 1.10 = 112.4 ≈ 112 EGP
      expect(breakdown.finalPassengerFare, equals(112.0));
      expect(SikkaPricingCalculator.calculateFare(distanceKm: 100.0, season: SikkaSeason.winter, passengerCount: 3), equals(112.0));
    });

    test('100 km Summer (10% AC fuel surcharge) with 3 passengers matches user exact expectation (≈ 121 EGP)', () {
      final breakdown = SikkaPricingCalculator.calculateBreakdown(
        distanceKm: 100.0,
        season: SikkaSeason.summer,
        passengerCount: 3,
      );

      // 1. Summer fuel cost per km (+10%): 1.854 * 1.10 = 2.0395 ≈ 2.040
      expect(breakdown.fuelCostPerKm, closeTo(2.040, 0.005));

      // 2. Total car cost per km: 2.040 + 0.70 = 2.740
      expect(breakdown.totalCarCostPerKm, closeTo(2.740, 0.005));

      // 3. Trip car cost: 100 * 2.7395 = 273.9
      expect(breakdown.carCostTrip, closeTo(273.9, 0.5));

      // 4. Trip cost with 20% driver incentive: 273.9 * 1.20 = 328.7
      expect(breakdown.tripCostWithIncentive, closeTo(328.7, 0.5));

      // 5. Cost per passenger before commission: 328.7 / 3 = 109.6
      expect(breakdown.costPerPassengerBeforeCommission, closeTo(109.6, 0.5));

      // 6. With 10% platform commission: 109.6 * 1.10 = 120.6 ≈ 121 EGP
      expect(breakdown.finalPassengerFare, equals(121.0));
      expect(SikkaPricingCalculator.calculateFare(distanceKm: 100.0, season: SikkaSeason.summer, passengerCount: 3), equals(121.0));
    });

    test('Short corridor trips respect minimum fare threshold', () {
      final fare = SikkaPricingCalculator.calculateFare(distanceKm: 2.0, passengerCount: 3);
      expect(fare, equals(15.0));
    });
  });

  group('2. AppPreferences & User Session Persistence', () {
    test('Onboarding status persists across app restarts', () async {
      expect(AppPreferences.isOnboardingCompleted, isFalse);
      await AppPreferences.setOnboardingCompleted(true);
      expect(AppPreferences.isOnboardingCompleted, isTrue);
    });

    test('User session and updated profile persist into local storage', () async {
      await AppPreferences.setOnboardingCompleted(true);
      expect(AppPreferences.isLoggedIn, isFalse);
      expect(AppPreferences.savedUser, isNull);

      const user = UserModel(
        id: 'usr_test_99',
        fullName: 'أحمد إبراهيم الشناوي',
        phone: '01012345678',
        role: 'passenger',
      );

      await AppPreferences.saveUser(user);
      expect(AppPreferences.isLoggedIn, isTrue);
      expect(AppPreferences.savedUser?.fullName, equals('أحمد إبراهيم الشناوي'));
      expect(AppPreferences.savedUser?.phone, equals('01012345678'));

      // Update phone and name
      final updatedUser = user.copyWith(
        fullName: 'أحمد الشناوي المعدل',
        phone: '01198765432',
      );
      await AppPreferences.saveUser(updatedUser);
      expect(AppPreferences.savedUser?.fullName, equals('أحمد الشناوي المعدل'));
      expect(AppPreferences.savedUser?.phone, equals('01198765432'));

      // Logout clears session but keeps onboarding true
      await AppPreferences.clearUser();
      expect(AppPreferences.isLoggedIn, isFalse);
      expect(AppPreferences.savedUser, isNull);
      expect(AppPreferences.isOnboardingCompleted, isTrue);
    });

    test('ProfileCubit saves updated name and Egyptian phone into persistent storage', () async {
      const initial = UserModel(
        id: 'user_persist_1',
        fullName: 'طارق حسني',
        phone: '01211112222',
        role: 'passenger',
      );

      final cubit = ProfileCubit(initialUser: initial);
      expect(cubit.state.user.fullName, equals('طارق حسني'));

      await cubit.updateProfile(fullName: 'طارق حسني رضوان', phone: '01533334444');
      expect(cubit.state.user.fullName, equals('طارق حسني رضوان'));
      expect(cubit.state.user.phone, equals('01533334444'));

      // Verify persistent storage was updated
      expect(AppPreferences.savedUser?.fullName, equals('طارق حسني رضوان'));
      expect(AppPreferences.savedUser?.phone, equals('01533334444'));
      expect(AuthCubit.currentUserSession?.fullName, equals('طارق حسني رضوان'));
    });
  });

  group('3. Egyptian Corridor Matcher & Smart Meeting Point', () {
    test('Arbitrary point in Maadi snaps to Saqr Qoraish on Autostrad corridor', () {
      // Coordinate near Maadi Degla
      const userPin = LatLng(29.9650, 29.9650 != 0 ? 31.2750 : 31.2750);
      final result = CorridorMatcher.snapToNearestCorridor(userPin);

      expect(result.station.corridorName, contains('الأوتوستراد'));
      expect(result.walkingDistanceMeters, greaterThan(0));
      expect(result.walkingMinutes, greaterThan(0));
      expect(result.note, contains('المحور الرئيسي'));
    });

    test('Arbitrary point in Zayed snaps to Mehwar 26 July corridor', () {
      // Coordinate in Sheikh Zayed near Hyper One
      const userPin = LatLng(30.0490, 30.9870);
      final result = CorridorMatcher.snapToNearestCorridor(userPin);

      expect(result.station.corridorName, contains('محور 26 يوليو'));
      expect(result.station.name, contains('هايبر وان'));
    });
  });

  group('4. Interactive Map Pin & RequestRideCubit Integration', () {
    test('Placing pin freely on map updates pickup, snaps to corridor, and computes Sikka fare', () {
      final cubit = RequestRideCubit();

      cubit.setPinTarget(PinTarget.pickup);
      expect(cubit.state.activePinTarget, equals(PinTarget.pickup));

      // Tap on map in Maadi
      cubit.updatePinLocation(const LatLng(29.9650, 31.2750));

      expect(cubit.state.pickupLat, equals(29.9650));
      expect(cubit.state.pickupLng, equals(31.2750));
      expect(cubit.state.meetingPointAddress, contains('الأوتوستراد'));
      expect(cubit.state.walkingAdvice, contains('المحور الرئيسي'));
      expect(cubit.state.farePerSeat, greaterThan(0));
    });

    test('Season toggle updates fare calculation between winter and summer', () {
      final cubit = RequestRideCubit();
      cubit.updatePickupAddress('المعادي — ميدان الحرية');
      final winterFare = cubit.state.farePerSeat;

      cubit.toggleSeason();
      expect(cubit.state.isSummerSeason, isTrue);
      final summerFare = cubit.state.farePerSeat;

      // Summer with AC consumes +10% fuel, so fare per seat is higher or equal
      expect(summerFare, greaterThanOrEqualTo(winterFare));
    });
  });

  group('5. PassengerHomeCubit Pickup Selection & Swapping', () {
    test('User can change pickup location and swap with destination', () {
      final cubit = PassengerHomeCubit();
      expect(cubit.state.pickupQuery, equals('المعادي — محطة المترو'));

      cubit.updatePickupQuery('الشيخ زايد — هايبر وان');
      expect(cubit.state.pickupQuery, equals('الشيخ زايد — هايبر وان'));

      cubit.updateDestinationQuery('التجمع الخامس — كونكورد بلازا');
      cubit.swapQueries();

      expect(cubit.state.pickupQuery, equals('التجمع الخامس — كونكورد بلازا'));
      expect(cubit.state.destinationQuery, equals('الشيخ زايد — هايبر وان'));
    });
  });
}
