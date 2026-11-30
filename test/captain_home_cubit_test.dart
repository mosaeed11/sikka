import 'package:flutter_test/flutter_test.dart';
import 'package:sikka/features/captain/logic/captain_home_cubit.dart';

void main() {
  group('CaptainHomeCubit Tests', () {
    late CaptainHomeCubit cubit;

    setUp(() {
      cubit = CaptainHomeCubit();
    });

    tearDown(() {
      cubit.close();
    });

    test('initial state has default captain properties and active status', () {
      expect(cubit.state.captainName, 'كابتن سِكّة');
      expect(cubit.state.isOnline, true);
      expect(cubit.state.selectedNavIndex, 0);
      expect(cubit.state.pendingRequest, isNull);
      expect(cubit.state.upcomingRide, isNull);
      expect(cubit.state.financialSummary.weeklyRevenue, 0);
      expect(cubit.state.financialSummary.netEarnings, 0);
    });

    test('toggleOnlineStatus switches online state', () {
      expect(cubit.state.isOnline, true);

      cubit.toggleOnlineStatus();
      expect(cubit.state.isOnline, false);

      cubit.toggleOnlineStatus();
      expect(cubit.state.isOnline, true);
    });

    test('selectNavTab updates selectedNavIndex', () {
      expect(cubit.state.selectedNavIndex, 0);

      cubit.selectNavTab(1);
      expect(cubit.state.selectedNavIndex, 1);

      cubit.selectNavTab(2);
      expect(cubit.state.selectedNavIndex, 2);

      cubit.selectNavTab(0);
      expect(cubit.state.selectedNavIndex, 0);
    });

    test('dismissPendingRequest sets pendingRequest to null', () {
      cubit.dismissPendingRequest();
      expect(cubit.state.pendingRequest, isNull);
    });
  });
}
