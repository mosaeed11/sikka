import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sikka/features/captain/presentation/captain_earnings_screen.dart';

void main() {
  testWidgets('CaptainEarningsScreen renders all UI elements accurately',
      (WidgetTester tester) async {
    // Set screen size matching modern mobile device
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      const MaterialApp(
        home: CaptainEarningsScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Top Header Bar
    expect(find.text('كابتن نشط'), findsOneWidget);
    expect(find.text('راكب'), findsOneWidget);
    expect(find.byIcon(Icons.swap_horiz_rounded), findsOneWidget);
    expect(find.byIcon(Icons.person_rounded), findsWidgets);

    // 2. Heading & Period Selector
    expect(find.text('إيراداتي ومحفظتي'), findsOneWidget);
    expect(find.text('شفافية كاملة لرحلاتك وأرباحك مع سِكّة'), findsOneWidget);
    expect(find.text('هذا الأسبوع'), findsOneWidget);
    expect(find.text('الشهر الحالي'), findsOneWidget);
    expect(find.text('إجمالي الرحلات'), findsOneWidget);

    // Test Toggling Period Selector
    await tester.tap(find.text('الشهر الحالي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('هذا الأسبوع'));
    await tester.pumpAndSettle();

    // 3. Main Financial Balance Card
    expect(find.text('صافي أرباحك المستحقة'), findsOneWidget);
    expect(find.text('٢,٢٠٥'), findsOneWidget);
    expect(find.text('التسوية: الخميس'), findsOneWidget);
    expect(find.text('إجمالي إيراد المشاوير:'), findsOneWidget);
    expect(find.text('٢,٤٥٠ ج.م'), findsOneWidget);
    expect(find.text('عمولة منصة سِكّة (١٠٪ ثبات أمان):'), findsOneWidget);
    expect(find.text('-٢٤٥ ج.م'), findsOneWidget);
    expect(find.text('متوسط دخل المشوار'), findsOneWidget);
    expect(find.text('١٢٢٫٥ ج.م'), findsOneWidget);
    expect(find.text('الرحلات المنفذة'), findsOneWidget);
    expect(find.text('١٨ رحلة'), findsOneWidget);

    // 4. Outstanding Balance & Commission Settlement Box
    final settlementFinder = find.text('المبلغ المستحق لسِكّة');
    await tester.ensureVisible(settlementFinder);
    expect(settlementFinder, findsOneWidget);
    expect(find.text('عن رحلات الكاش المحصّلة'), findsOneWidget);
    expect(find.text('٨٥ ج.م'), findsOneWidget);
    expect(find.text('الحد الائتماني: ٥٠٠ ج.م'), findsOneWidget);
    expect(find.text('الحساب نشط ومستقر'), findsOneWidget);

    // 5. Recent Completed Trips & Commission Ledger
    final ledgerTitleFinder = find.text('سجل الرحلات والمعاملات الأخيرة');
    await tester.ensureVisible(ledgerTitleFinder);
    expect(ledgerTitleFinder, findsOneWidget);
    expect(find.text('عرض الكل'), findsOneWidget);

    // Item 1: Maadi to 5th Settlement
    expect(find.text('المعادي ← التجمع الخامس'), findsOneWidget);
    expect(find.text('كاش مباشر'), findsOneWidget);
    expect(find.text('٣ ركاب'), findsOneWidget);
    expect(find.text('التحصيل: +١٥٠ ج.م'), findsOneWidget);
    expect(find.text('سِكّة: -١٥ ج.م'), findsOneWidget);
    expect(find.text('صافي: +١٣٥ ج.م'), findsOneWidget);

    // Item 2: Zayed to Smart Village
    expect(find.text('الشيخ زايد ← القرية الذكية'), findsOneWidget);
    expect(find.text('محفظة إلكترونية'), findsOneWidget);
    expect(find.text('٢ ركاب'), findsOneWidget);
    expect(find.text('التحصيل: +٩٠ ج.م'), findsOneWidget);
    expect(find.text('سِكّة: -٩ ج.م'), findsOneWidget);
    expect(find.text('صافي: +٨١ ج.م'), findsOneWidget);

    // Item 3: Weekly Settlement
    expect(find.text('سداد عمولات أسبوعية ناجح'), findsOneWidget);
    expect(find.text('الخميس الماضي • سداد إلكتروني'), findsOneWidget);
    expect(find.text('-١٨٠ ج.م'), findsOneWidget);

    // 6. Platform Promise Note
    final promiseFinder = find.textContaining('١٠٪ فقط');
    await tester.ensureVisible(promiseFinder);
    expect(promiseFinder, findsOneWidget);

    // 7. Persistent Bottom Navigation Bar
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('رحلاتي'), findsOneWidget);
    expect(find.text('إيراداتي'), findsWidgets);
    expect(find.text('الإشعارات'), findsOneWidget);
    expect(find.text('حسابي'), findsOneWidget);

    // 8. Interactive Settlement Action
    final settleButtonFinder = find.text('سداد المستحقات الآن (٨٥ ج.م)');
    await tester.ensureVisible(settleButtonFinder);
    await tester.tap(settleButtonFinder);
    await tester.pumpAndSettle();

    // Verify Modal Appears
    expect(find.text('سداد مستحقات سِكّة'), findsOneWidget);
    expect(find.text('الدفع اللحظي عبر إنستاباي (InstaPay)'), findsOneWidget);
    expect(find.text('تأكيد وسداد ٨٥ ج.م'), findsOneWidget);

    // Confirm Settlement
    await tester.tap(find.text('تأكيد وسداد ٨٥ ج.م'));
    await tester.pumpAndSettle();

    // Verify Settled State
    expect(find.text('تم سداد المستحقات بالكامل ✓'), findsOneWidget);
    expect(find.text('٠ ج.م'), findsOneWidget);
  });
}
