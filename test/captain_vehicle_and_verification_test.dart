import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sikka/features/captain/logic/vehicle_cubit.dart';
import 'package:sikka/features/captain/logic/verification_cubit.dart';
import 'package:sikka/features/captain/presentation/vehicle_screen.dart';
import 'package:sikka/features/captain/presentation/verification_screen.dart';

void main() {
  group('VehicleCubit Unit Tests', () {
    test('initial state has vehicle data', () {
      final cubit = VehicleCubit();
      expect(cubit.state.manufacturer, 'تويوتا');
      expect(cubit.state.modelName, 'كورولا');
      expect(cubit.state.plateLetters, 'س ق ل');
      expect(cubit.state.plateNumbers, '٧ ٤ ٢');
      expect(cubit.state.hasAc, true);
      cubit.close();
    });

    test('updateAc and updateSmoking toggles state', () {
      final cubit = VehicleCubit();
      cubit.updateAc(false);
      expect(cubit.state.hasAc, false);
      cubit.updateSmoking(true);
      expect(cubit.state.isSmokingAllowed, true);
      cubit.close();
    });
  });

  group('VerificationCubit Unit Tests', () {
    test('initial state has 4 verified documents', () {
      final cubit = VerificationCubit();
      expect(cubit.state.documents.length, 4);
      expect(cubit.state.isFullyVerified, true);
      cubit.close();
    });
  });

  group('VehicleScreen Widget Tests', () {
    testWidgets('renders Egyptian license plate and specifications', (tester) async {
      final cubit = VehicleCubit();

      await tester.pumpWidget(
        MaterialApp(
          home: VehicleScreen(cubit: cubit),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('بيانات عربيتي'), findsOneWidget);
      expect(find.text('مــصــر'), findsOneWidget);
      expect(find.text('EGYPT'), findsOneWidget);
      expect(find.text('المواصفات الفنية المعتمدة'), findsOneWidget);

      cubit.close();
    });
  });

  group('VerificationScreen Widget Tests', () {
    testWidgets('renders hero verified card and documents matrix', (tester) async {
      final cubit = VerificationCubit();

      await tester.pumpWidget(
        MaterialApp(
          home: VerificationScreen(cubit: cubit),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('حالة التحقق والتوثيق'), findsOneWidget);
      expect(find.text('حساب الكابتن موثق ومعتمد بالكامل ✓'), findsOneWidget);
      expect(find.text('بطاقة الرقم القومي المصرية'), findsOneWidget);
      expect(find.text('رخصة القيادة الشخصية (خاصة)'), findsOneWidget);

      cubit.close();
    });
  });
}
