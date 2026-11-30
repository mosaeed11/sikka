import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sikka/features/rides/logic/my_rides_cubit.dart';
import 'package:sikka/features/rides/logic/my_rides_state.dart';
import 'package:sikka/features/rides/presentation/my_rides_screen.dart';

void main() {
  group('MyRidesCubit Unit Tests', () {
    test('initial state has upcoming and completed rides', () {
      final cubit = MyRidesCubit();
      expect(cubit.state.selectedTab, MyRidesTab.upcoming);
      expect(cubit.state.upcomingRides.length, 2);
      expect(cubit.state.completedRides.length, 2);
      cubit.close();
    });

    test('selectTab changes active tab', () {
      final cubit = MyRidesCubit();
      cubit.selectTab(MyRidesTab.completed);
      expect(cubit.state.selectedTab, MyRidesTab.completed);
      expect(cubit.state.currentList.length, 2);
      cubit.close();
    });

    test('cancelRide removes ride from upcoming', () {
      final cubit = MyRidesCubit();
      final initialCount = cubit.state.upcomingRides.length;
      cubit.cancelRide('ride_active_01');
      expect(cubit.state.upcomingRides.length, initialCount - 1);
      cubit.close();
    });
  });

  group('MyRidesScreen Widget Tests', () {
    testWidgets('renders tabs and ride cards', (tester) async {
      final cubit = MyRidesCubit();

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
  });
}
