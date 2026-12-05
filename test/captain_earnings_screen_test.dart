import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sikka/features/captain/presentation/captain_earnings_screen.dart';

void main() {
  testWidgets('CaptainEarningsScreen renders all UI elements accurately with clean state',
      (WidgetTester tester) async {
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

    // 3. Main Financial Balance Card (Clean zero defaults)
    expect(find.text('صافي أرباحك المستحقة'), findsOneWidget);
    expect(find.text('٠'), findsWidgets);
    expect(find.text('التسوية: الخميس'), findsOneWidget);
    expect(find.text('إجمالي إيراد المشاوير:'), findsOneWidget);
    expect(find.text('٠ ج.م'), findsWidgets);
    expect(find.text('عمولة منصة سِكّة (١٠٪ ثبات أمان):'), findsOneWidget);
    expect(find.text('متوسط دخل المشوار'), findsOneWidget);
    expect(find.text('الرحلات المنفذة'), findsOneWidget);
    expect(find.text('٠ رحلة'), findsOneWidget);

    // 4. Outstanding Balance & Commission Settlement Box (Zero dues = All settled)
    final settlementFinder = find.text('المبلغ المستحق لسِكّة');
    await tester.ensureVisible(settlementFinder);
    expect(settlementFinder, findsOneWidget);
    expect(find.text('عن رحلات الكاش المحصّلة'), findsOneWidget);
    expect(find.text('الحد الائتماني: ٥٠٠ ج.م'), findsOneWidget);
    expect(find.text('الحساب نشط ومستقر'), findsOneWidget);
    expect(find.text('تم سداد المستحقات بالكامل ✓'), findsOneWidget);

    // 5. Recent Completed Trips & Commission Ledger (Empty clean state without dummy data)
    final ledgerTitleFinder = find.text('سجل الرحلات والمعاملات الأخيرة');
    await tester.ensureVisible(ledgerTitleFinder);
    expect(ledgerTitleFinder, findsOneWidget);
    expect(find.text('لا توجد رحلات أو معاملات مالية مسجلة حتى الآن'), findsOneWidget);
    expect(find.text('المعادي ← التجمع الخامس'), findsNothing);

    // 6. Platform Promise Note
    final promiseFinder = find.textContaining('١٠٪ فقط');
    await tester.ensureVisible(promiseFinder);
    expect(promiseFinder, findsOneWidget);

    // 7. Persistent Bottom Navigation Bar (4 items: الرئيسية، رحلاتي، إيراداتي، حسابي)
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('رحلاتي'), findsOneWidget);
    expect(find.text('إيراداتي'), findsWidgets);
    expect(find.text('حسابي'), findsOneWidget);
  });
}
