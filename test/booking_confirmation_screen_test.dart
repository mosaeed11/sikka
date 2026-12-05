import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sikka/features/bookings/logic/request_state.dart';
import 'package:sikka/features/bookings/presentation/booking_confirmation_screen.dart';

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

  tearDownAll(() {
    HttpOverrides.global = null;
  });

  group('BookingConfirmationScreen Tests', () {
    testWidgets('renders all critical UI elements accurately in pending state', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.resetPhysicalSize);

      const pendingFixture = RequestState(
        status: RequestBookingStatus.pending,
        secondsRemaining: 10,
        captainName: 'كابتن سِكّة',
        carModel: 'هيونداي إلنترا 2022',
        carPlate: 'أ ب ج ٥٤٣٢',
        seatsBooked: 1,
        totalFare: 45.0,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: BookingConfirmationScreen(initialRequest: pendingFixture),
        ),
      );
      await tester.pumpAndSettle();

      // Top title
      expect(find.text('حالة طلب الحجز'), findsOneWidget);

      // Hero timer and status message
      expect(find.text('طلبك وصل للكابتن، في انتظار تأكيده...'), findsOneWidget);
      expect(find.text('ثوانٍ'), findsOneWidget);

      // Captain Card details
      expect(find.text('كابتن سِكّة'), findsOneWidget);
      expect(find.textContaining('هيونداي إلنترا'), findsOneWidget);
      expect(find.text('أ ب ج ٥٤٣٢'), findsOneWidget);

      // Trip details
      expect(find.text('تفاصيل الرحلة والمسار'), findsOneWidget);
      expect(find.text('المقاعد المطلوبة: 1'), findsOneWidget);
      expect(find.text('إجمالي الأجرة: 45 ج.م'), findsOneWidget);

      // Cancel button
      expect(find.text('إلغاء طلب الحجز'), findsOneWidget);
    });

    testWidgets('renders accepted state accurately with confirmation badge', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.resetPhysicalSize);

      const acceptedState = RequestState(
        status: RequestBookingStatus.accepted,
        secondsRemaining: 0,
        captainName: 'أحمد محمود',
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: BookingConfirmationScreen(initialRequest: acceptedState),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('تم تأكيد حجزك بنجاح! 🎉'), findsOneWidget);
      expect(find.text('متابعة الرحلة الحالية الآن'), findsOneWidget);
      expect(find.text('العودة للرئيسية'), findsOneWidget);
    });

    testWidgets('renders expired state accurately with retry action', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.resetPhysicalSize);

      const expiredState = RequestState(
        status: RequestBookingStatus.expired,
        secondsRemaining: 0,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: BookingConfirmationScreen(initialRequest: expiredState),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('انتهت مهلة الـ ١٠ ثوانٍ دون رد'), findsOneWidget);
      expect(find.text('دور على رحلة تانية في سكتك'), findsOneWidget);
    });
  });
}
