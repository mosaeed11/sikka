import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../logic/matching_results_cubit.dart';
import '../logic/matching_results_state.dart';

/// Screen: 03 — Matching Results (لقينا حد في سِكّتك)
/// Figma node id: 21:2071
/// Uses MatchingResultsCubit for reactive BLoC/Cubit state management.
class MatchingResultsScreen extends StatelessWidget {
  final MatchingResultsCubit? cubit;
  final String? initialPickup;
  final String? initialDropoff;
  final int seats;

  const MatchingResultsScreen({
    super.key,
    this.cubit,
    this.initialPickup,
    this.initialDropoff,
    this.seats = 1,
  });

  @override
  Widget build(BuildContext context) {
    if (cubit != null) {
      return BlocProvider.value(
        value: cubit!,
        child: _MatchingResultsView(
          pickup: initialPickup,
          dropoff: initialDropoff,
        ),
      );
    }
    return BlocProvider(
      create: (_) => MatchingResultsCubit(
        pickupQuery: initialPickup,
        dropoffQuery: initialDropoff,
        seats: seats,
      ),
      child: _MatchingResultsView(
        pickup: initialPickup,
        dropoff: initialDropoff,
      ),
    );
  }
}

class _MatchingResultsView extends StatefulWidget {
  final String? pickup;
  final String? dropoff;

  const _MatchingResultsView({this.pickup, this.dropoff});

  @override
  State<_MatchingResultsView> createState() => _MatchingResultsViewState();
}

class _MatchingResultsViewState extends State<_MatchingResultsView> {
  // Route coordinates for the map snapshot preview
  static const LatLng _pickupPoint = LatLng(29.9602, 31.2569);
  static const LatLng _midRoutePoint = LatLng(29.9950, 31.3600);
  static const LatLng _destinationPoint = LatLng(30.0240, 31.4720);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MatchingResultsCubit, MatchingResultsState>(
      builder: (context, state) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: const Color(0xFFF8FAFC),
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  _buildTopHeader(context),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildRouteMapSnapshot(),
                          const SizedBox(height: 12),
                          _buildMatchingStatusBanner(),
                          const SizedBox(height: 16),
                          _buildBestMatchCard(),
                          const SizedBox(height: 16),
                          _buildSecondMatchCard(),
                          const SizedBox(height: 16),
                          _buildThirdMatchCard(),
                          const SizedBox(height: 20),
                          _buildTrustReassuranceBanner(),
                          const SizedBox(height: 12),
                          _buildQuickFilterActionPill(context),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// 1. Top Header (Back Button, Sikka Logo, Title, and Profile Avatar)
  Widget _buildTopHeader(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Right (RTL start): Back button + Logo + Title
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(9999),
                onTap: () {
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  }
                },
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF1F3FF),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded, // Back in RTL
                    color: Color(0xFF141B2B),
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Image.asset(
                'assets/images/sikka_logo.png',
                height: 30,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.brandIndigo,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'سِكّة',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'سِكك مطابقة',
                style: TextStyle(
                  color: Color(0xFF141B2B),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          // Left (RTL end): Profile Action Button
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: Color(0xFF3525CD),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person_rounded,
              color: Colors.white,
              size: 18,
            ),
          ),
        ],
      ),
    );
  }

  /// 2. Route Map Snapshot Preview (OpenStreetMap flutter_map with gradient & overlay)
  Widget _buildRouteMapSnapshot() {
    return Container(
      height: 112,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F3FF),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            // OpenStreetMap using FlutterMap
            FlutterMap(
              options: const MapOptions(
                initialCenter: LatLng(29.9880, 31.3650),
                initialZoom: 11.5,
                interactionOptions: InteractionOptions(
                  flags: InteractiveFlag.none,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.sikka.app',
                ),
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: [
                        _pickupPoint,
                        _midRoutePoint,
                        _destinationPoint,
                      ],
                      strokeWidth: 4.0,
                      color: const Color(0xFF3525CD),
                    ),
                  ],
                ),
              ],
            ),

            // Bottom Gradient Overlay for readability
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      const Color(0xFF293040).withValues(alpha: 0.85),
                      const Color(0xFF293040).withValues(alpha: 0.35),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            // Bottom Badges Overlay
            Positioned(
              left: 10,
              right: 10,
              bottom: 8,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Right: Route Name & Icon
                  Expanded(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(
                          Icons.alt_route_rounded,
                          color: Color(0xFFEDF0FF),
                          size: 14,
                        ),
                        SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            'المسار: كوبري المنيب - الدائري الأوسطي',
                            style: TextStyle(
                              color: Color(0xFFEDF0FF),
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Left: Live Status Pill
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Color(0xFF22C55E),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          'مباشر',
                          style: TextStyle(
                            color: Color(0xFF141B2B),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 3. Matching Status Header Banner ("لقينا حد في سِكّتك 🎉")
  Widget _buildMatchingStatusBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F3FF),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Decorative background accent blur circle
          Positioned(
            left: -20,
            bottom: -20,
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: const Color(0xFFE2DFFF).withValues(alpha: 0.4),
                shape: BoxShape.circle,
              ),
            ),
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title and Subtitle
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'لقينا حد في سِكّتك 🎉',
                          style: TextStyle(
                            color: Color(0xFF141B2B),
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'أفضل ٣ رحلات متوافقة مع مسارك وموعدك بالدقيقة',
                          style: TextStyle(
                            color: Color(0xFF464555),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Celebration / Ride Matching Icon Badge
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFF3525CD).withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.celebration_rounded,
                      color: Color(0xFF3525CD),
                      size: 20,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Active Route Micro-Chip
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(9999),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFF3525CD),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        (widget.pickup != null && widget.dropoff != null)
                            ? '${widget.pickup!.split('—').first.trim()} ← ${widget.dropoff!.split('—').first.trim()}'
                            : 'المعادي (شارع ٩) ← التجمع الخامس (التسعين)',
                        style: const TextStyle(
                          color: Color(0xFF141B2B),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4),
                      child: Text('•', style: TextStyle(color: Color(0xFF6B7280))),
                    ),
                    const Text(
                      'الآن',
                      style: TextStyle(
                        color: Color(0xFF3525CD),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 4. Card 1: Best Match (Highlighted - كابتن أحمد م.)
  Widget _buildBestMatchCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: const Color(0xFF4F46E5).withValues(alpha: 0.2),
          width: 1.5,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top Badges Strip (الأقرب لسكتك + Rating)
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              // Best Match Highlight Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE2DFFF),
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(
                      Icons.auto_awesome_rounded,
                      color: Color(0xFF3323CC),
                      size: 13,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'الأقرب لسكتك وميعادك',
                      style: TextStyle(
                        color: Color(0xFF3323CC),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              // Rating Pill
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EDFF),
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.star_rounded, color: Color(0xFFFACC15), size: 14),
                    SizedBox(width: 2),
                    Text(
                      '4.9',
                      style: TextStyle(
                        color: Color(0xFF141B2B),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 4),
                    Text(
                      '(120+ رحلة)',
                      style: TextStyle(
                        color: Color(0xFF6B7280),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Captain & Vehicle Info Stack with Price
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Right: Captain Avatar + Details
              Expanded(
                child: Row(
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: const BoxDecoration(
                            color: Color(0xFFE2DFFF),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.person,
                            size: 26,
                            color: Color(0xFF3525CD),
                          ),
                        ),
                        Positioned(
                          bottom: -2,
                          left: -2,
                          child: Container(
                            width: 16,
                            height: 16,
                            decoration: const BoxDecoration(
                              color: Color(0xFF22C55E),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Flexible(
                                child: Text(
                                  'أحمد م.',
                                  style: TextStyle(
                                    color: Color(0xFF141B2B),
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE1E8FD),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  'موثّق ✓',
                                  style: TextStyle(
                                    color: Color(0xFF464555),
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'نيسان صني ٢٠٢٢ (فضي) • أ ب ج ١٢٣٤',
                            style: TextStyle(
                              color: Color(0xFF6B7280),
                              fontSize: 11,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 12),

              // Left: Price Callout
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: const [
                      Text(
                        '٥٠ ',
                        style: TextStyle(
                          color: Color(0xFF3525CD),
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'ج.م',
                        style: TextStyle(
                          color: Color(0xFF3525CD),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const Text(
                    'توفير ٦٠٪',
                    style: TextStyle(
                      color: Color(0xFF22C55E),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Route Spine Detail
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F3FF),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                // Dots & spine line
                Column(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: Color(0xFF3525CD),
                        shape: BoxShape.circle,
                      ),
                    ),
                    Container(
                      width: 2,
                      height: 20,
                      color: const Color(0xFFC7C4D8).withValues(alpha: 0.6),
                    ),
                    Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: Color(0xFF293040),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Flexible(
                            child: Text(
                              'المعادي (محطة المترو)',
                              style: TextStyle(
                                color: Color(0xFF141B2B),
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            '٠٨:٣٠ ص',
                            style: TextStyle(
                              color: Color(0xFF3525CD),
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Flexible(
                            child: Text(
                              'التجمع الخامس (شارع التسعين)',
                              style: TextStyle(
                                color: Color(0xFF464555),
                                fontSize: 12,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            'خلال ١٠ دقايق',
                            style: TextStyle(
                              color: Color(0xFF6B7280),
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // Capacity & Features
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              // Urgency / Remaining seats
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.event_seat_rounded, size: 13, color: Color(0xFFF59E0B)),
                    SizedBox(width: 4),
                    Text(
                      'باقي كرسيين بس 💺💺',
                      style: TextStyle(
                        color: Color(0xFF141B2B),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              // Feature details
              Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.ac_unit_rounded, size: 13, color: Color(0xFF464555)),
                  SizedBox(width: 4),
                  Text(
                    'تكييف يعمل • ممنوع التدخين',
                    style: TextStyle(
                      color: Color(0xFF464555),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Primary CTA Button
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFF4F46E5),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF3525CD).withValues(alpha: 0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  context.read<MatchingResultsCubit>().selectRide('ride_1');
                  try {
                    context.push(AppRoutes.rideDetails);
                  } catch (_) {}
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.arrow_back_rounded, color: Colors.white, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'انضم للرحلة مع أحمد',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 5. Card 2: Match 2 (محمود ك.)
  Widget _buildSecondMatchCard() {
    return _buildStandardRideCard(
      rideId: 'ride_2',
      captainName: 'محمود ك.',
      carInfo: 'كيا سيراتو ٢٠٢٠ (أسود) • س ص ع ٤٥٦',
      rating: '4.85',
      ridesCount: '٨٤ رحلة',
      price: '٥٥',
      priceSubtitle: 'سعر ثابت',
      seatsRemaining: 'باقي كرسي واحد 💺',
      seatsBadgeColor: const Color(0xFFFFDAD6),
      seatsTextColor: const Color(0xFF93000A),
      departureTime: '٠٨:٤٠ ص',
      pickupLocation: 'جراند مول المعادي',
      etaText: 'خلال ٢٠ دقيقة',
      actionText: 'انضم للرحلة مع محمود',
    );
  }

  /// 6. Card 3: Match 3 (عمر س.)
  Widget _buildThirdMatchCard() {
    return _buildStandardRideCard(
      rideId: 'ride_3',
      captainName: 'عمر س.',
      carInfo: 'رينو ميجان ٢٠٢١ (أبيض) • د هـ و ٧٨٩',
      rating: '4.7',
      ridesCount: '٥٢ رحلة',
      price: '٤٥',
      priceSubtitle: 'أوفر سعر',
      seatsRemaining: 'باقي ٣ كراسي 💺',
      seatsBadgeColor: const Color(0xFFE9EDFF),
      seatsTextColor: const Color(0xFF464555),
      departureTime: '٠٨:٥٠ ص',
      pickupLocation: 'ميدان فيكتوريا',
      etaText: 'خلال ٣٠ دقيقة',
      actionText: 'انضم للرحلة مع عمر',
    );
  }

  Widget _buildStandardRideCard({
    required String rideId,
    required String captainName,
    required String carInfo,
    required String rating,
    required String ridesCount,
    required String price,
    required String priceSubtitle,
    required String seatsRemaining,
    required Color seatsBadgeColor,
    required Color seatsTextColor,
    required String departureTime,
    required String pickupLocation,
    required String etaText,
    required String actionText,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Badges Strip
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              // Remaining Seats Pill
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: seatsBadgeColor,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Text(
                  seatsRemaining,
                  style: TextStyle(
                    color: seatsTextColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              // Rating Pill
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EDFF),
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star_rounded, color: Color(0xFFFACC15), size: 14),
                    const SizedBox(width: 2),
                    Text(
                      rating,
                      style: const TextStyle(
                        color: Color(0xFF141B2B),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '($ridesCount)',
                      style: const TextStyle(
                        color: Color(0xFF6B7280),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Captain & Vehicle Info with Price
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Captain Info
              Expanded(
                child: Row(
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: const BoxDecoration(
                            color: Color(0xFFE2DFFF),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.person,
                            size: 26,
                            color: Color(0xFF3525CD),
                          ),
                        ),
                        Positioned(
                          bottom: -2,
                          left: -2,
                          child: Container(
                            width: 16,
                            height: 16,
                            decoration: const BoxDecoration(
                              color: Color(0xFF22C55E),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  captainName,
                                  style: const TextStyle(
                                    color: Color(0xFF141B2B),
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE1E8FD),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  'موثّق ✓',
                                  style: TextStyle(
                                    color: Color(0xFF464555),
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            carInfo,
                            style: const TextStyle(
                              color: Color(0xFF6B7280),
                              fontSize: 11,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 12),

              // Price
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '$price ',
                        style: const TextStyle(
                          color: Color(0xFF141B2B),
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text(
                        'ج.م',
                        style: TextStyle(
                          color: Color(0xFF141B2B),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    priceSubtitle,
                    style: TextStyle(
                      color: priceSubtitle == 'أوفر سعر' ? const Color(0xFF22C55E) : const Color(0xFF6B7280),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Route Timetable Mini Box
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F3FF),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const Icon(
                        Icons.access_time_filled_rounded,
                        size: 14,
                        color: Color(0xFF3525CD),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'التحرك: $departureTime ($pickupLocation)',
                          style: const TextStyle(
                            color: Color(0xFF141B2B),
                            fontSize: 12,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  etaText,
                  style: const TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Action Button
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFF3525CD),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  context.read<MatchingResultsCubit>().selectRide(rideId);
                  try {
                    context.push(AppRoutes.rideDetails);
                  } catch (_) {}
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      actionText,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 7. Trust Reassurance Banner ("أمانك أولوية سِكّة دائماً")
  Widget _buildTrustReassuranceBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE9EDFF),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFF22C55E).withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.shield_rounded,
              color: Color(0xFF22C55E),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'أمانك أولوية سِكّة دائماً',
                  style: TextStyle(
                    color: Color(0xFF141B2B),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'كباتن سِكّة موثقين بالبطاقة ورخصة القيادة وفحص المركبة لضمان أمانك. رحلتك متابعة ومؤمنة على مدار الطريق.',
                  style: TextStyle(
                    color: Color(0xFF464555),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 8. Quick Filter Action Pill (تعديل وقت التحرك أو نقطة الالتقاء)
  Widget _buildQuickFilterActionPill(BuildContext context) {
    return Center(
      child: InkWell(
        borderRadius: BorderRadius.circular(9999),
        onTap: () {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(9999),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 4,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(
                Icons.tune_rounded,
                size: 14,
                color: Color(0xFF464555),
              ),
              SizedBox(width: 6),
              Flexible(
                child: Text(
                  'تعديل وقت التحرك أو نقطة الالتقاء',
                  style: TextStyle(
                    color: Color(0xFF464555),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
