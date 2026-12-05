import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sikka/features/rides/presentation/ride_details_screen.dart';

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

  testWidgets('RideDetailsScreen renders all UI elements accurately', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(
        home: RideDetailsScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Header
    expect(find.text('Ride Details'), findsOneWidget);

    // 2. Dynamic Mini Route Map Snippet
    expect(find.text('مسار سريع ومباشر'), findsOneWidget);
    expect(find.text('مسافة ٢٢ كم'), findsOneWidget);
    expect(find.text('المدة المتوقعة: ٣٥ دقيقة'), findsOneWidget);

    // 3. Route Journey Card
    expect(find.text('رحلة اليوم، الأحد'), findsOneWidget);
    expect(find.text('نفس السِكّة'), findsOneWidget);
    expect(find.text('نقطة الركوب'), findsOneWidget);
    expect(find.text('٠٨:٣٠ ص'), findsOneWidget);
    expect(find.text('محطة مترو المعادي'), findsOneWidget);
    expect(find.text('شارع ٩ الرئيسي، أمام البوابة'), findsOneWidget);
    expect(find.text('مسار الرحلة: الطريق الدائري ← محور المشير'), findsOneWidget);
    expect(find.text('نقطة النزول'), findsOneWidget);
    expect(find.text('كونكورد بلازا'), findsOneWidget);
    expect(find.text('شارع التسعين الجنوبي، التجمع الخامس'), findsOneWidget);

    // 4. Route Deviation Banner
    expect(find.text('ملاحظة المسار (انحراف ١.٢ كم)'), findsOneWidget);
    expect(find.text('مسموح به'), findsOneWidget);

    // 5. Verified Captain Card
    expect(find.text('كابتن سِكّة'), findsOneWidget);
    expect(find.text('4.9'), findsOneWidget);
    expect(find.text('(١٤٢ رحلة مكتملة)'), findsOneWidget);
    expect(find.text('🚭 رحلة غير مدخنين'), findsOneWidget);
    expect(find.text('🛡️ عضو موثّق من سنتين'), findsOneWidget);
    expect(find.text('⏱️ ملتزم بالمواعيد'), findsOneWidget);

    // 6. Vehicle Info Card & Seat Availability
    expect(find.text('بيانات السيارة والمقاعد'), findsOneWidget);
    expect(find.text('متبقي كرسيين فقط'), findsOneWidget);
    expect(find.text('سيارة الكابتن المعتمدة'), findsOneWidget);
    expect(find.text('بيانات اللوحة متاحة بعد تأكيد الحجز'), findsOneWidget);
    expect(find.text('مكيفة ❄️'), findsOneWidget);
    expect(find.text('توزيع المقاعد:'), findsOneWidget);
    expect(find.text('مقعدك'), findsOneWidget);
    expect(find.text('متاح'), findsOneWidget);
    expect(find.text('محجوز'), findsOneWidget);

    // 7. Cost Sharing & Payment Selection
    expect(find.text('إجمالي المشاركة'), findsOneWidget);
    expect(find.text('وفرت ٦٠٪ عن التاكسي'), findsOneWidget);
    expect(find.text('طريقة الدفع المفضلة:'), findsOneWidget);
    expect(find.text('كاش للكابتن 💵'), findsOneWidget);
    expect(find.text('محفظة سِكّة 💳'), findsOneWidget);

    // 8. Communal Safety
    expect(find.text('رحلة آمنة وموثقة ضمن شبكة مجتمع سِكّة'), findsOneWidget);

    // 9. Persistent Bottom Action Sheet
    expect(find.text('المبلغ المطلوب'), findsOneWidget);
    expect(find.text('طلب حجز مقعد'), findsOneWidget);

    // 10. Interactive Seat Selection
    final seatFinder = find.byKey(const ValueKey('seat_0'));
    await tester.ensureVisible(seatFinder);
    await tester.tap(seatFinder);
    await tester.pumpAndSettle();

    // 11. Interactive Payment Toggle
    final walletFinder = find.text('محفظة سِكّة 💳');
    await tester.ensureVisible(walletFinder);
    await tester.tap(walletFinder);
    await tester.pumpAndSettle();

    // 12. Primary CTA Tap shows confirmation dialog
    await tester.tap(find.text('طلب حجز مقعد'));
    await tester.pumpAndSettle();

    expect(find.text('تم إرسال طلب الحجز بنجاح!'), findsOneWidget);
    expect(find.text('تم إرسال طلبك للكابتن كابتن سِكّة، وهيتم إشعارك فور تأكيد المقعد.'), findsOneWidget);
    expect(find.text('متابعة حالة الطلب والرد الفوري'), findsOneWidget);

    // Dismiss dialog
    await tester.tap(find.text('متابعة حالة الطلب والرد الفوري'));
    await tester.pumpAndSettle();
    expect(find.text('تم إرسال طلب الحجز بنجاح!'), findsNothing);
  });

  testWidgets('RideDetailsScreen displays seat-multiplied dynamic fare (30 * 2 = 60)', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(
        home: RideDetailsScreen(
          fare: 30,
          seats: 2,
          captainName: 'محمود ك.',
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Verify calculated total fare 60 EGP
    expect(find.text('٦٠'), findsWidgets);
    expect(find.text('(٣٠ ج.م × ٢ مقاعد)'), findsOneWidget);
    expect(find.text('(٢ مقاعد)'), findsOneWidget);
  });
}
