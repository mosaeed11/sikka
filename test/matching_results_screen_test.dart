import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sikka/features/rides/logic/matching_results_cubit.dart';
import 'package:sikka/features/rides/logic/matching_results_state.dart';
import 'package:sikka/features/rides/presentation/matching_results_screen.dart';

final List<MatchedRideItem> _testScreenRides = [
  const MatchedRideItem(
    id: 'ride_1',
    captainName: 'أحمد م.',
    rating: '4.9',
    tripsCount: '(120+ رحلة)',
    fare: 45,
    fareSubtitle: 'أفضل تطابق',
    departureTime: '٠٨:١٥ ص',
    etaText: 'يصل ٠٨:٥٠ ص',
    carModel: 'هيونداي إلنترا 2022',
    carPlate: 'أ ب ج ٥٤٣٢',
    pickupLocation: 'شارع ٩',
    remainingSeats: 2,
    remainingSeatsText: 'باقي كرسيين بس 💺💺',
    badgeText: 'الأقرب لسكتك وميعادك',
    savingsBadgeText: 'توفير ٦٠٪',
    actionText: 'انضم للرحلة مع أحمد',
    isFeatured: true,
  ),
  const MatchedRideItem(
    id: 'ride_2',
    captainName: 'محمود ك.',
    rating: '4.8',
    tripsCount: '(95 رحلة)',
    fare: 40,
    fareSubtitle: 'أوفر خيار',
    departureTime: '٠٨:٣٠ ص',
    etaText: 'يصل ٠٩:٠٥ ص',
    carModel: 'نيسان صني 2021',
    carPlate: 'س ص ع ٩٨٧٦',
    pickupLocation: 'ميدان فيكتوريا',
    remainingSeats: 1,
    remainingSeatsText: 'باقي كرسي واحد 💺',
    badgeText: 'أوفر تكلفة',
    savingsBadgeText: 'توفير ٦٥٪',
    actionText: 'انضم للرحلة مع محمود',
    isFeatured: false,
  ),
  const MatchedRideItem(
    id: 'ride_3',
    captainName: 'عمر س.',
    rating: '5.0',
    tripsCount: '(210 رحلة)',
    fare: 50,
    fareSubtitle: 'كابتن بلاتيني',
    departureTime: '٠٨:٤٥ ص',
    etaText: 'يصل ٠٩:٢٠ ص',
    carModel: 'تويوتا كورولا 2023',
    carPlate: 'د ف ق ١٣٥٧',
    pickupLocation: 'مترو ثكنات المعادي',
    remainingSeats: 3,
    remainingSeatsText: 'باقي ٣ كراسي 💺',
    badgeText: 'كابتن مميز',
    savingsBadgeText: 'توفير ٥٥٪',
    actionText: 'انضم للرحلة مع عمر',
    isFeatured: false,
  ),
];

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

  testWidgets('MatchingResultsScreen renders all UI elements accurately', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        home: MatchingResultsScreen(
          cubit: MatchingResultsCubit(initialRides: _testScreenRides),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Verify Title & Header
    expect(find.text('سِكك مطابقة'), findsOneWidget);

    // Verify Map snapshot
    expect(find.text('المسار: كوبري المنيب - الدائري الأوسطي'), findsOneWidget);
    expect(find.text('مباشر'), findsOneWidget);

    // Verify Matching Status Banner
    expect(find.text('لقينا حد في سِكّتك 🎉'), findsOneWidget);
    expect(find.text('أفضل ٣ رحلات متوافقة مع مسارك وموعدك بالدقيقة'), findsOneWidget);
    expect(find.text('المعادي (شارع ٩) ← التجمع الخامس (التسعين)'), findsOneWidget);

    // Verify Card 1 (Ahmed M.)
    expect(find.text('الأقرب لسكتك وميعادك'), findsOneWidget);
    expect(find.text('أحمد م.'), findsOneWidget);
    expect(find.text('توفير ٦٠٪'), findsOneWidget);
    expect(find.text('انضم للرحلة مع أحمد'), findsOneWidget);
    expect(find.text('باقي كرسيين بس 💺💺'), findsOneWidget);

    // Verify Card 2 (Mahmoud K.)
    expect(find.text('محمود ك.'), findsOneWidget);
    expect(find.text('انضم للرحلة مع محمود'), findsOneWidget);
    expect(find.text('باقي كرسي واحد 💺'), findsOneWidget);

    // Verify Card 3 (Omar S.)
    expect(find.text('عمر س.'), findsOneWidget);
    expect(find.text('انضم للرحلة مع عمر'), findsOneWidget);
    expect(find.text('باقي ٣ كراسي 💺'), findsOneWidget);

    // Verify Trust banner & Quick filter action
    expect(find.text('أمانك أولوية سِكّة دائماً'), findsOneWidget);
    expect(find.text('تعديل وقت التحرك أو نقطة الالتقاء'), findsOneWidget);

    // Test selecting a ride via action button
    final joinAhmedFinder = find.text('انضم للرحلة مع أحمد');
    await tester.ensureVisible(joinAhmedFinder);
    await tester.tap(joinAhmedFinder);
    await tester.pumpAndSettle();
  });
}
