import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sikka/features/ratings/logic/rate_cubit.dart';
import 'package:sikka/features/ratings/presentation/rate_screen.dart';

void main() {
  group('RateCubit Unit Tests', () {
    test('initial rating is 5 stars', () {
      final cubit = RateCubit();
      expect(cubit.state.rating, 5);
      expect(cubit.state.selectedTags.isEmpty, true);
      cubit.close();
    });

    test('setRating updates star count within limits', () {
      final cubit = RateCubit();
      cubit.setRating(4);
      expect(cubit.state.rating, 4);
      cubit.close();
    });

    test('toggleTag adds and removes compliments', () {
      final cubit = RateCubit();
      cubit.toggleTag('سواقة ممتازة وهادية');
      expect(cubit.state.selectedTags.contains('سواقة ممتازة وهادية'), true);
      cubit.toggleTag('سواقة ممتازة وهادية');
      expect(cubit.state.selectedTags.contains('سواقة ممتازة وهادية'), false);
      cubit.close();
    });

    test('submitRating submits successfully', () async {
      final cubit = RateCubit();
      await cubit.submitRating();
      expect(cubit.state.isSubmitted, true);
      cubit.close();
    });
  });

  group('RateScreen Widget Tests', () {
    testWidgets('renders receipt and rating elements', (tester) async {
      final cubit = RateCubit();

      await tester.pumpWidget(
        MaterialApp(
          home: RateScreen(cubit: cubit),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('إيصال الرحلة والتقييم'), findsOneWidget);
      expect(find.text('حمد الله على سلامتك! 🎉'), findsOneWidget);
      expect(find.text('إيصال رحلة إلكتروني معتمد'), findsOneWidget);
      expect(find.text('قيم تجربة الرحلة مع الكابتن'), findsOneWidget);
      expect(find.text('إرسال التقييم والعودة للرئيسية'), findsOneWidget);

      cubit.close();
    });
  });
}
