import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sikka/features/rides/data/ride_model.dart';
import 'package:sikka/features/rides/data/rides_repo.dart';
import 'package:sikka/features/rides/logic/my_rides_cubit.dart';
import 'package:sikka/features/rides/logic/my_rides_state.dart';
import 'package:sikka/features/rides/presentation/my_rides_screen.dart';

void main() {
  setUp(() {
    RidesRepo.resetDynamicRegistry();
  });

  tearDown(() {
    RidesRepo.resetDynamicRegistry();
  });
  final testUpcoming = [
    RideModel(
      id: 'ride_active_01',
      captainId: 'capt_1',
      captainName: 'أحمد محمد',
      pickupTitle: 'ميدان التحرير، وسط البلد',
      pickupLat: 30.0444,
      pickupLng: 31.2357,
      dropoffTitle: 'القرية الذكية، ٦ أكتوبر',
      dropoffLat: 30.0711,
      dropoffLng: 31.0215,
      departureTime: DateTime.now().add(const Duration(minutes: 15)),
      status: 'ongoing',
      seatPrice: 45,
    ),
    RideModel(
      id: 'ride_sched_02',
      captainId: 'capt_2',
      captainName: 'محمود حسن',
      pickupTitle: 'ميدان روكسي، مصر الجديدة',
      pickupLat: 30.0911,
      pickupLng: 31.3215,
      dropoffTitle: 'التجمع الخامس، القاهرة الجديدة',
      dropoffLat: 30.0074,
      dropoffLng: 31.4289,
      departureTime: DateTime.now().add(const Duration(days: 1)),
      status: 'scheduled',
      seatPrice: 50,
    ),
  ];

  final testCompleted = [
    RideModel(
      id: 'ride_comp_01',
      captainId: 'capt_3',
      captainName: 'طارق عبد الله',
      pickupTitle: 'المعادي، شارع النصر',
      pickupLat: 29.9602,
      pickupLng: 31.2844,
      dropoffTitle: 'المهندسين، شارع جامعة الدول',
      dropoffLat: 30.0561,
      dropoffLng: 31.2012,
      departureTime: DateTime.now().subtract(const Duration(days: 2)),
      status: 'completed',
      seatPrice: 40,
    ),
  ];

  group('MyRidesCubit Unit Tests', () {
    test('initial state defaults to clean empty lists without dummy data', () {
      final cubit = MyRidesCubit();
      expect(cubit.state.selectedTab, MyRidesTab.upcoming);
      expect(cubit.state.upcomingRides, isEmpty);
      expect(cubit.state.completedRides, isEmpty);
      cubit.close();
    });

    test('selectTab changes active tab and reflects custom rides', () {
      final cubit = MyRidesCubit(
        initialUpcoming: testUpcoming,
        initialCompleted: testCompleted,
      );
      cubit.selectTab(MyRidesTab.completed);
      expect(cubit.state.selectedTab, MyRidesTab.completed);
      expect(cubit.state.currentList.length, 1);
      cubit.close();
    });

    test('cancelRide removes ride from upcoming', () async {
      final cubit = MyRidesCubit(
        initialUpcoming: testUpcoming,
        initialCompleted: testCompleted,
      );
      final initialCount = cubit.state.upcomingRides.length;
      await cubit.cancelRide('ride_active_01');
      expect(cubit.state.upcomingRides.length, initialCount - 1);
      cubit.close();
    });

    test('captain created ride loads automatically in MyRidesCubit', () async {
      final repo = RidesRepo();
      await repo.createRide(RideModel(
        id: 'capt_ride_1',
        captainId: 'captain_1',
        captainName: 'كابتن كريم',
        pickupTitle: 'المعادي',
        pickupLat: 29.96,
        pickupLng: 31.25,
        dropoffTitle: 'التجمع الخامس',
        dropoffLat: 30.01,
        dropoffLng: 31.42,
        departureTime: DateTime.now().add(const Duration(hours: 2)),
        seatPrice: 50,
      ));

      final cubit = MyRidesCubit(isCaptain: true);
      await cubit.loadUserRides(userId: 'captain_1', asCaptain: true);

      expect(cubit.state.upcomingRides.length, 1);
      expect(cubit.state.upcomingRides.first.pickupTitle, 'المعادي');
      cubit.close();
    });
  });

  group('MyRidesScreen Widget Tests', () {
    testWidgets('renders tabs and ride cards when rides exist', (tester) async {
      final cubit = MyRidesCubit(
        initialUpcoming: testUpcoming,
        initialCompleted: testCompleted,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: MyRidesScreen(cubit: cubit),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('سجل رحلاتي'), findsOneWidget);
      expect(find.text('جارية الآن • تتبع مباشر'), findsOneWidget);
      expect(find.text('متابعة الرحلة الحالية الآن'), findsOneWidget);
      expect(find.text('ميدان التحرير، وسط البلد'), findsOneWidget);

      cubit.close();
    });

    testWidgets('renders passenger empty state when no rides exist', (tester) async {
      final cubit = MyRidesCubit(
        initialUpcoming: [],
        initialCompleted: [],
        isCaptain: false,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: MyRidesScreen(cubit: cubit),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('سجل رحلاتي'), findsOneWidget);
      expect(find.text('لا توجد رحلات مجدولة حالياً'), findsOneWidget);
      expect(find.text('دور على رحلة في سِكّتك'), findsOneWidget);

      cubit.close();
    });

    testWidgets('renders captain empty state with create ride CTA when captain has no rides', (tester) async {
      final cubit = MyRidesCubit(
        initialUpcoming: [],
        initialCompleted: [],
        isCaptain: true,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: MyRidesScreen(cubit: cubit, isCaptain: true),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('سجل رحلاتي'), findsOneWidget);
      expect(find.text('لا توجد رحلات منشورة حالياً'), findsOneWidget);
      expect(find.text('اعمل رحلة جديدة'), findsOneWidget);
      expect(find.text('دور على رحلة في سِكّتك'), findsNothing);

      cubit.close();
    });
  });
}
