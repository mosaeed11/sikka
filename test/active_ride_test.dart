import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sikka/features/rides/logic/active_ride_cubit.dart';
import 'package:sikka/features/rides/logic/active_ride_state.dart';
import 'package:sikka/features/rides/presentation/active_ride_screen.dart';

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

class _FakeHttpClientResponse implements HttpClientResponse {
  @override
  int get statusCode => 200;
  @override
  int get contentLength => _transparentPng.length;
  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream<List<int>>.value(_transparentPng).listen(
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

  group('ActiveRideCubit Unit Tests', () {
    test('initial state is waitingPickup', () {
      final cubit = ActiveRideCubit();
      expect(cubit.state.stage, ActiveRideStage.waitingPickup);
      expect(cubit.state.isSosActive, false);
      expect(cubit.state.isOffRoute, false);
      cubit.close();
    });

    test('confirmBoarded changes stage to inProgress', () {
      final cubit = ActiveRideCubit();
      cubit.confirmBoarded();
      expect(cubit.state.stage, ActiveRideStage.inProgress);
      cubit.close();
    });

    test('confirmArrival changes stage to arrived', () {
      final cubit = ActiveRideCubit();
      cubit.confirmBoarded();
      cubit.confirmArrival();
      expect(cubit.state.stage, ActiveRideStage.arrived);
      expect(cubit.state.distanceRemainingKm, 0.0);
      cubit.close();
    });

    test('toggleSos toggles emergency state', () {
      final cubit = ActiveRideCubit();
      cubit.toggleSos();
      expect(cubit.state.isSosActive, true);
      cubit.toggleSos();
      expect(cubit.state.isSosActive, false);
      cubit.close();
    });

    test('toggleRouteDeviation toggles route deviation', () {
      final cubit = ActiveRideCubit();
      cubit.toggleRouteDeviation();
      expect(cubit.state.isOffRoute, true);
      cubit.toggleRouteDeviation();
      expect(cubit.state.isOffRoute, false);
      cubit.close();
    });
  });

  group('ActiveRideScreen Widget Tests', () {
    testWidgets('renders active ride screen elements correctly', (tester) async {
      final cubit = ActiveRideCubit();

      await tester.pumpWidget(
        MaterialApp(
          home: ActiveRideScreen(cubit: cubit),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('رحلتك الحالية'), findsOneWidget);
      expect(find.text('تأكيد الركوب (أنا ركبت العربية)'), findsOneWidget);
      expect(find.text('طوارئ SOS'), findsOneWidget);
      expect(find.text('ركاب السِكّة المشتركون'), findsOneWidget);

      cubit.close();
    });
  });
}
