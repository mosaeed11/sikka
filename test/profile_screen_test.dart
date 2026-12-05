import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sikka/core/storage/app_preferences.dart';
import 'package:sikka/features/auth/data/user_model.dart';
import 'package:sikka/features/auth/logic/auth_cubit.dart';
import 'package:sikka/features/profile/logic/profile_cubit.dart';
import 'package:sikka/features/profile/presentation/profile_screen.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppPreferences.init();
    AuthCubit.resetSession();
  });

  tearDown(() {
    AuthCubit.resetSession();
  });

  const testUser = UserModel(
    id: 'u1',
    fullName: 'محمد سعيد',
    phone: '01012345678',
    role: 'passenger',
    rating: 4.9,
    totalRides: 54,
    isCaptainVerified: true,
    captainStatus: 'approved',
  );

  group('ProfileCubit Unit Tests', () {
    test('initial state has passenger mode and user info', () {
      final cubit = ProfileCubit(initialUser: testUser);

      expect(cubit.state.isCaptainMode, false);
      expect(cubit.state.user.fullName, 'محمد سعيد');
      expect(cubit.state.commitmentRate, 100);
      cubit.close();
    });

    test('toggleRole prevents unverified user from switching to captain mode', () async {
      const unverifiedUser = UserModel(
        id: 'u2',
        fullName: 'أحمد محمود',
        role: 'passenger',
        isCaptainVerified: false,
        captainStatus: 'pending',
      );
      final cubit = ProfileCubit(initialUser: unverifiedUser);
      expect(cubit.state.isCaptainMode, false);

      final allowed = await cubit.toggleRole();
      expect(allowed, false);
      expect(cubit.state.isCaptainMode, false);
      expect(cubit.state.user.role, 'passenger');
      cubit.close();
    });

    test('toggleRole switches between passenger and captain mode when verified', () async {
      final cubit = ProfileCubit(initialUser: testUser);
      expect(cubit.state.isCaptainMode, false);

      final allowed = await cubit.toggleRole();
      expect(allowed, true);
      expect(cubit.state.isCaptainMode, true);
      expect(cubit.state.user.role, 'captain');

      await cubit.toggleRole();
      expect(cubit.state.isCaptainMode, false);
      expect(cubit.state.user.role, 'passenger');
      cubit.close();
    });

    test('updateFullName updates user full name', () async {
      final cubit = ProfileCubit(initialUser: testUser);
      await cubit.updateFullName('أحمد علي');
      expect(cubit.state.user.fullName, 'أحمد علي');
      cubit.close();
    });
  });

  group('ProfileScreen Widget Tests', () {
    testWidgets('renders user profile screen with all master cards and actions', (tester) async {
      final cubit = ProfileCubit(initialUser: testUser);

      await tester.pumpWidget(
        MaterialApp(
          home: ProfileScreen(cubit: cubit),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('حسابي'), findsOneWidget);
      expect(find.text('محمد سعيد'), findsNWidgets(2));
      expect(find.text('وضع الراكب'), findsOneWidget);
      expect(find.text('وضع الكابتن'), findsOneWidget);
      expect(find.text('إجمالي الرحلات'), findsOneWidget);
      expect(find.text('معدل الالتزام'), findsOneWidget);
      expect(find.text('تسجيل الخروج'), findsOneWidget);

      cubit.close();
    });
  });
}
