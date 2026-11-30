import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sikka/features/rides/presentation/home_screen.dart';

// 1x1 transparent PNG bytes for mock network tiles in test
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

  testWidgets('HomeScreen renders critical UI elements', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(
        home: HomeScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Verify greetings and header
    expect(find.text('صباح الخير يا أحمد 👋'), findsOneWidget);
    expect(find.text('مباشر بالقاهرة'), findsOneWidget);
    expect(find.text('كابتن'), findsOneWidget);

    // Verify search inputs & labels
    expect(find.text('موقع الانطلاق'), findsOneWidget);
    expect(find.text('المعادي — محطة المترو'), findsOneWidget);
    expect(find.text('رايح فين؟'), findsOneWidget);
    expect(find.text('دور على رحلة'), findsOneWidget);

    // Verify upcoming ride card (clean state without dummy data)
    expect(find.text('رحلتك القادمة'), findsOneWidget);

    // Verify previous rides section
    expect(find.text('سِكك سابقة'), findsOneWidget);
    expect(find.text('عرض السجل'), findsOneWidget);
    expect(find.text('لا توجد رحلات سابقة بعد • رحلاتك المكتملة هتظهر هنا تلقائياً'), findsOneWidget);

    // Verify value proposition card
    expect(find.text('سِكّة مش تاكسي!'), findsOneWidget);

    // Verify map section
    expect(find.text('رحلات نشطة في محيط المعادي'), findsOneWidget);
    expect(find.text('تحديث فوري'), findsOneWidget);

    // Verify bottom navigation (3 items: الرئيسية، رحلاتي، حسابي)
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('رحلاتي'), findsOneWidget);
    expect(find.text('حسابي'), findsOneWidget);

    // Verify top notification button
    expect(find.byIcon(Icons.notifications_none_rounded), findsOneWidget);

    // Test Cubit interaction: Tap on quick destination chip
    await tester.tap(find.text('الشيخ زايد'));
    await tester.pumpAndSettle();
    expect(find.text('الشيخ زايد'), findsWidgets);

    // Test Cubit interaction: Tap on bottom nav item 'رحلاتي'
    await tester.tap(find.text('رحلاتي'));
    await tester.pumpAndSettle();

    // Test tapping switch to captain role shows verification apology dialog
    await tester.tap(find.text('كابتن'));
    await tester.pumpAndSettle();
    expect(find.text('عذراً، لم يتم التحقق بعد'), findsOneWidget);
    expect(find.text('متابعة والتبديل لحساب الكابتن'), findsOneWidget);

    // Test tapping follow up / continue on verification dialog
    await tester.tap(find.text('متابعة والتبديل لحساب الكابتن'));
    await tester.pumpAndSettle();
    expect(find.text('عذراً، لم يتم التحقق بعد'), findsNothing);
  });
}
