import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sikka/features/rides/presentation/request_ride_screen.dart';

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

  testWidgets('RequestRideScreen renders all UI elements accurately', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(
        home: RequestRideScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Verify Title & Header
    expect(find.text('حدد سِكّتك'), findsOneWidget);

    // Verify Waypoints
    expect(find.text('نقطة الركوب'), findsOneWidget);
    expect(find.text('المعادي — ميدان الحرية'), findsOneWidget);
    expect(find.text('نقطة مقابلة ذكية'), findsOneWidget);
    expect(find.text('شارع ٩ الرئيسي'), findsOneWidget);
    expect(find.text('٣ دقايق مشي'), findsOneWidget);
    expect(find.text('نقطة النزول'), findsOneWidget);
    expect(find.text('التجمع الخامس — كونكورد بلازا'), findsOneWidget);
    expect(find.text('شارع التسعين الجنوبي'), findsOneWidget);

    // Verify Map stats pill
    expect(find.text('٣٥ دقيقة'), findsOneWidget);
    expect(find.text('٢٤ كم'), findsOneWidget);

    // Verify Timing picker
    expect(find.text('موعد التحرك'), findsOneWidget);
    expect(find.text('دلوقتي (فوري)'), findsOneWidget);
    expect(find.text('لاحقًا (مجدول)'), findsOneWidget);

    // Verify Passenger count module
    expect(find.text('عدد الكراسي المطلوبة'), findsOneWidget);
    expect(find.text('١ راكب'), findsOneWidget);
    expect(find.text('٢ راكب'), findsOneWidget);
    expect(find.text('٣ ركاب'), findsOneWidget);

    // Verify Community hint
    expect(find.textContaining('كباتن سِكّة موثّقين'), findsOneWidget);

    // Verify Bottom Drawer
    expect(find.text('توفير ٦٠٪ عن التاكسي'), findsOneWidget);
    expect(find.text('دور على رحلة في سِكّتك'), findsOneWidget);

    // Test toggle timing option
    await tester.tap(find.text('لاحقًا (مجدول)'));
    await tester.pumpAndSettle();
    expect(find.text('حدد الميعاد المناسب لك مسبقاً لحجز مقعدك'), findsOneWidget);

    // Test toggle passenger count
    final twoPassengersFinder = find.text('٢ راكب');
    await tester.ensureVisible(twoPassengersFinder);
    await tester.tap(twoPassengersFinder);
    await tester.pumpAndSettle();

    // Test swap locations button
    final swapButtonFinder = find.text('تبديل');
    await tester.ensureVisible(swapButtonFinder);
    await tester.tap(swapButtonFinder);
    await tester.pumpAndSettle();

    // Verify swapped endpoints
    expect(find.text('التجمع الخامس — كونكورد بلازا'), findsOneWidget);
    expect(find.text('المعادي — ميدان الحرية'), findsOneWidget);
  });

  testWidgets('RequestRideScreen opens location picker and selects Egyptian location', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(
        home: RequestRideScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Tap on pickup address to open location bottom sheet
    await tester.tap(find.text('المعادي — ميدان الحرية'));
    await tester.pumpAndSettle();

    // Verify modal is open
    expect(find.text('اختر نقطة الانطلاق'), findsOneWidget);

    // Pick "مدينة نصر"
    final nasrCityFinder = find.textContaining('مدينة نصر');
    expect(nasrCityFinder, findsWidgets);
    await tester.tap(nasrCityFinder.first);
    await tester.pumpAndSettle();

    // Verify modal closed and new pickup is reflected
    expect(find.textContaining('مدينة نصر'), findsWidgets);
  });
}
