import 'package:flutter_test/flutter_test.dart';
import 'package:sikka/core/config/supabase_config.dart';
import 'package:sikka/features/auth/data/auth_repo.dart';
import 'package:sikka/features/auth/data/user_model.dart';
import 'package:sikka/features/bookings/data/request_model.dart';
import 'package:sikka/features/bookings/data/requests_repo.dart';
import 'package:sikka/features/captain/data/captain_repo.dart';
import 'package:sikka/features/captain/data/vehicle_model.dart';
import 'package:sikka/features/rides/data/ride_model.dart';
import 'package:sikka/features/rides/data/rides_repo.dart';
import 'package:sikka/features/wallet/data/payment_model.dart';
import 'package:sikka/features/wallet/data/wallet_repo.dart';

void main() {
  group('Supabase Configuration Tests', () {
    test('SupabaseConfig has correct project ID and URL', () {
      expect(SupabaseConfig.projectId, 'lnzmrhummzfehuijkbuw');
      expect(SupabaseConfig.url, 'https://lnzmrhummzfehuijkbuw.supabase.co');
      // anonKey comes from environment variable SUPABASE_ANON_KEY; may be empty in test/dev
      expect(SupabaseConfig.anonKey, isA<String>());
    });

    test('Throws StateError if client is accessed before initialization', () {
      if (!SupabaseConfig.isInitialized) {
        expect(() => SupabaseConfig.client, throwsA(isA<StateError>()));
      }
    });
  });

  group('Data Models Serialization Tests', () {
    test('UserModel fromMap and toMap work accurately', () {
      final user = UserModel(
        id: 'user_123',
        fullName: 'عمر خالد',
        phone: '01012345678',
        role: 'captain',
        rating: 4.85,
        totalRides: 34,
      );

      final map = user.toMap();
      expect(map['id'], 'user_123');
      expect(map['full_name'], 'عمر خالد');
      expect(map['role'], 'captain');
      expect(user.isCaptain, true);

      final parsed = UserModel.fromMap(map);
      expect(parsed.id, user.id);
      expect(parsed.fullName, user.fullName);
      expect(parsed.phone, user.phone);
      expect(parsed.role, user.role);
    });

    test('RideModel fromMap and toMap work accurately', () {
      final now = DateTime.now();
      final ride = RideModel(
        id: 'ride_123',
        captainId: 'capt_1',
        captainName: 'أحمد محمود',
        pickupTitle: 'المعادي',
        pickupLat: 29.96,
        pickupLng: 31.25,
        dropoffTitle: 'التجمع الخامس',
        dropoffLat: 30.01,
        dropoffLng: 31.42,
        departureTime: now,
        totalSeats: 3,
        availableSeats: 2,
        seatPrice: 45.0,
      );

      final map = ride.toMap();
      expect(map['pickup_title'], 'المعادي');
      expect(map['dropoff_title'], 'التجمع الخامس');
      expect(map['seat_price'], 45.0);
      expect(ride.isFull, false);

      final parsed = RideModel.fromMap({...map, 'id': 'ride_123'});
      expect(parsed.pickupTitle, ride.pickupTitle);
      expect(parsed.dropoffTitle, ride.dropoffTitle);
    });

    test('RequestModel fromMap and toMap work accurately', () {
      final req = RequestModel(
        id: 'req_123',
        rideId: 'ride_123',
        passengerId: 'p_1',
        passengerName: 'عمر خالد',
        seatsCount: 1,
        totalFare: 50.0,
        status: 'pending',
      );

      final map = req.toMap();
      expect(map['ride_id'], 'ride_123');
      expect(map['total_fare'], 50.0);
      expect(req.isPending, true);

      final parsed = RequestModel.fromMap({...map, 'id': 'req_123'});
      expect(parsed.id, req.id);
      expect(parsed.totalFare, req.totalFare);
    });

    test('VehicleModel fromMap and toMap work accurately', () {
      const vehicle = VehicleModel(
        id: 'v_123',
        captainId: 'c_1',
        vehicleModel: 'نيسان صني',
        licensePlate: 'أ ب ج ١٢٣',
        seatsCapacity: 4,
        hasAc: true,
      );

      final map = vehicle.toMap();
      expect(map['vehicle_model'], 'نيسان صني');
      expect(map['license_plate'], 'أ ب ج ١٢٣');

      final parsed = VehicleModel.fromMap({...map, 'id': 'v_123'});
      expect(parsed.vehicleModel, vehicle.vehicleModel);
      expect(parsed.hasAc, true);
    });

    test('PaymentModel fromMap and toMap work accurately', () {
      const payment = PaymentModel(
        id: 'pay_123',
        userId: 'u_1',
        amount: 150.0,
        platformFee: 15.0,
        netAmount: 135.0,
        type: 'ride_collection',
      );

      final map = payment.toMap();
      expect(map['amount'], 150.0);
      expect(map['platform_fee'], 15.0);
      expect(map['net_amount'], 135.0);

      final parsed = PaymentModel.fromMap({...map, 'id': 'pay_123'});
      expect(parsed.amount, payment.amount);
      expect(parsed.platformFee, payment.platformFee);
    });
  });

  group('Offline Repositories Graceful Handling Tests', () {
    test('AuthRepo works gracefully in offline/mock mode', () async {
      final repo = AuthRepo();
      final user = await repo.signUp(
        phone: '01011112222',
        password: 'password123',
        fullName: 'كريم أحمد',
      );
      expect(user.fullName, 'كريم أحمد');

      final signInUser = await repo.signIn(
        phone: '01011112222',
        password: 'password123',
      );
      expect(signInUser.phone, '01011112222');
    });

    test('RidesRepo works gracefully in offline mode', () async {
      final repo = RidesRepo();
      final ride = RideModel(
        id: 'test_offline_ride_1',
        captainId: 'c1',
        captainName: 'كابتن تجريبي',
        pickupTitle: 'المعادي',
        pickupLat: 29.96,
        pickupLng: 31.25,
        dropoffTitle: 'التجمع',
        dropoffLat: 30.02,
        dropoffLng: 31.47,
        departureTime: DateTime.now().add(const Duration(hours: 2)),
        seatPrice: 45.0,
      );
      await repo.createRide(ride);
      final results = await repo.searchRides();
      expect(results, isNotEmpty);
      expect(results.first.seatPrice, greaterThan(0));
    });

    test('RequestsRepo works gracefully in offline mode', () async {
      final repo = RequestsRepo();
      final req = await repo.sendRequest(
        rideId: 'ride_1',
        passengerId: 'pass_1',
        seatsCount: 1,
        totalFare: 50.0,
      );
      expect(req.status, 'pending');

      final responded = await repo.respondToRequest(
        requestId: req.id,
        accept: true,
      );
      expect(responded.status, 'accepted');
    });

    test('CaptainRepo & WalletRepo work gracefully in offline mode', () async {
      final captainRepo = CaptainRepo();
      final emptyV = await captainRepo.getMyVehicle('capt_unregistered');
      expect(emptyV, isNull);

      final submitted = await captainRepo.submitApplication(
        const VehicleModel(
          id: 'v_capt_1',
          captainId: 'capt_1',
          vehicleModel: 'تويوتا كورولا',
          vehicleColor: 'فضي',
          licensePlate: 'س ك ة ١٢٣',
          hasAc: true,
        ),
      );
      expect(submitted.vehicleModel, 'تويوتا كورولا');
      final savedV = await captainRepo.getMyVehicle('capt_1');
      expect(savedV, isNotNull);
      expect(savedV!.vehicleModel, 'تويوتا كورولا');

      final walletRepo = WalletRepo();
      final balance = await walletRepo.getCaptainBalance('capt_1');
      expect(balance['outstanding_due'], 0.0);
      expect(balance['credit_limit'], 500.0);

      final settled = await walletRepo.settleOutstandingDues(
        captainId: 'capt_1',
        amount: 85.0,
      );
      expect(settled, true);
    });
  });
}
