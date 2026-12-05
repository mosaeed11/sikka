import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/router/app_router.dart';
import '../../../core/services/road_routing_service.dart';
import '../../../core/theme/app_theme.dart';
import '../data/ride_model.dart';
import '../logic/active_ride_cubit.dart';
import '../logic/active_ride_state.dart';

/// Screen: Active Ride & Edge States (رحلتك دلوقتي وحالات التقدم)
/// Figma node id: `21:5130`
class ActiveRideScreen extends StatelessWidget {
  final RideModel? initialRide;
  final ActiveRideCubit? cubit;

  const ActiveRideScreen({
    super.key,
    this.initialRide,
    this.cubit,
  });

  @override
  Widget build(BuildContext context) {
    if (cubit != null) {
      return BlocProvider.value(
        value: cubit!,
        child: const _ActiveRideView(),
      );
    }
    return BlocProvider(
      create: (_) => ActiveRideCubit(initialRide: initialRide),
      child: const _ActiveRideView(),
    );
  }
}

class _ActiveRideView extends StatelessWidget {
  const _ActiveRideView();

  String _formatArabicDigits(String input) {
    const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return input.split('').map((char) {
      final index = int.tryParse(char);
      return index != null ? arabicDigits[index] : char;
    }).join();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.surfaceSoft,
        appBar: AppBar(
          backgroundColor: AppColors.surfaceDefault,
          elevation: 0.5,
          leading: IconButton(
            icon: const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.textPrimary, size: 20),
            onPressed: () {
              if (Navigator.of(context).canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.passengerHome);
              }
            },
          ),
          centerTitle: true,
          title: const Column(
            children: [
              Text(
                'رحلتك الحالية',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                'تتبع مسار السِكّة المشترك لحظيًا',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.alt_route_rounded, color: AppColors.brandIndigo, size: 22),
              tooltip: 'تبديل محاكاة انحراف المسار',
              onPressed: () => context.read<ActiveRideCubit>().toggleRouteDeviation(),
            ),
          ],
        ),
        body: BlocConsumer<ActiveRideCubit, ActiveRideState>(
          listener: (context, state) {
            if (state.alertMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    state.alertMessage!,
                    style: const TextStyle(fontFamily: 'Cairo'),
                  ),
                  duration: const Duration(seconds: 3),
                  backgroundColor: state.isSosActive
                      ? AppColors.error
                      : state.isOffRoute
                          ? const Color(0xFFD97706)
                          : AppColors.brandIndigo,
                ),
              );
            }
          },
          builder: (context, state) {
            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 1. Stage Progression Pipeline Header
                        _buildProgressionPipeline(context, state),

                        // 2. Off-Route Tolerance Warning (if active)
                        if (state.isOffRoute) _buildDeviationAlert(context),

                        // 3. Interactive OpenStreetMap Live View
                        _buildLiveMap(context, state),

                        // 4. Live Metrics Strip (ETA & Distance)
                        _buildMetricsStrip(context, state),

                        // 5. Captain and Vehicle Card
                        _buildCaptainCard(context, state),

                        // 6. Passengers Shared Ride List
                        _buildPassengersList(context, state),

                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),

                // 7. Bottom Fixed Action Dock
                _buildActionDock(context, state),
              ],
            );
          },
        ),
      ),
    );
  }

  // 1. Progression Pipeline
  Widget _buildProgressionPipeline(BuildContext context, ActiveRideState state) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStepItem(
                label: 'تم الحجز',
                isCompleted: true,
                isActive: false,
                icon: Icons.check_circle_rounded,
              ),
              _buildConnector(isDone: true),
              _buildStepItem(
                label: 'في انتظار الكابتن',
                isCompleted: state.stage.index > ActiveRideStage.waitingPickup.index,
                isActive: state.stage == ActiveRideStage.waitingPickup,
                icon: Icons.access_time_filled_rounded,
              ),
              _buildConnector(isDone: state.stage.index >= ActiveRideStage.inProgress.index),
              _buildStepItem(
                label: 'في الطريق',
                isCompleted: state.stage.index > ActiveRideStage.inProgress.index,
                isActive: state.stage == ActiveRideStage.inProgress,
                icon: Icons.directions_car_rounded,
              ),
              _buildConnector(isDone: state.stage == ActiveRideStage.arrived),
              _buildStepItem(
                label: 'وصلت بالسلامة',
                isCompleted: state.stage == ActiveRideStage.arrived,
                isActive: state.stage == ActiveRideStage.arrived,
                icon: Icons.flag_rounded,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.brandIndigoLight.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.share_location_rounded, size: 16, color: AppColors.brandIndigo),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'مسار السِكّة: ${state.ride.pickupTitle} ← ${state.ride.dropoffTitle}',
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.brandIndigo,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepItem({
    required String label,
    required bool isCompleted,
    required bool isActive,
    required IconData icon,
  }) {
    final Color color = isCompleted
        ? AppColors.success
        : isActive
            ? AppColors.brandIndigo
            : AppColors.textMuted;

    return Column(
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: color.withValues(alpha: 0.15),
          child: Icon(icon, size: 16, color: color),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 10,
            fontWeight: isActive || isCompleted ? FontWeight.bold : FontWeight.normal,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildConnector({required bool isDone}) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
        color: isDone ? AppColors.success : AppColors.border,
      ),
    );
  }

  // 2. Off-Route Warning Card
  Widget _buildDeviationAlert(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF59E0B)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_rounded, color: Color(0xFFD97706), size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'انحراف تم رصده عن خط السير',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF92400E),
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'ابتعدت المركبة عن المسار المعتمد بحوالي ١.٤ كم لتفادي زحام أو نقطة التقام ثانية. نظام الأمان يتابع الإحداثيات بصورة مستمرة.',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11,
                    color: Color(0xFF78350F),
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

  // 3. Live Map View with OpenStreetMap
  Widget _buildLiveMap(BuildContext context, ActiveRideState state) {
    final pickupPoint = LatLng(state.ride.pickupLat, state.ride.pickupLng);
    final dropoffPoint = LatLng(state.ride.dropoffLat, state.ride.dropoffLng);
    final driverPoint = LatLng(state.currentLat, state.currentLng);

    return Container(
      height: 260,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: driverPoint,
              initialZoom: 13.5,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.sikka.sikka',
              ),
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: RoadRoutingService.instance
                        .generateFallbackRoadRoute(pickupPoint, dropoffPoint)
                        .points,
                    strokeWidth: 4.5,
                    color: state.isOffRoute ? const Color(0xFFF59E0B) : AppColors.brandIndigo,
                  ),
                ],
              ),
              MarkerLayer(
                markers: [
                  // Pickup Marker
                  Marker(
                    point: pickupPoint,
                    width: 32,
                    height: 32,
                    child: const Icon(Icons.location_on_rounded, color: AppColors.success, size: 30),
                  ),
                  // Dropoff Marker
                  Marker(
                    point: dropoffPoint,
                    width: 32,
                    height: 32,
                    child: const Icon(Icons.flag_rounded, color: AppColors.error, size: 28),
                  ),
                  // Driver/Car Marker
                  Marker(
                    point: driverPoint,
                    width: 44,
                    height: 44,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.brandIndigo,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2.5),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 6,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.directions_car_rounded, color: Colors.white, size: 22),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Top Floating Status Chip
          Positioned(
            top: 10,
            right: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.95),
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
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
                      color: AppColors.success,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'تتبع مباشر GPS',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom Left SOS Emergency Button
          Positioned(
            bottom: 12,
            left: 12,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () => _showSosDialog(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: state.isSosActive ? AppColors.error : Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: AppColors.error,
                      width: 1.5,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 6,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.shield_rounded,
                        color: state.isSosActive ? Colors.white : AppColors.error,
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        state.isSosActive ? 'طوارئ SOS (مفعل)' : 'طوارئ SOS',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: state.isSosActive ? Colors.white : AppColors.error,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Bottom Right Call Captain Floating Button
          Positioned(
            bottom: 12,
            right: 12,
            child: FloatingActionButton.small(
              heroTag: 'callCaptainFab',
              backgroundColor: AppColors.brandIndigo,
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'جاري الاتصال بالكابتن ${state.ride.captainName}...',
                      style: const TextStyle(fontFamily: 'Cairo'),
                    ),
                  ),
                );
              },
              child: const Icon(Icons.phone_in_talk_rounded, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  // 4. Metrics Strip
  Widget _buildMetricsStrip(BuildContext context, ActiveRideState state) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildMetricCell(
            icon: Icons.timer_outlined,
            title: 'الوقت المتبقي',
            value: state.stage == ActiveRideStage.arrived
                ? 'وصلت'
                : '${_formatArabicDigits(state.minutesRemaining.toString())} دقيقة',
            color: AppColors.brandIndigo,
          ),
          Container(width: 1, height: 36, color: AppColors.border),
          _buildMetricCell(
            icon: Icons.speed_rounded,
            title: 'المسافة المتبقية',
            value: state.stage == ActiveRideStage.arrived
                ? '٠ كم'
                : '${_formatArabicDigits(state.distanceRemainingKm.toStringAsFixed(1))} كم',
            color: const Color(0xFF0284C7),
          ),
          Container(width: 1, height: 36, color: AppColors.border),
          _buildMetricCell(
            icon: Icons.payments_outlined,
            title: 'سعر المقعد',
            value: '${_formatArabicDigits(state.ride.seatPrice.toInt().toString())} ج.م',
            color: AppColors.success,
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCell({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  // 5. Captain and Vehicle Card
  Widget _buildCaptainCard(BuildContext context, ActiveRideState state) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.brandIndigoLight,
                child: Text(
                  state.ride.captainName.isNotEmpty ? state.ride.captainName.substring(0, 1) : 'س',
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.brandIndigo,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          state.ride.captainName,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.verified_rounded, size: 12, color: AppColors.success),
                              SizedBox(width: 2),
                              Text(
                                'موثق',
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.success,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, size: 16, color: Color(0xFFF59E0B)),
                        const SizedBox(width: 4),
                        Text(
                          _formatArabicDigits(state.ride.captainRating.toStringAsFixed(1)),
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          state.ride.carModel.isNotEmpty
                              ? '${state.ride.carModel}${state.ride.carColor.isNotEmpty ? ' ${state.ride.carColor}' : ''}${state.ride.carPlate.isNotEmpty ? ' • ${state.ride.carPlate}' : ''}'
                              : 'سيارة الكابتن المعتمدة',
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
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

  // 6. Passengers Shared Ride List
  Widget _buildPassengersList(BuildContext context, ActiveRideState state) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.groups_rounded, size: 18, color: AppColors.brandIndigo),
                  SizedBox(width: 6),
                  Text(
                    'ركاب السِكّة المشتركون',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.brandIndigoLight.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${_formatArabicDigits(state.passengers.length.toString())} ركاب',
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.brandIndigo,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...state.passengers.map(
            (p) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surfaceSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: p.isBoarded
                        ? AppColors.success.withValues(alpha: 0.15)
                        : AppColors.border,
                    child: Icon(
                      Icons.person_rounded,
                      size: 18,
                      color: p.isBoarded ? AppColors.success : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.name,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          '${p.seat} • نازل في: ${p.dropoffTitle}',
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: p.isBoarded
                          ? AppColors.success.withValues(alpha: 0.15)
                          : const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      p.isBoarded ? 'تم الركوب ✓' : 'في الانتظار',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: p.isBoarded ? AppColors.success : const Color(0xFFB45309),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 7. Bottom Fixed Action Dock
  Widget _buildActionDock(BuildContext context, ActiveRideState state) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: AppColors.surfaceDefault,
        boxShadow: [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 10,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (state.stage == ActiveRideStage.waitingPickup) ...[
              ElevatedButton(
                onPressed: () => context.read<ActiveRideCubit>().confirmBoarded(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandIndigo,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.airline_seat_recline_extra_rounded, color: Colors.white, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'تأكيد الركوب (أنا ركبت العربية)',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => _showCancelDialog(context),
                child: const Text(
                  'إلغاء الرحلة',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    color: AppColors.error,
                  ),
                ),
              ),
            ] else if (state.stage == ActiveRideStage.inProgress) ...[
              ElevatedButton(
                onPressed: () => context.read<ActiveRideCubit>().confirmArrival(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle_outline_rounded, color: Colors.white, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'تأكيد الوصول (وصلت بالسلامة)',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ] else if (state.stage == ActiveRideStage.arrived) ...[
              ElevatedButton(
                onPressed: () => context.push(AppRoutes.rateRide, extra: state.ride),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandIndigo,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.star_rounded, color: Colors.white, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'عرض إيصال الرحلة وتقييم الكابتن',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              ElevatedButton(
                onPressed: () => context.go(AppRoutes.passengerHome),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandIndigo,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Text(
                  'العودة إلى الرئيسية',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showSosDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogCtx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.emergency_rounded, color: AppColors.error, size: 26),
              SizedBox(width: 8),
              Text(
                'زر الطوارئ SOS',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: const Text(
            'هل تواجه حالة طارئة؟ بالضغط على تأكيد سيتم إرسال إحداثيات موقعك المباشر لخدمة الدعم وفريق أمان سِكّة على مدار الساعة، وإمكانية الاتصال المباشر بشرطة النجدة (١٢٢).',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 13,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text(
                'إلغاء',
                style: TextStyle(fontFamily: 'Cairo', color: AppColors.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogCtx).pop();
                context.read<ActiveRideCubit>().toggleSos();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text(
                'تأكيد الاستغاثة',
                style: TextStyle(fontFamily: 'Cairo', color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCancelDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogCtx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'سياسة إلغاء الرحلة',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          content: const Text(
            'وفقاً لقواعد سِكّة، يمكنك الإلغاء مجاناً خلال ٥ دقائق من قبول الرحلة. الإلغاء المتكرر بعد انطلاق الكابتن قد يؤثر على تقييم حسابك ومعدل الموثوقية.',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 13,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text(
                'تراجع',
                style: TextStyle(fontFamily: 'Cairo', color: AppColors.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogCtx).pop();
                context.read<ActiveRideCubit>().cancelRide('إلغاء من قبل الراكب');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text(
                'تأكيد الإلغاء',
                style: TextStyle(fontFamily: 'Cairo', color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
