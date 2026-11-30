import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sikka/features/captain/logic/captain_home_cubit.dart';
import 'package:sikka/features/captain/logic/captain_home_state.dart';
import 'package:sikka/features/captain/presentation/captain_home_screen.dart';

void main() {
  testWidgets('CaptainHomeScreen renders all UI elements accurately', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);

    final testCubit = CaptainHomeCubit(
      initialState: const CaptainHomeState(
        captainName: 'أحمد',
        pendingRequest: CaptainPendingRequest(
          passengerName: 'عمر خالد',
          route: 'محطة المترو ← التجمع',
          rating: '4.8',
          secondsRemaining: 10,
        ),
        upcomingRide: CaptainUpcomingRide(
          time: '٠٨:٣٠ ص',
          expectedEarnings: 160,
          pickupPoint: 'المعادي (شارع ٩)',
          dropoffPoint: 'التجمع الخامس (شارع التسعين الجنوبي)',
          totalSeats: 4,
          bookedSeats: 3,
          confirmedPassengers: ['كريم م.', 'سلمى ع.', 'محمد ت.'],
        ),
        financialSummary: CaptainFinancialSummary(
          weeklyRevenue: 850,
          commissionAmount: 85,
          netEarnings: 765,
          gasGoal: 1000,
          gasGoalProgress: 0.76,
          weeklyGrowthPercentage: 18,
        ),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: CaptainHomeScreen(cubit: testCubit),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Top Header
    expect(find.text('كابتن نشط'), findsOneWidget);
    expect(find.text('راكب'), findsOneWidget);

    // 2. Welcome & Primary Operational Card
    expect(find.text('صباح الخير يا كابتن أحمد'), findsOneWidget);
    expect(find.text('نشط ومستعد'), findsOneWidget);
    expect(find.text('رايح فين النهاردة؟'), findsOneWidget);
    expect(find.text('اعمل رحلة جديدة'), findsOneWidget);

    // 3. Incoming Live Ride Requests Banner
    expect(find.text('عندك طلب ركوب جديد معلّق!'), findsOneWidget);
    expect(find.text('١٠ ثواني'), findsOneWidget);
    expect(find.text('عمر خالد'), findsOneWidget);
    expect(find.text('محطة المترو ← التجمع'), findsOneWidget);
    expect(find.text('4.8'), findsOneWidget);
    expect(find.text('مراجعة'), findsOneWidget);

    // 4. Today's Upcoming Ride Card
    expect(find.text('رحلة اليوم • ٠٨:٣٠ ص'), findsOneWidget);
    expect(find.text('المتوقع: ١٦٠ ج.م'), findsOneWidget);
    expect(find.text('نقطة الانطلاق'), findsOneWidget);
    expect(find.text('المعادي (شارع ٩)'), findsOneWidget);
    expect(find.text('الوجهة والوصول'), findsOneWidget);
    expect(find.text('التجمع الخامس (شارع التسعين الجنوبي)'), findsOneWidget);
    expect(find.text('٣ من ٤ كراسي محجوزة'), findsOneWidget);
    expect(find.text('باقي كرسي!'), findsOneWidget);
    expect(find.text('الركاب المؤكدين:'), findsOneWidget);
    expect(find.text('كريم م.، سلمى ع.، محمد ت.'), findsOneWidget);
    expect(find.text('إدارة الرحلة وتفاصيل الركاب'), findsOneWidget);
    expect(find.text('تعديل الميعاد أو خط السير'), findsOneWidget);

    // 5. Quick Financial Glance Widget
    expect(find.text('ملخص أسبوعي سريع'), findsOneWidget);
    expect(find.text('+١٨٪'), findsOneWidget);
    expect(find.text('إيراد الأسبوع'), findsOneWidget);
    expect(find.text('٨٥٠ ج.م'), findsOneWidget);
    expect(find.text('عمولة سِكّة (١٠٪)'), findsOneWidget);
    expect(find.text('٨٥ ج.م'), findsOneWidget);
    expect(find.text('صافي أرباحك'), findsOneWidget);
    expect(find.text('٧٦٥ ج.م'), findsOneWidget);
    expect(find.text('تغطية مصاريف بنزين الأسبوع (الهدف ١٠٠٠ ج.م)'), findsOneWidget);
    expect(find.text('٧٦٪'), findsOneWidget);
    expect(find.text('تفاصيل الإيرادات والمحفظة'), findsOneWidget);

    // 6. Quick Rules & Tips Pill
    expect(find.text('تذكير سِكّة الذكي'), findsOneWidget);
    expect(
      find.text('التزامك بنقطة الالتقاء الرئيسية على الطريق السريع بيوفر وقتك ووقت الركاب وبيقلل الزحمة.'),
      findsOneWidget,
    );

    // 7. Bottom Navigation Bar (4 items: الرئيسية، رحلاتي، إيراداتي، حسابي)
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('رحلاتي'), findsOneWidget);
    expect(find.text('إيراداتي'), findsOneWidget);
    expect(find.text('حسابي'), findsOneWidget);

    // Verify top header notification icon
    expect(find.byIcon(Icons.notifications_none_rounded), findsOneWidget);

    // 8. Test Tab Switching
    await tester.tap(find.text('إيراداتي'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('الرئيسية'));
    await tester.pumpAndSettle();

    // Test Role Switch button tap
    await tester.tap(find.text('راكب'));
    await tester.pumpAndSettle();

    // 9. Test Online Status Toggle
    final onlineToggleFinder = find.byKey(const ValueKey('captain_online_toggle_card'));
    await tester.tap(onlineToggleFinder);
    await tester.pumpAndSettle();

    expect(find.text('غير متصل'), findsOneWidget);
    expect(find.text('كابتن غير متصل'), findsOneWidget);

    await tester.tap(onlineToggleFinder);
    await tester.pumpAndSettle();

    expect(find.text('نشط ومستعد'), findsOneWidget);
    expect(find.text('كابتن نشط'), findsOneWidget);
  });
}
