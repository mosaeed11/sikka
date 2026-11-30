import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart' hide Path;
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/egyptian_locations.dart';
import '../../../core/utils/sikka_pricing_calculator.dart';
import '../logic/request_ride_cubit.dart';
import '../logic/request_ride_state.dart';

/// Screen: 02 — Request Ride (حدد سِكّتك)
/// Figma node id: 21:1667
/// Uses RequestRideCubit for reactive BLoC/Cubit state management.
class RequestRideScreen extends StatelessWidget {
  final RequestRideCubit? cubit;
  final String? initialPickup;
  final String? initialDropoff;

  const RequestRideScreen({
    super.key,
    this.cubit,
    this.initialPickup,
    this.initialDropoff,
  });

  @override
  Widget build(BuildContext context) {
    if (cubit != null) {
      return BlocProvider.value(
        value: cubit!,
        child: const _RequestRideView(),
      );
    }
    return BlocProvider(
      create: (_) => RequestRideCubit(
        initialPickup: initialPickup,
        initialDropoff: initialDropoff,
      ),
      child: const _RequestRideView(),
    );
  }
}

class _RequestRideView extends StatefulWidget {
  const _RequestRideView();

  @override
  State<_RequestRideView> createState() => _RequestRideViewState();
}

class _RequestRideViewState extends State<_RequestRideView> {
  // Map Controller
  final MapController _mapController = MapController();

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RequestRideCubit, RequestRideState>(
      listener: (context, state) {
        try {
          _mapController.move(
            LatLng(
              (state.pickupLat + state.dropoffLat) / 2,
              (state.pickupLng + state.dropoffLng) / 2,
            ),
            11.2,
          );
        } catch (_) {}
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
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildRouteWaypointsCard(state),
                          const SizedBox(height: 16),
                          _buildMapPreviewCard(state),
                          const SizedBox(height: 16),
                          _buildTimingPickerCard(context, state),
                          const SizedBox(height: 12),
                          _buildPassengersCountCard(context, state),
                          const SizedBox(height: 12),
                          _buildCommunityHintBanner(),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: _buildStickyBottomDrawer(context, state),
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
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F3FF),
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
                'حدد سِكّتك',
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

  /// 2. Route Waypoints Elevation Card (Pickup, Smart Meeting Point, and Destination)
  Widget _buildRouteWaypointsCard(RequestRideState state) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Waypoint 1: Pick-up Location
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Blue Dot + Spine
              Column(
                children: [
                  Container(
                    width: 16,
                    height: 16,
                    decoration: const BoxDecoration(
                      color: Color(0xFF3525CD),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                  Container(
                    width: 2,
                    height: 38,
                    color: const Color(0xFFE1E8FD),
                  ),
                ],
              ),
              const SizedBox(width: 12),

              // Pickup Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'نقطة الركوب',
                      style: TextStyle(
                        color: Color(0xFF6B7280),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    InkWell(
                      onTap: () => _showLocationPicker(context, isDropoff: false),
                      borderRadius: BorderRadius.circular(8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              state.pickupAddress,
                              style: const TextStyle(
                                color: Color(0xFF141B2B),
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          // Edit button
                          Container(
                            width: 30,
                            height: 30,
                            decoration: const BoxDecoration(
                              color: Color(0xFFE9EDFF),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.edit_location_alt_rounded,
                              color: Color(0xFF3525CD),
                              size: 16,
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

          // Smart Meeting Point Banner (نقطة مقابلة ذكية)
          Padding(
            padding: const EdgeInsets.only(right: 28, bottom: 8),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFE2DFFF).withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF3525CD),
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(
                              Icons.auto_awesome_rounded,
                              color: Colors.white,
                              size: 11,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'نقطة مقابلة ذكية',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        state.meetingPointAddress,
                        style: const TextStyle(
                          color: Color(0xFF3525CD),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(
                            Icons.directions_walk_rounded,
                            color: Color(0xFF6B7280),
                            size: 14,
                          ),
                          SizedBox(width: 2),
                          Text(
                            '٣ دقايق مشي',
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
                  const SizedBox(height: 6),
                  Text(
                    state.walkingAdvice,
                    style: const TextStyle(
                      color: Color(0xFF464555),
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Swap Locations Interactive Action
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                onTap: () => context.read<RequestRideCubit>().swapLocations(),
                borderRadius: BorderRadius.circular(99),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.swap_vert_rounded, color: Color(0xFF3525CD), size: 15),
                      SizedBox(width: 4),
                      Text(
                        'تبديل',
                        style: TextStyle(
                          color: Color(0xFF3525CD),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Waypoint 2: Destination Drop-off
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Dark Destination Pin
              Container(
                width: 16,
                height: 16,
                decoration: const BoxDecoration(
                  color: Color(0xFF141B2B),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(
                    Icons.location_on_rounded,
                    color: Colors.white,
                    size: 10,
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Destination Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'نقطة النزول',
                      style: TextStyle(
                        color: Color(0xFF6B7280),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    InkWell(
                      onTap: () => _showLocationPicker(context, isDropoff: true),
                      borderRadius: BorderRadius.circular(8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              state.dropoffAddress,
                              style: const TextStyle(
                                color: Color(0xFF141B2B),
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          // Edit button
                          Container(
                            width: 30,
                            height: 30,
                            decoration: const BoxDecoration(
                              color: Color(0xFFE9EDFF),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.edit_location_alt_rounded,
                              color: Color(0xFF3525CD),
                              size: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'شارع التسعين الجنوبي',
                      style: TextStyle(
                        color: Color(0xFF6B7280),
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

  /// 3. Map Preview Card with Live Path and Nodes (OpenStreetMap flutter_map)
  Widget _buildMapPreviewCard(RequestRideState state) {
    final centerPoint = LatLng(
      (state.pickupLat + state.dropoffLat) / 2,
      (state.pickupLng + state.dropoffLng) / 2,
    );

    return Container(
      height: 210,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F3FF),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            // OpenStreetMap using FlutterMap
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: centerPoint,
                initialZoom: 11.2,
                onTap: (tapPosition, point) {
                  context.read<RequestRideCubit>().updatePinLocation(point);
                },
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.drag | InteractiveFlag.pinchZoom,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.sikka.app',
                ),

                // Dynamic Road Route Polyline along real streets
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: state.effectiveRoutePoints,
                      strokeWidth: 4.5,
                      color: const Color(0xFF3525CD),
                    ),
                  ],
                ),

                // Map Markers (Free Pickup and Destination Pins with needle precision)
                MarkerLayer(
                  markers: [
                    // Origin Marker (Free Pickup Location)
                    Marker(
                      point: state.pickupPoint,
                      width: 90,
                      height: 62,
                      alignment: Alignment.topCenter,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(9999),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.15),
                                  blurRadius: 3,
                                ),
                              ],
                            ),
                            child: Text(
                              state.pickupAddress.split('—').first.trim(),
                              style: const TextStyle(
                                color: Color(0xFF141B2B),
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              color: const Color(0xFF3525CD),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.25),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.person_pin_circle_rounded,
                              color: Colors.white,
                              size: 15,
                            ),
                          ),
                          ClipPath(
                            clipper: const _PinNeedleClipper(),
                            child: Container(
                              width: 8,
                              height: 6,
                              color: const Color(0xFF3525CD),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Destination Marker (Free Dropoff Location)
                    Marker(
                      point: state.dropoffPoint,
                      width: 90,
                      height: 62,
                      alignment: Alignment.topCenter,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(9999),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.15),
                                  blurRadius: 3,
                                ),
                              ],
                            ),
                            child: Text(
                              state.dropoffAddress.split('—').first.trim(),
                              style: const TextStyle(
                                color: Color(0xFF141B2B),
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              color: const Color(0xFFDC2626),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.25),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.flag_rounded,
                              color: Colors.white,
                              size: 14,
                            ),
                          ),
                          ClipPath(
                            clipper: const _PinNeedleClipper(),
                            child: Container(
                              width: 8,
                              height: 6,
                              color: const Color(0xFFDC2626),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // Top Floating Route Stats Pill (Duration + Distance)
            Positioned(
              top: 10,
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
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.access_time_filled_rounded,
                      color: Color(0xFF6B7280),
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      state.estimatedDuration,
                      style: const TextStyle(
                        color: Color(0xFF6B7280),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6),
                      child: Text(
                        '•',
                        style: TextStyle(color: Color(0xFF6B7280)),
                      ),
                    ),
                    const Icon(
                      Icons.route_rounded,
                      color: Color(0xFF3525CD),
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      state.estimatedDistance,
                      style: const TextStyle(
                        color: Color(0xFF3525CD),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Floating Recenter / Locate Button
            Positioned(
              bottom: 12,
              left: 12,
              child: InkWell(
                borderRadius: BorderRadius.circular(9999),
                onTap: () {
                  _mapController.move(centerPoint, 11.2);
                },
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.my_location_rounded,
                    color: Color(0xFF3525CD),
                    size: 18,
                  ),
                ),
              ),
            ),

            // Top Left Floating Pin Target Selector & Season Switcher
            Positioned(
              top: 10,
              left: 10,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(9999),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(9999),
                      onTap: () => context.read<RequestRideCubit>().setPinTarget(PinTarget.pickup),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: state.activePinTarget.isPickup ? const Color(0xFF3525CD) : Colors.transparent,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Text(
                          '📍 الانطلاق',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: state.activePinTarget.isPickup ? Colors.white : const Color(0xFF141B2B),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 2),
                    InkWell(
                      borderRadius: BorderRadius.circular(9999),
                      onTap: () => context.read<RequestRideCubit>().setPinTarget(PinTarget.dropoff),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: state.activePinTarget.isDropoff ? const Color(0xFF141B2B) : Colors.transparent,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Text(
                          '🏁 الوصول',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: state.activePinTarget.isDropoff ? Colors.white : const Color(0xFF141B2B),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    InkWell(
                      borderRadius: BorderRadius.circular(9999),
                      onTap: () => context.read<RequestRideCubit>().toggleSeason(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Text(
                          state.isSummerSeason ? '☀️' : '❄️',
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Center Pin Placement Helper
            Positioned(
              bottom: 10,
              right: 50,
              left: 50,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(9999),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    '📌 انقر على الخريطة لتحديد دبوس ${state.activePinTarget.labelArabic}',
                    style: const TextStyle(
                      color: Color(0xFF3525CD),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 4. Timing Segmented Picker Card (دلوقتي vs لاحقًا)
  Widget _buildTimingPickerCard(BuildContext context, RequestRideState state) {
    final bool isInstant = state.isInstant;

    return Container(
      padding: const EdgeInsets.all(12),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'موعد التحرك',
                style: TextStyle(
                  color: Color(0xFF6B7280),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: Color(0xFF22C55E),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'رحلات نشطة الآن',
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

          const SizedBox(height: 10),

          // Segmented Tabs
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFFE9EDFF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                // Option 1: دلوقتي (فوري)
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () {
                      context.read<RequestRideCubit>().setTimingMode(isInstant: true);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: isInstant ? Colors.white : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: isInstant
                            ? [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.06),
                                  blurRadius: 4,
                                  offset: const Offset(0, 1),
                                ),
                              ]
                            : null,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.bolt_rounded,
                              color: isInstant ? const Color(0xFF3525CD) : const Color(0xFF6B7280),
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'دلوقتي (فوري)',
                              style: TextStyle(
                                color: isInstant ? const Color(0xFF3525CD) : const Color(0xFF6B7280),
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

                const SizedBox(width: 4),

                // Option 2: لاحقًا (مجدول)
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () {
                      context.read<RequestRideCubit>().setTimingMode(isInstant: false);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: !isInstant ? Colors.white : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: !isInstant
                            ? [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.06),
                                  blurRadius: 4,
                                  offset: const Offset(0, 1),
                                ),
                              ]
                            : null,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.schedule_rounded,
                              color: !isInstant ? const Color(0xFF3525CD) : const Color(0xFF6B7280),
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'لاحقًا (مجدول)',
                              style: TextStyle(
                                color: !isInstant ? const Color(0xFF3525CD) : const Color(0xFF6B7280),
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
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Subtitle Explanation
          Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 13,
                color: Color(0xFF6B7280),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  isInstant
                      ? 'الرحلات المنطلقة خلال الـ ٣٠ دقيقة القادمة'
                      : 'حدد الميعاد المناسب لك مسبقاً لحجز مقعدك',
                  style: const TextStyle(
                    color: Color(0xFF464555),
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 5. Passengers Count Module (عدد الكراسي المطلوبة)
  Widget _buildPassengersCountCard(BuildContext context, RequestRideState state) {
    return Container(
      padding: const EdgeInsets.all(12),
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Right: Seat Icon + Label
          Expanded(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE2DFFF),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.airline_seat_recline_normal_rounded,
                    color: Color(0xFF3525CD),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'عدد الكراسي المطلوبة',
                        style: TextStyle(
                          color: Color(0xFF141B2B),
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 2),
                      Text(
                        'مساحتك في رحلة الكابتن',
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
          const SizedBox(width: 8),

          // Left: Pills for 1, 2, 3 Passengers
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildPassengerPill(context, count: 3, label: '٣ ركاب', isSelected: state.passengerCount == 3),
              const SizedBox(width: 6),
              _buildPassengerPill(context, count: 2, label: '٢ راكب', isSelected: state.passengerCount == 2),
              const SizedBox(width: 6),
              _buildPassengerPill(context, count: 1, label: '١ راكب', isSelected: state.passengerCount == 1),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPassengerPill(
    BuildContext context, {
    required int count,
    required String label,
    required bool isSelected,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(9999),
      onTap: () {
        context.read<RequestRideCubit>().setPassengerCount(count);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF3525CD) : const Color(0xFFE9EDFF),
          borderRadius: BorderRadius.circular(9999),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF3525CD).withValues(alpha: 0.3),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF141B2B),
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  /// 6. Community Shared Route Hint Banner
  Widget _buildCommunityHintBanner() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFE1E8FD).withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 2,
                ),
              ],
            ),
            child: const Icon(
              Icons.verified_user_rounded,
              color: Color(0xFF3525CD),
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'كباتن سِكّة موثّقين ببطاقة الرقم القومي ورخصة القيادة السارية ومراجعة المجتمع.',
              style: TextStyle(
                color: Color(0xFF464555),
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 7. Sticky Bottom Drawer & Main Match Action CTA
  Widget _buildStickyBottomDrawer(BuildContext context, RequestRideState state) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.98),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Route Summary & Savings Info
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Route
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        state.pickupAddress.split('—').first.trim(),
                        style: const TextStyle(
                          color: Color(0xFF141B2B),
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4),
                      child: Icon(
                        Icons.arrow_back_rounded, // Directional in RTL
                        size: 14,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                    Flexible(
                      child: Text(
                        state.dropoffAddress.split('—').first.trim(),
                        style: const TextStyle(
                          color: Color(0xFF141B2B),
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Savings Badge
              Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(
                    Icons.savings_rounded,
                    color: Color(0xFF22C55E),
                    size: 14,
                  ),
                  SizedBox(width: 4),
                  Text(
                    'توفير ٦٠٪ عن التاكسي',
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

          const SizedBox(height: 8),

          // Fare & Pricing Breakdown Action Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${_formatArabicDigits(state.totalEstimatedFare.toString())} ج.م',
                      style: const TextStyle(
                        color: Color(0xFF3525CD),
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        state.passengerCount == 1
                            ? '/ مقعد واحد ${state.isSummerSeason ? "(صيف ☀️)" : "(شتاء ❄️)"}'
                            : '(${_formatArabicDigits(state.farePerSeat.toString())} ج.م × ${_formatArabicDigits(state.passengerCount.toString())} مقاعد)',
                        style: const TextStyle(
                          color: Color(0xFF6B7280),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () => _showPricingBreakdownModal(context, state),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.calculate_outlined, color: Color(0xFF3525CD), size: 14),
                      SizedBox(width: 4),
                      Text(
                        'تفاصيل الحسبة ℹ️',
                        style: TextStyle(
                          color: Color(0xFF3525CD),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Primary CTA Button
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFF3525CD),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF3525CD).withValues(alpha: 0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  context.push(
                    AppRoutes.matchingResults,
                    extra: {
                      'pickup': state.pickupAddress,
                      'dropoff': state.dropoffAddress,
                      'seats': state.passengerCount,
                    },
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(
                      Icons.search_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'دور على رحلة في سِكّتك',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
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

  void _showLocationPicker(BuildContext context, {required bool isDropoff}) {
    final cubit = context.read<RequestRideCubit>();
    String searchQuery = '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (bottomSheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filteredLocations = EgyptianLocations.searchLocations(searchQuery);

            return Directionality(
              textDirection: TextDirection.rtl,
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(bottomSheetContext).viewInsets.bottom,
                  top: 16,
                  left: 16,
                  right: 16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 48,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Icon(
                          isDropoff ? Icons.flag_rounded : Icons.person_pin_circle_rounded,
                          color: const Color(0xFF3525CD),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            isDropoff ? 'اختر نقطة الوصول' : 'اختر نقطة الانطلاق',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF141B2B),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      onChanged: (val) {
                        setModalState(() {
                          searchQuery = val;
                        });
                      },
                      decoration: InputDecoration(
                        hintText: 'ابحث في أي محافظة أو شارع بمصر...',
                        prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF6B7280)),
                        filled: true,
                        fillColor: const Color(0xFFF1F5F9),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(bottomSheetContext).size.height * 0.45,
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: filteredLocations.length + (searchQuery.trim().isNotEmpty ? 1 : 0),
                        separatorBuilder: (context, index) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          if (searchQuery.trim().isNotEmpty && index == 0) {
                            final queryText = searchQuery.trim();
                            final resolved = EgyptianLocations.resolveLocation(queryText, isDropoff: isDropoff);
                            return ListTile(
                              leading: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: isDropoff ? const Color(0xFFFFF7ED) : const Color(0xFFE9EDFF),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  isDropoff ? Icons.flag_rounded : Icons.person_pin_circle_rounded,
                                  color: isDropoff ? const Color(0xFFEA580C) : const Color(0xFF3525CD),
                                  size: 20,
                                ),
                              ),
                              title: Text(
                                'تحديد: "$queryText" في مصر',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: isDropoff ? const Color(0xFFEA580C) : const Color(0xFF3525CD),
                                ),
                              ),
                              subtitle: const Text(
                                'نقطة مخصصة في أي مكان بمصر',
                                style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                              ),
                              onTap: () {
                                if (isDropoff) {
                                  cubit.updateDropoffAddress(queryText, resolved.lat, resolved.lng);
                                } else {
                                  cubit.updatePickupAddress(queryText, resolved.lat, resolved.lng);
                                }
                                Navigator.pop(bottomSheetContext);
                              },
                            );
                          }

                          final actualIndex = searchQuery.trim().isNotEmpty ? index - 1 : index;
                          final loc = filteredLocations[actualIndex];
                          return ListTile(
                            leading: Container(
                              width: 36,
                              height: 36,
                              decoration: const BoxDecoration(
                                color: Color(0xFFE9EDFF),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.location_on_outlined,
                                color: Color(0xFF3525CD),
                                size: 20,
                              ),
                            ),
                            title: Text(
                              loc.title,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF141B2B),
                              ),
                            ),
                            subtitle: Text(
                              '${loc.area} • ${loc.governorate}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                            onTap: () {
                              if (isDropoff) {
                                cubit.updateDropoffAddress(loc.title, loc.lat, loc.lng);
                              } else {
                                cubit.updatePickupAddress(loc.title, loc.lat, loc.lng);
                              }
                              Navigator.pop(bottomSheetContext);
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _formatArabicDigits(String input) {
    const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return input.split('').map((char) {
      final index = int.tryParse(char);
      return index != null ? arabicDigits[index] : char;
    }).join('');
  }

  void _showPricingBreakdownModal(BuildContext context, RequestRideState state) {
    final breakdown = state.fareBreakdown ?? SikkaPricingCalculator.calculateBreakdown(
      distanceKm: 24,
      season: state.isSummerSeason ? SikkaSeason.summer : SikkaSeason.winter,
      passengerCount: state.passengerCount,
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    '🚗 تفاصيل الحسبة الاقتصادية العادلة لسِكّة',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF141B2B),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  children: [
                    _buildBreakdownRow('سعر بنزين 92 الرسمي', '22.25 جنيه / لتر'),
                    _buildBreakdownRow('معدل استهلاك السيارة', '12 كم / لتر'),
                    _buildBreakdownRow('تكلفة البنزين الفعلي / كم', '${breakdown.fuelCostPerKm} ج/كم'),
                    _buildBreakdownRow('تكلفة الصيانة والإهلاك / كم', '0.70 ج/كم'),
                    _buildBreakdownRow('إجمالي تكلفة السيارة / كم', '${breakdown.totalCarCostPerKm} ج/كم'),
                    _buildBreakdownRow('حافز / ربح الكابتن (+20%)', '+${breakdown.driverIncentiveTrip} ج.م'),
                    _buildBreakdownRow('الموسم والتكييف', state.isSummerSeason ? '☀️ صيف (+10% وقود تكييف)' : '❄️ شتاء (بدون تكييف)'),
                    _buildBreakdownRow('التقسيم على سعة السيارة', '3 ركاب في السيارة (${breakdown.costPerPassengerBeforeCommission} ج/كرسي)'),
                    _buildBreakdownRow('عمولة المنصة التطويرية (10%)', '${breakdown.platformCommission} ج.م'),
                    const Divider(height: 16),
                    _buildBreakdownRow('سعر المقعد الواحد', '${state.farePerSeat} جنيه', isBold: true),
                    if (state.passengerCount > 1) ...[
                      _buildBreakdownRow('عدد المقاعد المحجوزة', '${state.passengerCount} مقاعد'),
                      _buildBreakdownRow('إجمالي الحساب المطلوب', '${state.totalEstimatedFare} جنيه (${state.farePerSeat} × ${state.passengerCount})', isBold: true, highlight: true),
                    ] else ...[
                      _buildBreakdownRow('إجمالي الحساب المطلوب', '${state.totalEstimatedFare} جنيه (مقعد واحد)', isBold: true, highlight: true),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                '• 90% من إجمالي المبلغ يذهب مباشرة للكابتن لتغطية البنزين والصيانة وربح الرحلة.\n• 10% فقط عمولة المنصة لتشغيل وتطوير سِكّة.',
                style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: Color(0xFF6B7280), height: 1.5),
              ),
              const SizedBox(height: 14),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBreakdownRow(String label, String value, {bool isBold = false, bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12,
              color: highlight ? const Color(0xFF3525CD) : const Color(0xFF464555),
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12,
              color: highlight ? const Color(0xFF3525CD) : const Color(0xFF141B2B),
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _PinNeedleClipper extends CustomClipper<Path> {
  const _PinNeedleClipper();

  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(0, 0);
    path.lineTo(size.width, 0);
    path.lineTo(size.width / 2, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
