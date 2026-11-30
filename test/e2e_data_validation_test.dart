import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sikka/core/utils/validators.dart';
import 'package:sikka/features/auth/data/user_model.dart';
import 'package:sikka/features/auth/logic/auth_cubit.dart';
import 'package:sikka/features/auth/logic/register_ui_cubit.dart';
import 'package:sikka/features/auth/logic/register_ui_state.dart';
import 'package:sikka/features/profile/logic/profile_cubit.dart';
import 'package:sikka/features/profile/presentation/profile_screen.dart';
import 'package:sikka/features/rides/data/rides_repo.dart';
import 'package:sikka/features/rides/logic/create_ride_cubit.dart';
import 'package:sikka/features/rides/logic/matching_results_cubit.dart';
import 'package:sikka/features/rides/logic/request_ride_cubit.dart';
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

  setUp(() {
    AuthCubit.resetSession();
    RidesRepo.resetDynamicRegistry();
  });

  tearDown(() {
    AuthCubit.resetSession();
    RidesRepo.resetDynamicRegistry();
  });

  group('1. Full Comprehensive Validators Tests', () {
    test('Egyptian mobile phone validation handles all prefixes and formats', () {
      // Valid Vodafone (010), Etisalat (011), Orange (012), WE (015)
      expect(Validators.isValidEgyptianPhone('01012345678'), true);
      expect(Validators.isValidEgyptianPhone('01112345678'), true);
      expect(Validators.isValidEgyptianPhone('01212345678'), true);
      expect(Validators.isValidEgyptianPhone('01512345678'), true);

      // Valid with country code
      expect(Validators.isValidEgyptianPhone('+201012345678'), true);
      expect(Validators.isValidEgyptianPhone('201012345678'), true);
      expect(Validators.isValidEgyptianPhone('00201012345678'), true);

      // Valid with Arabic-Indic numerals
      expect(Validators.isValidEgyptianPhone('٠١٠١٢٣٤٥٦٧٨'), true);

      // Invalid phones
      expect(Validators.isValidEgyptianPhone('01312345678'), false); // 013 is landline (Banha)
      expect(Validators.isValidEgyptianPhone('0101234567'), false); // 9 digits
      expect(Validators.isValidEgyptianPhone('010123456789'), false); // 12 digits
      expect(Validators.isValidEgyptianPhone(''), false);
      expect(Validators.isValidEgyptianPhone(null), false);
    });

    test('Full name validation requires at least first and family name', () {
      expect(Validators.isValidFullName('أحمد'), false); // 1 word
      expect(Validators.isValidFullName('أحمد علي'), true); // 2 words
      expect(Validators.isValidFullName('سارة أحمد محمود'), true); // 3 words
      expect(Validators.isValidFullName(''), false);
      expect(Validators.isValidFullName(null), false);
    });

    test('Route endpoints validation prevents identical pickup and dropoff', () {
      expect(Validators.areEndpointsDifferent('المعادي', 'المعادي'), false);
      expect(Validators.areEndpointsDifferent('المعادي', 'التجمع الخامس'), true);
      expect(Validators.areEndpointsDifferent('', ''), false);
      expect(Validators.areEndpointsDifferent(null, null), false);
    });

    test('Seat count and fare amount validation', () {
      expect(Validators.isValidSeatCount(0), false);
      expect(Validators.isValidSeatCount(1), true);
      expect(Validators.isValidSeatCount(3), true);
      expect(Validators.isValidSeatCount(4), true);
      expect(Validators.isValidSeatCount(5), false);

      expect(Validators.isValidFare(0), false);
      expect(Validators.isValidFare(-10), false);
      expect(Validators.isValidFare(50), true);
    });
  });

  group('2. User Registration and Dynamic Profile Binding Flow', () {
    test('Registering user saves to active session and updates ProfileCubit dynamically', () async {
      final regCubit = RegisterUiCubit(initialRole: SikkaUserRole.passenger);

      regCubit.fullNameChanged('سارة أحمد محمود');
      regCubit.phoneChanged('01098765432');
      regCubit.passwordChanged('Secret123!');
      regCubit.confirmPasswordChanged('Secret123!');
      regCubit.toggleTerms(true);

      await regCubit.submitRegister();
      expect(regCubit.state.isSuccess, true);

      // Verify AuthCubit static session
      expect(AuthCubit.currentUserSession, isNotNull);
      expect(AuthCubit.currentUserSession!.fullName, 'سارة أحمد محمود');
      expect(AuthCubit.currentUserSession!.phone, '01098765432');

      // Verify ProfileCubit dynamically initializes with the registered user
      final profileCubit = ProfileCubit();
      expect(profileCubit.state.user.fullName, 'سارة أحمد محمود');
      expect(profileCubit.state.user.phone, '01098765432');

      // Update name through ProfileCubit
      await profileCubit.updateFullName('سارة علي');
      expect(profileCubit.state.user.fullName, 'سارة علي');
      expect(AuthCubit.currentUserSession!.fullName, 'سارة علي');

      regCubit.close();
      profileCubit.close();
    });

    testWidgets('ProfileScreen dynamically displays registered user and phone', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.resetPhysicalSize);

      // Set logged in session
      AuthCubit.currentUserSession = const UserModel(
        id: 'usr_sarah',
        fullName: 'سارة أحمد',
        phone: '01098765432',
        role: 'passenger',
        rating: 4.95,
        totalRides: 12,
      );

      final profileCubit = ProfileCubit();

      await tester.pumpWidget(
        MaterialApp(
          home: ProfileScreen(cubit: profileCubit),
        ),
      );
      await tester.pumpAndSettle();

      // Verify real dynamic user name
      expect(find.text('سارة أحمد'), findsNWidgets(2));

      // Verify dynamic initials avatar ('س')
      expect(find.text('س'), findsWidgets);

      // Verify dynamic phone number in Arabic-Indic numerals
      expect(find.text('٠١٠٩٨٧٦٥٤٣٢'), findsOneWidget);

      profileCubit.close();
    });
  });

  group('3. Captain Dynamic Ride Creation and Passenger Live Search Flow', () {
    test('Captain creates dynamic ride and passenger discovers it at top of matches', () async {
      final repo = RidesRepo();

      // Captain publishes ride from Sheikh Zayed to New Cairo
      final createCubit = CreateRideCubit(ridesRepo: repo);
      createCubit.setPickupLocation('الشيخ زايد — هايبر وان');
      createCubit.setDropoffLocation('التجمع الخامس — شارع التسعين');
      createCubit.setSeatFare(65);

      final createdRide = await createCubit.publishRide(
        captainId: 'cpt_hassan',
        pickupTitle: 'الشيخ زايد — هايبر وان',
        dropoffTitle: 'التجمع الخامس — شارع التسعين',
      );

      expect(createdRide.pickupTitle, 'الشيخ زايد — هايبر وان');
      expect(createdRide.dropoffTitle, 'التجمع الخامس — شارع التسعين');
      expect(createCubit.state.isRidePublished, true);

      // Passenger searches live matching rides
      final matchCubit = MatchingResultsCubit(
        ridesRepo: repo,
        pickupQuery: 'الشيخ زايد',
        dropoffQuery: 'التجمع الخامس',
      );

      // Allow async search to complete
      await pumpEventQueue();

      expect(matchCubit.state.rides.isNotEmpty, true);
      final topRide = matchCubit.state.rides.first;
      expect(topRide.pickupLocation, 'الشيخ زايد — هايبر وان');
      expect(topRide.fare, 65);

      createCubit.close();
      matchCubit.close();
    });

    test('CreateRideCubit throws when endpoints are identical', () async {
      final createCubit = CreateRideCubit();
      createCubit.setPickupLocation('المعادي');
      createCubit.setDropoffLocation('المعادي');

      expect(
        () async => await createCubit.publishRide(),
        throwsA(isA<ArgumentError>()),
      );

      createCubit.close();
    });
  });

  group('4. Interactive Map Markers & Route Recalculation Tests', () {
    test('RequestRideCubit recalculates distance, time, fare and moves markers dynamically', () {
      final cubit = RequestRideCubit();

      // Initial state
      expect(cubit.state.pickupAddress, 'المعادي — ميدان الحرية');
      expect(cubit.state.dropoffAddress, 'التجمع الخامس — كونكورد بلازا');

      // Change pickup to Nasr City
      cubit.updatePickupAddress('مدينة نصر — عباس العقاد وسيتي ستارز');
      expect(cubit.state.pickupAddress, 'مدينة نصر — عباس العقاد وسيتي ستارز');
      expect(cubit.state.pickupLat, 30.0600);
      expect(cubit.state.pickupLng, 31.3400);

      // Swap locations
      cubit.swapLocations();
      expect(cubit.state.pickupAddress, 'التجمع الخامس — كونكورد بلازا');
      expect(cubit.state.dropoffAddress, 'مدينة نصر — عباس العقاد وسيتي ستارز');

      cubit.close();
    });

    testWidgets('RequestRideScreen reflects dynamic markers on OpenStreetMap', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.resetPhysicalSize);

      final cubit = RequestRideCubit();

      await tester.pumpWidget(
        MaterialApp(
          home: RequestRideScreen(cubit: cubit),
        ),
      );
      await tester.pumpAndSettle();

      // Change destination to Dokki
      cubit.updateDropoffAddress('الدقي والمهندسين — شارع جامعة الدول');
      await tester.pumpAndSettle();

      // Verify Dokki label is present in waypoints and markers
      expect(find.textContaining('الدقي'), findsWidgets);

      cubit.close();
    });
  });
}
