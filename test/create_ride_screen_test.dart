import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sikka/features/rides/presentation/create_ride_screen.dart';

final Uint8List _transparentPng = Uint8List.fromList(<int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, 0x49,
  0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, 0x08, 0x06,
  0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44,
  0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00, 0x05, 0x00, 0x01, 0x0D,
  0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE, 0x42,
  0x60, 0x82,
]);

class _MockHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return _FakeHttpClient();
  }
}

class _FakeHttpClient implements HttpClient {
  @override
  bool autoUncompress = true;
  @override
  Duration? connectionTimeout;
  @override
  Duration idleTimeout = const Duration(seconds: 15);
  @override
  int? maxConnectionsPerHost;
  @override
  String? userAgent;

  @override
  void addCredentials(Uri url, String realm, HttpClientCredentials credentials) {}
  @override
  void addProxyCredentials(String host, int port, String realm, HttpClientCredentials credentials) {}
  @override
  set authenticate(Future<bool> Function(Uri url, String scheme, String? realm)? f) {}
  @override
  set authenticateProxy(Future<bool> Function(String host, int port, String scheme, String? realm)? f) {}
  @override
  set badCertificateCallback(bool Function(X509Certificate cert, String host, int port)? callback) {}
  @override
  set findProxy(String Function(Uri url)? f) {}

  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _FakeHttpClientRequest();
  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async => _FakeHttpClientRequest();
  @override
  void close({bool force = false}) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHttpClientRequest implements HttpClientRequest {
  @override
  final HttpHeaders headers = _FakeHttpHeaders();

  @override
  Future<HttpClientResponse> close() async => _FakeHttpClientResponse();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHttpHeaders implements HttpHeaders {
  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) {}
  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHttpClientResponse extends Stream<List<int>> implements HttpClientResponse {
  @override
  int get statusCode => 200;
  @override
  int get contentLength => _transparentPng.length;
  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;
  @override
  final HttpHeaders headers = _FakeHttpHeaders();

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream<List<int>>.fromIterable([_transparentPng]).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUpAll(() {
    HttpOverrides.global = _MockHttpOverrides();
  });

  testWidgets('CreateRideScreen renders all UI elements accurately', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(
        home: CreateRideScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Top Header
    expect(find.text('Create Ride'), findsOneWidget);

    // 2. Map Backdrop Badges
    expect(find.text('الطريق الدائري متاح وسلس'), findsOneWidget);
    expect(find.text('المركبة المسجلة'), findsOneWidget);

    // 3. Progress Card
    expect(find.text('خطوة ١ من ٢ • إعداد المسار'), findsOneWidget);
    expect(find.text('حدد خط سيرك والوقت والكراسي المتاحة'), findsOneWidget);

    // 4. Section 2: Route Corridor Card
    expect(find.text('مسار الرحلة'), findsOneWidget);
    expect(find.text('٢٤ كم • عبر الطريق الدائري'), findsOneWidget);
    expect(find.text('نقطة الانطلاق (الركوب)'), findsOneWidget);
    expect(find.text('المعادي — محطة مترو المعادي'), findsOneWidget);
    expect(find.text('شارع ٩، أمام مخرج المترو الرئيسي'), findsOneWidget);
    expect(find.text('الوجهة النهائية (النزول)'), findsOneWidget);
    expect(find.text('التجمع الخامس — كونكورد بلازا'), findsOneWidget);
    expect(find.text('شارع التسعين الجنوبي، بجوار البوابة الرئيسية'), findsOneWidget);

    // 5. Section 3: Departure Date & Time
    expect(find.text('موعد التحرك'), findsOneWidget);
    expect(find.text('لاحقًا (مجدول)'), findsOneWidget);
    expect(find.text('دلوقتي (فوري)'), findsOneWidget);
    expect(find.text('وقت المغادرة'), findsOneWidget);
    expect(find.text('اليوم والتاريخ'), findsOneWidget);

    // Toggle Instant / Scheduled
    await tester.ensureVisible(find.text('دلوقتي (فوري)'));
    await tester.tap(find.text('دلوقتي (فوري)'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('لاحقًا (مجدول)'));
    await tester.tap(find.text('لاحقًا (مجدول)'));
    await tester.pumpAndSettle();

    // 6. Section 4: Available Seats Configuration
    final seatsSectionFinder = find.text('كام كرسي فاضي في عربيتك؟');
    await tester.ensureVisible(seatsSectionFinder);
    expect(seatsSectionFinder, findsOneWidget);
    expect(find.text('حدد عدد المقاعد المتاحة للركاب (بحد أقصى ٤ مقاعد)'), findsOneWidget);
    expect(find.text('أنت (السائق)'), findsOneWidget);
    expect(find.text('٣ كراسي'), findsOneWidget);
    expect(find.text('متاحة للحجز'), findsOneWidget);

    // Test Stepper: Increment to 4
    final plusFinder = find.byKey(const ValueKey('increment_seat'));
    await tester.tap(plusFinder);
    await tester.pumpAndSettle();
    expect(find.text('٤ كراسي'), findsOneWidget);

    // Test Stepper: Decrement back to 3
    final minusFinder = find.byKey(const ValueKey('decrement_seat'));
    await tester.tap(minusFinder);
    await tester.pumpAndSettle();
    expect(find.text('٣ كراسي'), findsOneWidget);

    // 7. Section 5: Transparent Passenger Price Calculation
    final priceTitleFinder = find.text('تسعيرة سِكّة العادلة للمقعد الواحد');
    await tester.ensureVisible(priceTitleFinder);
    expect(priceTitleFinder, findsOneWidget);
    expect(find.text('سعر الكرسي الثابت:'), findsOneWidget);
    expect(find.text('٥٠'), findsOneWidget);
    expect(find.text('ج.م / للراكب'), findsOneWidget);
    expect(find.text('إجمالي التحصيل إذا اكتملت الرحلة:'), findsOneWidget);
    expect(find.text('١٥٠ ج.م'), findsOneWidget);
    expect(find.text('رسوم منصة سِكّة وتأمين الطريق (١٠٪):'), findsOneWidget);
    expect(find.text('١٥ ج.م'), findsOneWidget);
    expect(find.text('صافي تقدير دخل الكابتن:'), findsOneWidget);
    expect(find.text('١٣٥ ج.م'), findsOneWidget);

    // 8. Section 6: Route Deviation Notice
    final deviationFinder = find.text('مرونة المسار المسموح بها');
    await tester.ensureVisible(deviationFinder);
    expect(deviationFinder, findsOneWidget);

    // 9. Section 7: Payment Methods Accepted
    final paymentTitleFinder = find.text('طرق الدفع المسموح بها من الركاب');
    await tester.ensureVisible(paymentTitleFinder);
    expect(paymentTitleFinder, findsOneWidget);
    expect(find.text('كاش يد بيد'), findsOneWidget);
    expect(find.text('محفظة سِكّة الرقمية'), findsOneWidget);

    // 10. Social Captain Note
    final socialFinder = find.text(
      '"نفس السِكّة، نروح سوا." أنت بتساعد في حل أزمة الزحمة وبتقلل البصمة الكربونية للقاهرة.',
    );
    await tester.ensureVisible(socialFinder);
    expect(socialFinder, findsOneWidget);

    // 11. Bottom Action Sheet CTA: "مراجعة ونشر الرحلة"
    expect(find.text('مراجعة ونشر الرحلة'), findsOneWidget);
    await tester.tap(find.text('مراجعة ونشر الرحلة'));
    await tester.pumpAndSettle();

    expect(find.text('تم نشر رحلتك بنجاح!'), findsOneWidget);
    expect(find.text('حسناً'), findsOneWidget);

    // Dismiss Dialog
    await tester.tap(find.text('حسناً'));
    await tester.pumpAndSettle();
    expect(find.text('تم نشر رحلتك بنجاح!'), findsNothing);
  });

  testWidgets('CreateRideScreen opens location picker and changes corridor dynamically', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(
        home: CreateRideScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Tap on pickup location
    final pickupFinder = find.text('المعادي — محطة مترو المعادي');
    await tester.ensureVisible(pickupFinder);
    await tester.tap(pickupFinder);
    await tester.pumpAndSettle();

    // Verify modal is displayed
    expect(find.text('اختر نقطة الانطلاق للكابتن'), findsOneWidget);

    // Pick "مدينة نصر"
    final nasrCityFinder = find.textContaining('مدينة نصر');
    expect(nasrCityFinder, findsWidgets);
    await tester.tap(nasrCityFinder.first);
    await tester.pumpAndSettle();

    // Verify modal dismissed and new pickup corridor is displayed
    expect(find.textContaining('مدينة نصر'), findsWidgets);
  });
}
