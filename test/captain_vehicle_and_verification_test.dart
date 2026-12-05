import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sikka/features/captain/data/vehicle_model.dart';
import 'package:sikka/features/captain/logic/vehicle_cubit.dart';
import 'package:sikka/features/captain/logic/verification_cubit.dart';
import 'package:sikka/features/captain/logic/verification_state.dart';
import 'package:sikka/features/captain/presentation/vehicle_screen.dart';
import 'package:sikka/features/captain/presentation/verification_screen.dart';

void main() {
  group('VehicleCubit Unit Tests', () {
    test('initial state starts clean and populates when vehicle is provided', () {
      final emptyCubit = VehicleCubit();
      expect(emptyCubit.state.manufacturer, '');
      expect(emptyCubit.state.modelName, '');
      expect(emptyCubit.state.plateLetters, '');
      expect(emptyCubit.state.plateNumbers, '');
      expect(emptyCubit.state.hasAc, true);
      emptyCubit.close();

      final cubit = VehicleCubit(
        initialVehicle: const VehicleModel(
          id: 'v_1',
          captainId: 'c_1',
          vehicleModel: 'تويوتا كورولا',
          vehicleColor: 'فضي ميتاليك',
          licensePlate: 'س ق ل ٧ ٤ ٢',
        ),
      );
      expect(cubit.state.manufacturer, 'تويوتا');
      expect(cubit.state.modelName, 'كورولا');
      expect(cubit.state.plateLetters, 'س ق ل');
      expect(cubit.state.plateNumbers, '٧ ٤ ٢');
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
    test('initial state starts clean without dummy docs', () {
      final cubit = VerificationCubit();
      expect(cubit.state.documents.length, 0);
      expect(cubit.state.isFullyVerified, false);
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
      final cubit = VerificationCubit(
        initialState: const VerificationState(
          isFullyVerified: true,
          captainName: 'كابتن سِكّة',
          nationalIdMasked: '010•••••',
          documents: [
            VerificationDocItem(
              id: 'nid',
              title: 'بطاقة الرقم القومي المصرية',
              description: 'صورة واضحة للوجه والظهر',
              expiryDate: 'سارية',
              status: DocumentStatus.approved,
            ),
            VerificationDocItem(
              id: 'dl',
              title: 'رخصة القيادة الشخصية (خاصة)',
              description: 'رخصة قيادة سارية',
              expiryDate: 'سارية',
              status: DocumentStatus.approved,
            ),
          ],
        ),
      );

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
