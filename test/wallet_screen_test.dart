import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sikka/features/wallet/logic/wallet_cubit.dart';
import 'package:sikka/features/wallet/logic/wallet_state.dart';
import 'package:sikka/features/wallet/presentation/wallet_screen.dart';

void main() {
  group('WalletCubit Unit Tests', () {
    test('initial state has balance, transactions, and cash method', () {
      final cubit = WalletCubit();
      expect(cubit.state.balance, 240.0);
      expect(cubit.state.selectedPaymentMethod, PaymentMethodType.cash);
      expect(cubit.state.transactions.isNotEmpty, true);
      cubit.close();
    });

    test('selectPaymentMethod changes method', () {
      final cubit = WalletCubit();
      cubit.selectPaymentMethod(PaymentMethodType.instapay);
      expect(cubit.state.selectedPaymentMethod, PaymentMethodType.instapay);
      cubit.close();
    });

    test('topUpWallet increases balance and adds transaction', () async {
      final cubit = WalletCubit();
      final initialBalance = cubit.state.balance;
      await cubit.topUpWallet(100.0, 'InstaPay');
      expect(cubit.state.balance, initialBalance + 100.0);
      expect(cubit.state.transactions.first.amount, 100.0);
      cubit.close();
    });
  });

  group('WalletScreen Widget Tests', () {
    testWidgets('renders balance card and payment methods', (tester) async {
      final cubit = WalletCubit();

      await tester.pumpWidget(
        MaterialApp(
          home: WalletScreen(cubit: cubit),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('المحفظة وطرق الدفع'), findsOneWidget);
      expect(find.text('رصيد محفظة سِكّة'), findsNWidgets(2));
      expect(find.text('شحن المحفظة'), findsOneWidget);
      expect(find.text('كاش مباشرة للكابتن'), findsOneWidget);
      expect(find.text('إنستاباي InstaPay'), findsOneWidget);
      expect(find.text('ضمان عمولة سِكّة العادلة (١٠٪ فقط)'), findsOneWidget);

      cubit.close();
    });
  });
}
