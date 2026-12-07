import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/router/app_router.dart';
import '../../../core/services/road_routing_service.dart';
import '../../bookings/logic/request_state.dart';
import '../logic/ride_details_cubit.dart';
import '../logic/ride_details_state.dart';

/// Screen: 04 — Ride Details (تفاصيل الرحلة)
/// Figma node id: 21:1449
/// Uses RideDetailsCubit for reactive BLoC/Cubit state management.
class RideDetailsScreen extends StatelessWidget {
  final RideDetailsCubit? cubit;
  final String? rideId;
  final String? captainName;
  final int? fare;
  final int? seats;
  final String? pickup;
  final String? dropoff;

  const RideDetailsScreen({
    super.key,
    this.cubit,
    this.rideId,
    this.captainName,
    this.fare,
    this.seats,
    this.pickup,
    this.dropoff,
  });

  @override
  Widget build(BuildContext context) {
    if (cubit != null) {
      return BlocProvider.value(
        value: cubit!,
        child: const _RideDetailsView(),
      );
    }
    return BlocProvider(
      create: (_) => RideDetailsCubit(
        initialRideId: rideId,
        initialCaptainName: captainName,
        initialFare: fare,
        initialSeatsCount: seats,
        initialPickup: pickup,
        initialDropoff: dropoff,
      ),
      child: const _RideDetailsView(),
    );
  }
}

class _RideDetailsView extends StatefulWidget {
  const _RideDetailsView();

  @override
  State<_RideDetailsView> createState() => _RideDetailsViewState();
}

class _RideDetailsViewState extends State<_RideDetailsView> {
  static String _formatArabicDigits(String input) {
    const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return input.split('').map((char) {
      final index = int.tryParse(char);
      return index != null ? arabicDigits[index] : char;
    }).join('');
  }

  // Coordinates for the route preview between Maadi and New Cairo
  static const LatLng _pickupPoint = LatLng(29.9602, 31.2569);
  static const LatLng _dropoffPoint = LatLng(30.0240, 31.4720);

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RideDetailsCubit, RideDetailsState>(
      listener: (context, state) {
        if (state.isBookingSubmitted) {
          _showBookingConfirmationDialog(context);
        }
      },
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
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // 1. Dynamic Mini Route Map Snippet
                          _buildDynamicMiniRouteMap(),
                          const SizedBox(height: 16),

                          // 2. Route Journey Card
                          _buildRouteJourneyCard(),
                          const SizedBox(height: 16),

                          // 3. Route Deviation System Showcase Banner
                          _buildRouteDeviationBanner(),
                          const SizedBox(height: 16),

                          // 4. Verified Captain Card
                          _buildVerifiedCaptainCard(context),
                          const SizedBox(height: 16),

                          // 5. Vehicle Information & Seat Availability
                          _buildVehicleInfoCard(context, state),
                          const SizedBox(height: 16),

                          // 6. Cost Sharing & Payment Selection
                          _buildCostSharingCard(context, state),
                          const SizedBox(height: 16),

                          // 7. Communal Safety Notice
                          _buildCommunalSafetyNotice(),
                          const SizedBox(height: 100), // padding for persistent bottom action sheet
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            bottomSheet: _buildPersistentBottomActionSheet(context, state),
          ),
        );
      },
    );
  }

  /// 1. Top Header with Back Button, Sikka Logo, Title, and Profile Avatar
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
          Flexible(
            child: Row(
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
                    child: const Center(
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        color: Color(0xFF141B2B),
                        size: 20,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Image.asset(
                  'assets/images/sikka_logo.png',
                  height: 30,
                  width: 80,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.directions_car_rounded, color: Color(0xFF3525CD), size: 22),
                      SizedBox(width: 4),
                      Text(
                        'سِكّة',
                        style: TextStyle(
                          color: Color(0xFF3525CD),
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Flexible(
                  child: Text(
                    'Ride Details',
                    style: TextStyle(
                      color: Color(0xFF141B2B),
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Left (RTL end): Profile Avatar Circle
          InkWell(
            borderRadius: BorderRadius.circular(9999),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('الملف الشخصي'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
            child: Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: Color(0xFF3525CD),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Icon(
                  Icons.person_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 2. Dynamic Mini Route Map Snippet (Height 176, OpenStreetMap via flutter_map)
  Widget _buildDynamicMiniRouteMap() {
    return Container(
      height: 176,
      decoration: BoxDecoration(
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
            // OpenStreetMap implementation
            FlutterMap(
              options: const MapOptions(
                initialCenter: LatLng(29.9920, 31.3645),
                initialZoom: 11.2,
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
                      points: RoadRoutingService.instance
                          .generateFallbackRoadRoute(_pickupPoint, _dropoffPoint)
                          .points,
                      strokeWidth: 4.5,
                      color: const Color(0xFF4F46E5),
                    ),
                  ],
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _pickupPoint,
                      width: 32,
                      height: 32,
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF3525CD),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2.5),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.trip_origin_rounded,
                          color: Colors.white,
                          size: 14,
                        ),
                      ),
                    ),
                    Marker(
                      point: _dropoffPoint,
                      width: 32,
                      height: 32,
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF293040),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2.5),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.location_on_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // Gradient shadow overlay at the bottom
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.0, 0.5, 1.0],
                    colors: [
                      const Color(0xFF293040).withValues(alpha: 0.0),
                      const Color(0xFF293040).withValues(alpha: 0.2),
                      const Color(0xFF293040).withValues(alpha: 0.8),
                    ],
                  ),
                ),
              ),
            ),

            // Overlaid Floating Route Indicator (Top-Right in RTL)
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(9999),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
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
                        color: Color(0xFF22C55E),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'مسار سريع ومباشر',
                      style: TextStyle(
                        color: Color(0xFF141B2B),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Map Bar: Duration & Distance
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  // Distance Pill (Indigo)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4F46E5).withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'مسافة ٢٢ كم',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  // Duration text with clock icon
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.access_time_rounded, color: Colors.white, size: 15),
                      SizedBox(width: 6),
                      Text(
                        'المدة المتوقعة: ٣٥ دقيقة',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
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
    );
  }

  /// 3. Route Journey Card with Spine Timeline
  Widget _buildRouteJourneyCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header banner: رحلة اليوم، الأحد + نفس السِكّة
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: const BoxDecoration(
              color: Color(0xFFF1F3FF),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(
                      Icons.calendar_today_rounded,
                      color: Color(0xFF3525CD),
                      size: 15,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'رحلة اليوم، الأحد',
                      style: TextStyle(
                        color: Color(0xFF141B2B),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9EDFF),
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  child: const Text(
                    'نفس السِكّة',
                    style: TextStyle(
                      color: Color(0xFF3525CD),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Spine Timeline with Waypoints
          Padding(
            padding: const EdgeInsets.all(16),
            child: Stack(
              children: [
                // Connecting vertical line
                Positioned(
                  top: 14,
                  bottom: 14,
                  right: 11,
                  child: Container(
                    width: 2,
                    decoration: BoxDecoration(
                      color: const Color(0xFFC7C4D8).withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Point 1: Pickup Point
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Circle Indicator
                        Container(
                          width: 24,
                          height: 24,
                          decoration: const BoxDecoration(
                            color: Color(0xFFE2DFFF),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: Color(0xFF3525CD),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Details
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: const [
                                  Flexible(
                                    child: Text(
                                      'نقطة الركوب',
                                      style: TextStyle(
                                        color: Color(0xFF6B7280),
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Text(
                                    '٠٨:٣٠ ص',
                                    style: TextStyle(
                                      color: Color(0xFF3525CD),
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'محطة مترو المعادي',
                                style: TextStyle(
                                  color: Color(0xFF141B2B),
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'شارع ٩ الرئيسي، أمام البوابة',
                                style: TextStyle(
                                  color: Color(0xFF6B7280),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // Transit Waypoint Corridor Pill
                    Padding(
                      padding: const EdgeInsets.only(right: 32),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE1E8FD),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: const [
                            Icon(
                              Icons.route_rounded,
                              color: Color(0xFF464555),
                              size: 16,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'مسار الرحلة: الطريق الدائري ← محور المشير',
                                style: TextStyle(
                                  color: Color(0xFF464555),
                                  fontSize: 12,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Point 2: Drop-off Point
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Circle Indicator
                        Container(
                          width: 24,
                          height: 24,
                          decoration: const BoxDecoration(
                            color: Color(0xFF293040),
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.location_on_rounded,
                              color: Colors.white,
                              size: 13,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Details
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Flexible(
                                    child: Text(
                                      'نقطة النزول',
                                      style: TextStyle(
                                        color: Color(0xFF6B7280),
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: const [
                                      Text(
                                        '٠٩:٠٥ ص ',
                                        style: TextStyle(
                                          color: Color(0xFF141B2B),
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        '(متوقع)',
                                        style: TextStyle(
                                          color: Color(0xFF6B7280),
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'كونكورد بلازا',
                                style: TextStyle(
                                  color: Color(0xFF141B2B),
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'شارع التسعين الجنوبي، التجمع الخامس',
                                style: TextStyle(
                                  color: Color(0xFF6B7280),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 4. Route Deviation System Showcase Banner (Yellow/Amber container)
  Widget _buildRouteDeviationBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE083).withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFFFE083).withValues(alpha: 0.6),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Deviation Warning Icon Circle
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: Color(0xFFFFE083),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(
                Icons.alt_route_rounded,
                color: Color(0xFF231B00),
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Texts
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text(
                      'ملاحظة المسار (انحراف ١.٢ كم)',
                      style: TextStyle(
                        color: Color(0xFF4E3E00),
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE083),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'مسموح به',
                        style: TextStyle(
                          color: Color(0xFF231B00),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'نقطة نزولك أبعد شوية عن سِكّة الكابتن الأساسية، تم إبلاغ الكابتن والموافقة تلقائيًا بدون أي تكلفة إضافية.',
                  style: TextStyle(
                    color: Color(0xFF464555),
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 5. Verified Captain Card (Avatar, Rating, Message Captain Button, Trust Tags)
  Widget _buildVerifiedCaptainCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              // Captain Avatar
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/passenger_avatar.png',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: const Color(0xFF3525CD),
                          child: const Icon(
                            Icons.person_rounded,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: const Color(0xFF3525CD),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 11,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(width: 12),

              // Captain Info: Name & Rating
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        BlocBuilder<RideDetailsCubit, RideDetailsState>(
                          buildWhen: (prev, curr) => prev.captainName != curr.captainName,
                          builder: (context, state) => Text(
                            state.captainName,
                            style: const TextStyle(
                              color: Color(0xFF141B2B),
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.verified_rounded,
                          color: Color(0xFF3525CD),
                          size: 16,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE9EDFF),
                            borderRadius: BorderRadius.circular(9999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(
                                Icons.star_rounded,
                                color: Color(0xFFF59E0B),
                                size: 14,
                              ),
                              SizedBox(width: 4),
                              Text(
                                '4.9',
                                style: TextStyle(
                                  color: Color(0xFF141B2B),
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Text(
                          '(١٤٢ رحلة مكتملة)',
                          style: TextStyle(
                            color: Color(0xFF6B7280),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Message Captain Button
              InkWell(
                borderRadius: BorderRadius.circular(9999),
                onTap: () {
                  final captName = context.read<RideDetailsCubit>().state.captainName;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('فتح محادثة مع الكابتن $captName...'),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE9EDFF),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.chat_bubble_outline_rounded,
                      color: Color(0xFF3525CD),
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Trust Tags Row
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: const [
              _TrustTagChip(label: '🚭 رحلة غير مدخنين'),
              _TrustTagChip(label: '🛡️ عضو موثّق من سنتين'),
              _TrustTagChip(label: '⏱️ ملتزم بالمواعيد'),
            ],
          ),
        ],
      ),
    );
  }

  /// 6. Vehicle Information Card & Interactive Seat Selection
  Widget _buildVehicleInfoCard(BuildContext context, RideDetailsState state) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header: بيانات السيارة والمقاعد + متبقي كرسيين فقط
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(
                      Icons.directions_car_rounded,
                      color: Color(0xFF141B2B),
                      size: 18,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'بيانات السيارة والمقاعد',
                      style: TextStyle(
                        color: Color(0xFF141B2B),
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF59E0B),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'متبقي كرسيين فقط',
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

          const SizedBox(height: 12),

          // Vehicle Details Box
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F3FF),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                BlocBuilder<RideDetailsCubit, RideDetailsState>(
                  builder: (context, detailsState) {
                    final carTitle = detailsState.carModel.isNotEmpty
                        ? '${detailsState.carModel}${detailsState.carColor.isNotEmpty ? ' (${detailsState.carColor})' : ''}'
                        : 'سيارة الكابتن المعتمدة';
                    final plateLabel = detailsState.carPlate.isNotEmpty
                        ? 'لوحات: ${detailsState.carPlate}'
                        : 'بيانات اللوحة متاحة بعد تأكيد الحجز';
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          carTitle,
                          style: const TextStyle(
                            color: Color(0xFF141B2B),
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          plateLabel,
                          style: const TextStyle(
                            color: Color(0xFF6B7280),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    );
                  },
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'مكيفة ❄️',
                    style: TextStyle(
                      color: Color(0xFF141B2B),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Seat Availability Module with Interactive Selector
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              const Text(
                'توزيع المقاعد:',
                style: TextStyle(
                  color: Color(0xFF6B7280),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              // 4 visual seats
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Seat 0: Available seat
                  _buildInteractiveSeat(
                    context,
                    state,
                    index: 0,
                    isBooked: false,
                    label: '١',
                  ),
                  const SizedBox(width: 8),

                  // Seat 1: Selected (Your seat by default)
                  _buildInteractiveSeat(
                    context,
                    state,
                    index: 1,
                    isBooked: false,
                    label: '٢',
                  ),
                  const SizedBox(width: 8),

                  // Seat 2: Booked
                  _buildInteractiveSeat(
                    context,
                    state,
                    index: 2,
                    isBooked: true,
                    label: '٣',
                  ),
                  const SizedBox(width: 8),

                  // Seat 3: Booked
                  _buildInteractiveSeat(
                    context,
                    state,
                    index: 3,
                    isBooked: true,
                    label: '٤',
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Seats Legend
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _buildSeatLegendItem(
                color: const Color(0xFF4F46E5),
                label: 'مقعدك',
              ),
              const SizedBox(width: 12),
              _buildSeatLegendItem(
                color: const Color(0xFFE9EDFF),
                borderColor: const Color(0xFFC7C4D8),
                label: 'متاح',
              ),
              const SizedBox(width: 12),
              _buildSeatLegendItem(
                color: const Color(0xFFDCE2F7),
                label: 'محجوز',
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Interactive Seat Widget
  Widget _buildInteractiveSeat(
    BuildContext context,
    RideDetailsState state, {
    required int index,
    required bool isBooked,
    required String label,
  }) {
    final bool isSelected = state.selectedSeatIndex == index;

    Color backgroundColor;
    Color iconColor;
    IconData iconData;

    if (isBooked) {
      backgroundColor = const Color(0xFFDCE2F7);
      iconColor = const Color(0xFF6B7280);
      iconData = Icons.person_off_rounded;
    } else if (isSelected) {
      backgroundColor = const Color(0xFF4F46E5);
      iconColor = Colors.white;
      iconData = Icons.check_rounded;
    } else {
      backgroundColor = const Color(0xFFE9EDFF);
      iconColor = const Color(0xFF3525CD);
      iconData = Icons.event_seat_rounded;
    }

    return InkWell(
      key: ValueKey('seat_$index'),
      borderRadius: BorderRadius.circular(8),
      onTap: isBooked
          ? () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('هذا المقعد محجوز لراكب آخر'),
                  duration: Duration(seconds: 1),
                ),
              );
            }
          : () {
              context.read<RideDetailsCubit>().selectSeat(index);
            },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(8),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF4F46E5).withValues(alpha: 0.3),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Icon(
            iconData,
            color: iconColor,
            size: 16,
          ),
        ),
      ),
    );
  }

  /// Seat Legend Item Helper
  Widget _buildSeatLegendItem({
    required Color color,
    Color? borderColor,
    required String label,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
            border: borderColor != null ? Border.all(color: borderColor, width: 1) : null,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF6B7280),
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  /// 7. Cost Sharing & Payment Selection Card
  Widget _buildCostSharingCard(BuildContext context, RideDetailsState state) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Total Cost Row
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'إجمالي المشاركة',
                    style: TextStyle(
                      color: Color(0xFF6B7280),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        _formatArabicDigits(state.totalFare.toString()),
                        style: const TextStyle(
                          color: Color(0xFF141B2B),
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        'ج.م',
                        style: TextStyle(
                          color: Color(0xFF141B2B),
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  if (state.seatsCount > 1) ...[
                    const SizedBox(height: 2),
                    Text(
                      '(${_formatArabicDigits(state.fare.toString())} ج.م × ${_formatArabicDigits(state.seatsCount.toString())} مقاعد)',
                      style: const TextStyle(
                        color: Color(0xFF6B7280),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
              // Savings Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF22C55E).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: const Text(
                  'وفرت ٦٠٪ عن التاكسي',
                  style: TextStyle(
                    color: Color(0xFF22C55E),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Payment Method Selector
          const Text(
            'طريقة الدفع المفضلة:',
            style: TextStyle(
              color: Color(0xFF6B7280),
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),

          Row(
            children: [
              // Cash to Captain Button
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    context
                        .read<RideDetailsCubit>()
                        .selectPaymentMethod(PaymentMethod.cash);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: state.paymentMethod == PaymentMethod.cash
                          ? const Color(0xFF293040)
                          : const Color(0xFFF1F3FF),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: state.paymentMethod == PaymentMethod.cash
                          ? [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.15),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.payments_rounded,
                              color: state.paymentMethod == PaymentMethod.cash
                                  ? Colors.white
                                  : const Color(0xFF464555),
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'كاش للكابتن 💵',
                              style: TextStyle(
                                color: state.paymentMethod == PaymentMethod.cash
                                    ? Colors.white
                                    : const Color(0xFF464555),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 8),

              // Sikka Wallet Button
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    context
                        .read<RideDetailsCubit>()
                        .selectPaymentMethod(PaymentMethod.wallet);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: state.paymentMethod == PaymentMethod.wallet
                          ? const Color(0xFF3525CD)
                          : const Color(0xFFF1F3FF),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: state.paymentMethod == PaymentMethod.wallet
                          ? [
                              BoxShadow(
                                color: const Color(0xFF3525CD).withValues(alpha: 0.25),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.account_balance_wallet_rounded,
                              color: state.paymentMethod == PaymentMethod.wallet
                                  ? Colors.white
                                  : const Color(0xFF464555),
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'محفظة سِكّة 💳',
                              style: TextStyle(
                                color: state.paymentMethod == PaymentMethod.wallet
                                    ? Colors.white
                                    : const Color(0xFF464555),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Transparency Notice
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F3FF),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Icon(
                  Icons.receipt_long_rounded,
                  color: Color(0xFF3525CD),
                  size: 18,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'السعر شامل نصيبك في تكلفة البنزين وكارتة الطريق، بدون أي رسوم خفية.',
                    style: TextStyle(
                      color: Color(0xFF464555),
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 8. Communal Safety Notice
  Widget _buildCommunalSafetyNotice() {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(
            Icons.verified_user_rounded,
            color: Color(0xFF6B7280),
            size: 14,
          ),
          SizedBox(width: 6),
          Text(
            'رحلة آمنة وموثقة ضمن شبكة مجتمع سِكّة',
            style: TextStyle(
              color: Color(0xFF6B7280),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  /// 9. Persistent Bottom Action Sheet with Price and CTA "طلب حجز مقعد"
  Widget _buildPersistentBottomActionSheet(
    BuildContext context,
    RideDetailsState state,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF111827).withValues(alpha: 0.12),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // Amount Summary
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'المبلغ المطلوب',
                  style: TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      _formatArabicDigits(state.totalFare.toString()),
                      style: const TextStyle(
                        color: Color(0xFF141B2B),
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 3),
                    const Text(
                      'ج.م',
                      style: TextStyle(
                        color: Color(0xFF141B2B),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      state.seatsCount == 1
                          ? '/ مقعد واحد'
                          : '(${_formatArabicDigits(state.seatsCount.toString())} مقاعد)',
                      style: const TextStyle(
                        color: Color(0xFF6B7280),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(width: 16),

            // Primary Booking CTA
            Expanded(
              child: Container(
                height: 50,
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
                    key: const ValueKey('request_booking_cta_btn'),
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      context.read<RideDetailsCubit>().submitBooking();
                    },
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(
                                Icons.check_circle_outline_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'طلب حجز مقعد',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Booking Confirmation Modal Dialog
  void _showBookingConfirmationDialog(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 48,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  width: 60,
                  height: 60,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE2DFFF),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.check_circle_rounded,
                      color: Color(0xFF3525CD),
                      size: 36,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'تم إرسال طلب الحجز بنجاح!',
                  style: TextStyle(
                    color: Color(0xFF141B2B),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Builder(
                  builder: (ctx) {
                    final captName = context.read<RideDetailsCubit>().state.captainName;
                    return Text(
                      'تم إرسال طلبك للكابتن $captName، وهيتم إشعارك فور تأكيد المقعد.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF6B7280),
                        fontSize: 14,
                        height: 1.4,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    key: const ValueKey('confirm_booking_done_btn'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4F46E5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      final state = context.read<RideDetailsCubit>().state;
                      Navigator.of(dialogContext).pop();
                      try {
                        context.push(
                          AppRoutes.bookingConfirmation,
                          extra: RequestState(
                            requestId: state.lastRequestId,
                            rideId: state.rideId,
                            captainName: state.captainName,
                            captainRating: state.captainRating,
                            carModel: state.carModel,
                            carPlate: state.carPlate,
                            seatsBooked: state.seatsCount,
                            totalFare: state.totalFare.toDouble(),
                            pickupTitle: state.pickupLocation,
                            dropoffTitle: state.dropoffLocation,
                            paymentMethod: state.paymentMethod == PaymentMethod.cash ? 'cash' : 'wallet',
                          ),
                        );
                      } catch (_) {}
                    },
                    child: const Text(
                      'متابعة حالة الطلب والرد الفوري',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    ).whenComplete(() {
      if (context.mounted) {
        context.read<RideDetailsCubit>().resetBookingStatus();
      }
    });
  }
}

/// Trust Tag Chip Helper Widget
class _TrustTagChip extends StatelessWidget {
  final String label;

  const _TrustTagChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F3FF),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF464555),
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
