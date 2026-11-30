import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sikka/core/services/road_routing_service.dart';
import 'package:sikka/core/storage/app_preferences.dart';
import 'package:sikka/core/utils/egyptian_locations.dart';
import 'package:sikka/features/rides/logic/request_ride_cubit.dart';
import 'package:sikka/features/rides/logic/request_ride_state.dart';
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
  HttpClient createHttpClient(SecurityContext? context) => _FakeHttpClient();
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
  TestWidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = _MockHttpOverrides();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await AppPreferences.init();
  });

  group('RoadRoutingService Tests', () {
    final service = RoadRoutingService.instance;
    final maadi = const LatLng(29.9602, 31.2569);
    final tagamoa = const LatLng(30.0240, 31.4720);

    test('generateFallbackRoadRoute produces realistic road distance and multiple waypoints', () {
      final route = service.generateFallbackRoadRoute(maadi, tagamoa);

      expect(route.points.length, greaterThanOrEqualTo(5));
      expect(route.points.first, equals(maadi));
      expect(route.points.last, equals(tagamoa));

      final straightLineKm = EgyptianLocations.calculateDistanceKm(maadi, tagamoa);
      // Road distance must exceed straight line distance due to road network tortuosity
      expect(route.distanceKm, greaterThan(straightLineKm));
      expect(route.durationMinutes, greaterThan(10));
    });

    test('reverseGeocode handles known Egyptian areas and coordinate fallback gracefully', () async {
      final knownStreet = await service.reverseGeocode(maadi);
      expect(knownStreet, isNotEmpty);

      // Distant desert coordinates fallback to coordinates label
      final desertPoint = const LatLng(28.1234, 30.5678);
      final desertLabel = await service.reverseGeocode(desertPoint);
      expect(desertLabel, contains('28.123'));
      expect(desertLabel, contains('30.568'));
    });
  });

  group('RequestRideCubit Free Placement & Road Routing Tests', () {
    late RequestRideCubit cubit;

    setUp(() {
      cubit = RequestRideCubit();
    });

    tearDown(() {
      cubit.close();
    });

    test('initial state has road route points and calculates fare accurately', () {
      expect(cubit.state.effectiveRoutePoints.length, greaterThanOrEqualTo(2));
      expect(cubit.state.farePerSeat, greaterThan(0));
    });

    test('updatePinLocation updates pickup freely without corridor snapping override', () async {
      // User picks a custom street in Heliopolis
      final customStreet = const LatLng(30.0870, 31.3280);
      cubit.setPinTarget(PinTarget.pickup);
      cubit.updatePinLocation(customStreet);

      expect(cubit.state.pickupLat, equals(customStreet.latitude));
      expect(cubit.state.pickupLng, equals(customStreet.longitude));
      // Address must be based on custom street, not forced to a distant corridor
      expect(cubit.state.pickupPoint, equals(customStreet));
      expect(cubit.state.routePoints.first, equals(customStreet));
    });

    test('updatePinLocation updates dropoff freely and recalculates road fare', () async {
      // User picks a custom street in 6th October City
      final customDropoff = const LatLng(29.9720, 30.9420);
      cubit.setPinTarget(PinTarget.dropoff);
      cubit.updatePinLocation(customDropoff);

      expect(cubit.state.dropoffLat, equals(customDropoff.latitude));
      expect(cubit.state.dropoffLng, equals(customDropoff.longitude));
      expect(cubit.state.dropoffPoint, equals(customDropoff));
      expect(cubit.state.routePoints.last, equals(customDropoff));

      // Sikka pricing formula updates with positive fare
      expect(cubit.state.farePerSeat, greaterThan(20));
      expect(cubit.state.totalEstimatedFare, equals(cubit.state.farePerSeat * cubit.state.passengerCount));
    });

    test('swapLocations swaps exact coordinates and updates road route', () {
      final oldPickup = cubit.state.pickupPoint;
      final oldDropoff = cubit.state.dropoffPoint;

      cubit.swapLocations();

      expect(cubit.state.pickupPoint, equals(oldDropoff));
      expect(cubit.state.dropoffPoint, equals(oldPickup));
    });
  });

  group('RequestRideScreen Road Route & Free Markers Widget Tests', () {
    testWidgets('renders road route polyline and free pickup/dropoff markers', (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: RequestRideScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Verify meeting point and pickup header
      expect(find.text('نقطة مقابلة ذكية'), findsOneWidget);

      // Verify floating pin selector pills
      expect(find.text('📍 الانطلاق'), findsOneWidget);
      expect(find.text('🏁 الوصول'), findsOneWidget);

      // Tap on the destination pill
      await tester.tap(find.text('🏁 الوصول'));
      await tester.pumpAndSettle();

      // Verify season toggle
      expect(find.text('❄️'), findsOneWidget);
      await tester.tap(find.text('❄️'));
      await tester.pumpAndSettle();
      expect(find.text('☀️'), findsOneWidget);
    });
  });
}
