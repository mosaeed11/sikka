import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sikka/features/captain/logic/ride_requests_cubit.dart';
import 'package:sikka/features/captain/logic/ride_requests_state.dart';
import 'package:sikka/features/captain/presentation/ride_requests_screen.dart';

void main() {
  testWidgets('RideRequestsScreen renders all UI elements accurately',
      (WidgetTester tester) async {
    // Set screen size matching modern mobile device
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final cubit = RideRequestsCubit(
      autoStartTimer: false,
      initialState: const RideRequestsState(
        hasPendingRequest: true,
        rideTitle: '٠٨:٣٠ ص • المعادي ← التجمع',
        secondsLeft: 5,
        totalCapacity: 3,
        currentlyBooked: 2,
        confirmedPassengers: ['كريم م.', 'أحمد س.'],
        requestPassengerName: 'عمر خالد',
        requestPassengerRating: 4.85,
        requestPickup: 'محطة مترو المعادي (على طريقك تماماً)',
        requestDropoff: 'شارع التسعين - عند الداون تاون',
        requestFare: 50,
        requestSeats: 1,
        queuedPassengerName: 'سارة محمود',
        queuedRequestFare: 50,
        queuedRequestSeats: 1,
      ),
    );
    addTearDown(cubit.close);

    await tester.pumpWidget(
      MaterialApp(
        home: RideRequestsScreen(cubit: cubit),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Top Header
    expect(find.text('طلبات الركوب'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_forward_rounded), findsOneWidget);
    expect(find.byIcon(Icons.person_rounded), findsWidgets);

    // 2. Active Route Context Banner
    expect(find.text('رحلة اليوم الحالية'), findsOneWidget);
    expect(find.text('٠٨:٣٠ ص • المعادي ← التجمع'), findsOneWidget);
    expect(find.text('مباشر الآن'), findsOneWidget);
    expect(find.byIcon(Icons.directions_car_rounded), findsOneWidget);

    // 3. SECTION 1: Urgent 10-Second Live Incoming Request Card
    expect(find.text('طلب فوري'), findsOneWidget);
    expect(find.byIcon(Icons.timer_rounded), findsOneWidget);
    expect(find.text('عمر خالد'), findsOneWidget);
    expect(find.text('موثّق بالهوية ✓'), findsOneWidget);
    expect(find.text('4.85'), findsOneWidget);
    expect(find.text('· راكب موثق'), findsOneWidget);
    expect(find.text('مقعد واحد (١)'), findsOneWidget);

    // Route Details Panel
    expect(find.text('تطابق مسار ٩٦٪ • نفس السِكّة'), findsOneWidget);
    expect(find.text('٠ كم انحراف عن طريقك'), findsOneWidget);
    expect(find.text('نقطة الركوب'), findsOneWidget);
    expect(find.text('محطة مترو المعادي (على طريقك تماماً)'), findsWidgets);
    expect(find.text('نقطة النزول'), findsOneWidget);
    expect(find.text('شارع التسعين - عند الداون تاون'), findsWidgets);

    // Pricing & Payment Strip
    expect(find.text('إجمالي الأجرة المستحقة'), findsOneWidget);
    expect(find.text('٥٠ ج.م'), findsWidgets);
    expect(find.text('كاش عند الصعود'), findsOneWidget);

    // Dual Actions
    expect(find.text('قبول الراكب ✓'), findsOneWidget);
    expect(find.text('رفض'), findsOneWidget);

    // 4. SECTION 2: Pending / Queued Request Card
    final queuedCardFinder = find.text('طلب إضافي في الانتظار');
    await tester.ensureVisible(queuedCardFinder);
    expect(queuedCardFinder, findsOneWidget);
    expect(find.text('في انتظار حسم الطلب الأول'), findsOneWidget);
    expect(find.text('سارة محمود'), findsOneWidget);
    expect(find.text('مقعد واحد • ٥٠ ج.م'), findsOneWidget);
    expect(find.text('١ كرسي'), findsOneWidget);
    expect(find.text('محطة مترو المعادي (على طريقك تماماً)'), findsWidgets);
    expect(find.text('شارع التسعين - عند الداون تاون'), findsWidgets);

    // 5. SECTION 3: Current Ride Seat Status Tracker
    final trackerFinder = find.text('إشغال السيارة');
    await tester.ensureVisible(trackerFinder);
    expect(trackerFinder, findsOneWidget);
    expect(find.text('فاضل كرسي واحد فقط'), findsOneWidget);
    expect(find.text('٢ من ٣'), findsOneWidget);
    expect(find.text('كراسي محجوزة'), findsOneWidget);
    expect(find.text('مطلوب'), findsOneWidget);
    expect(find.text('الركاب المؤكدين في هذه الرحلة:'), findsOneWidget);
    expect(find.text('كريم م.'), findsOneWidget);
    expect(find.text('أحمد س.'), findsOneWidget);

    // 6. SECTION 4: System Rule & Transparency Notice
    final noticeFinder = find.text('نظام الـ ١٠ ثواني لخدمة سريعة');
    await tester.ensureVisible(noticeFinder);
    expect(noticeFinder, findsOneWidget);
    expect(
      find.text(
        'بيضمن سرعة التأكيد للراكب علشان سِكّتك تتحرك في ميعادها بدون تأخير، ولو لم يُقبل الطلب في الوقت بيتحوّل فوراً لكابتن تاني على نفس الخط.',
      ),
      findsOneWidget,
    );

    // 7. Interactive Action: Accept Request
    final acceptButtonFinder = find.text('قبول الراكب ✓');
    await tester.ensureVisible(acceptButtonFinder);
    await tester.tap(acceptButtonFinder);
    await tester.pumpAndSettle();

    // Verify Accepted State
    expect(find.text('تم القبول ✓'), findsOneWidget);
    expect(find.text('تم قبول الراكب بنجاح'), findsOneWidget);

    final fullOccupancyFinder = find.text('السيارة مكتملة بالكامل ✓');
    await tester.ensureVisible(fullOccupancyFinder);
    expect(fullOccupancyFinder, findsOneWidget);
    expect(find.text('٣ من ٣'), findsOneWidget);
    expect(find.text('عمر خالد'), findsWidgets);
  });
}
