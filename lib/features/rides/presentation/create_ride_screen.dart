import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import '../../../core/utils/egyptian_locations.dart';
import '../logic/create_ride_cubit.dart';
import '../logic/create_ride_state.dart';

/// Screen: 02 — Create Ride (اعمل رحلة)
/// Figma node id: 21:2750
/// Uses CreateRideCubit for reactive BLoC/Cubit state management.
class CreateRideScreen extends StatelessWidget {
  final CreateRideCubit? cubit;

  const CreateRideScreen({super.key, this.cubit});

  @override
  Widget build(BuildContext context) {
    if (cubit != null) {
      return BlocProvider.value(
        value: cubit!,
        child: const _CreateRideView(),
      );
    }
    return BlocProvider(
      create: (_) => CreateRideCubit(),
      child: const _CreateRideView(),
    );
  }
}

class _CreateRideView extends StatelessWidget {
  const _CreateRideView();

  static String _toArabicDigits(int number) {
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    var str = number.toString();
    for (int i = 0; i < english.length; i++) {
      str = str.replaceAll(english[i], arabic[i]);
    }
    return str;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CreateRideCubit, CreateRideState>(
      listener: (context, state) {
        if (state.isRidePublished) {
          _showPublishConfirmationDialog(context);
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
                      padding: const EdgeInsets.only(bottom: 120),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // 1. Interactive Map Preview Backdrop (Cairo Highway Corridor)
                          _buildMapBackdrop(state),

                          // Content container overlapping map
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Transform.translate(
                              offset: const Offset(0, -20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // 2. Progress Indicator & Header Prompt
                                  _buildProgressCard(),
                                  const SizedBox(height: 16),

                                  // 3. Section 2: Route First Corridor (The Hero Card)
                                  _buildRouteCorridorCard(context, state),
                                  const SizedBox(height: 16),

                                  // 4. Section 3: Departure Date & Time
                                  _buildDepartureDateTimeCard(context, state),
                                  const SizedBox(height: 16),

                                  // 5. Section 4: Available Seats Configuration
                                  _buildSeatsConfigurationCard(context, state),
                                  const SizedBox(height: 16),

                                  // 6. Section 5: Transparent Passenger Price Calculation
                                  _buildPriceCalculationCard(state),
                                  const SizedBox(height: 16),

                                  // 7. Section 6: Route Deviation Notice
                                  _buildRouteDeviationNoticeCard(),
                                  const SizedBox(height: 16),

                                  // 8. Section 7: Payment Methods Accepted
                                  _buildPaymentMethodsCard(context, state),
                                  const SizedBox(height: 16),

                                  // 9. Social Captain Note
                                  _buildSocialCaptainNote(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            bottomSheet: _buildBottomActionSheet(context),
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
                    'Create Ride',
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
              width: 34,
              height: 34,
              decoration: const BoxDecoration(
                color: Color(0xFF3525CD),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Icon(
                  Icons.person_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 2. Interactive Map Preview Backdrop (Cairo Highway Corridor via flutter_map)
  Widget _buildMapBackdrop(CreateRideState state) {
    return SizedBox(
      height: 180,
      width: double.infinity,
      child: Stack(
        children: [
          // OpenStreetMap implementation
          FlutterMap(
            key: ValueKey('${state.pickupLat}_${state.dropoffLat}'),
            options: MapOptions(
              initialCenter: state.midPoint,
              initialZoom: 11.2,
              interactionOptions: const InteractionOptions(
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
                    points: state.effectiveRoutePoints,
                    strokeWidth: 4.5,
                    color: const Color(0xFF3525CD),
                  ),
                ],
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: state.pickupPoint,
                    width: 32,
                    height: 38,
                    alignment: Alignment.topCenter,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 28,
                          height: 28,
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
                            Icons.trip_origin_rounded,
                            color: Colors.white,
                            size: 14,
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
                  Marker(
                    point: state.dropoffPoint,
                    width: 32,
                    height: 38,
                    alignment: Alignment.topCenter,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 28,
                          height: 28,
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
                            Icons.location_on_rounded,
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

          // Gradient Overlay to blend with background
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.2),
                    const Color(0xFFF8FAFC).withValues(alpha: 0.6),
                    const Color(0xFFF8FAFC),
                  ],
                ),
              ),
            ),
          ),

          // Highway Tag Pill (Top Right in RTL)
          Positioned(
            top: 14,
            right: 16,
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
                    'الطريق الدائري متاح وسلس',
                    style: TextStyle(
                      color: Color(0xFF141B2B),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Captain mini car badge (Bottom Left)
          Positioned(
            bottom: 30,
            left: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.95),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.directions_car_rounded, color: Color(0xFF3525CD), size: 14),
                  const SizedBox(width: 6),
                  Text(
                    state.vehicleSummary,
                    style: const TextStyle(
                      color: Color(0xFF141B2B),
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
    );
  }

  /// 3. Progress Indicator & Header Prompt ("خطوة ١ من ٢" + "حدد خط سيرك والوقت")
  Widget _buildProgressCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'خطوة ١ من ٢ • إعداد المسار',
                style: TextStyle(
                  color: Color(0xFF3525CD),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 24,
                    height: 6,
                    decoration: BoxDecoration(
                      color: const Color(0xFF3525CD),
                      borderRadius: BorderRadius.circular(9999),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Container(
                    width: 8,
                    height: 6,
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCE2F7),
                      borderRadius: BorderRadius.circular(9999),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'حدد خط سيرك والوقت والكراسي المتاحة',
            style: TextStyle(
              color: Color(0xFF464555),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  /// 4. Section 2: Route First Corridor (The Hero Card)
  Widget _buildRouteCorridorCard(BuildContext context, CreateRideState state) {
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
          // Header: "مسار الرحلة" + "٢٤ كم • عبر الطريق الدائري"
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.route_rounded, color: Color(0xFF3525CD), size: 18),
                  SizedBox(width: 8),
                  Text(
                    'مسار الرحلة',
                    style: TextStyle(
                      color: Color(0xFF141B2B),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F3FF),
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: const Text(
                  '٢٤ كم • عبر الطريق الدائري',
                  style: TextStyle(
                    color: Color(0xFF3525CD),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Connected Waypoint Stops with Spine Line
          Stack(
            children: [
              // Vertical Connecting Line
              Positioned(
                top: 26,
                bottom: 26,
                right: 19,
                child: Container(
                  width: 2,
                  color: const Color(0xFF3525CD).withValues(alpha: 0.2),
                ),
              ),

              Column(
                children: [
                  // Pickup Stop
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: Color(0xFFE2DFFF),
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.directions_car_rounded,
                            color: Color(0xFF3525CD),
                            size: 18,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: InkWell(
                          onTap: () => _showCaptainLocationPicker(context, isDropoff: false),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F3FF),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'نقطة الانطلاق (الركوب)',
                                  style: TextStyle(
                                    color: Color(0xFF464555),
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  state.pickupTitle,
                                  style: const TextStyle(
                                    color: Color(0xFF141B2B),
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                const Text(
                                  'شارع ٩، أمام مخرج المترو الرئيسي',
                                  style: TextStyle(
                                    color: Color(0xFF464555),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Drop-off Stop
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: Color(0xFF293040),
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.location_on_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: InkWell(
                          onTap: () => _showCaptainLocationPicker(context, isDropoff: true),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F3FF),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'الوجهة النهائية (النزول)',
                                  style: TextStyle(
                                    color: Color(0xFF464555),
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  state.dropoffTitle,
                                  style: const TextStyle(
                                    color: Color(0xFF141B2B),
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                const Text(
                                  'شارع التسعين الجنوبي، بجوار البوابة الرئيسية',
                                  style: TextStyle(
                                    color: Color(0xFF464555),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Practical Meeting Point Hint
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F3FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.lightbulb_outline_rounded,
                  color: Color(0xFF3525CD),
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: RichText(
                    text: const TextSpan(
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF464555),
                        height: 1.45,
                      ),
                      children: [
                        TextSpan(
                          text: 'نصيحة الكابتن: ',
                          style: TextStyle(
                            color: Color(0xFF141B2B),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextSpan(
                          text: 'نقطة المقابلة على الطريق الرئيسي لتجنب الدخول في شوارع جانبية ضيقة وزحمة.',
                        ),
                      ],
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

  /// 5. Section 3: Departure Date & Time
  Widget _buildDepartureDateTimeCard(BuildContext context, CreateRideState state) {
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
            children: const [
              Icon(Icons.schedule_rounded, color: Color(0xFF3525CD), size: 18),
              SizedBox(width: 8),
              Text(
                'موعد التحرك',
                style: TextStyle(
                  color: Color(0xFF141B2B),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Instant vs Scheduled Toggle Pill Selector
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFFE9EDFF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                // Scheduled Tab
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () {
                      context.read<CreateRideCubit>().setScheduled(true);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: state.isScheduled ? const Color(0xFF3525CD) : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.calendar_month_rounded,
                              color: state.isScheduled ? Colors.white : const Color(0xFF464555),
                              size: 15,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'لاحقًا (مجدول)',
                              style: TextStyle(
                                color: state.isScheduled ? Colors.white : const Color(0xFF464555),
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

                // Instant Tab
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () {
                      context.read<CreateRideCubit>().setScheduled(false);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: !state.isScheduled ? const Color(0xFF3525CD) : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.bolt_rounded,
                              color: !state.isScheduled ? Colors.white : const Color(0xFF464555),
                              size: 15,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'دلوقتي (فوري)',
                              style: TextStyle(
                                color: !state.isScheduled ? Colors.white : const Color(0xFF464555),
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

          const SizedBox(height: 12),

          // Pickers Grid (Time & Date)
          Row(
            children: [
              // Departure Time Picker
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: state.selectedTime,
                    );
                    if (picked != null && context.mounted) {
                      context.read<CreateRideCubit>().setTime(picked);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F3FF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'وقت المغادرة',
                          style: TextStyle(
                            color: Color(0xFF464555),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Icon(
                              Icons.access_time_rounded,
                              color: Color(0xFF3525CD),
                              size: 16,
                            ),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  state.selectedTime.format(context),
                                  style: const TextStyle(
                                    color: Color(0xFF141B2B),
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // Departure Date Picker
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: state.selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 30)),
                    );
                    if (picked != null && context.mounted) {
                      context.read<CreateRideCubit>().setDate(picked);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F3FF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'اليوم والتاريخ',
                          style: TextStyle(
                            color: Color(0xFF464555),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: const [
                            Icon(
                              Icons.calendar_today_rounded,
                              color: Color(0xFF3525CD),
                              size: 15,
                            ),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'الأحد، ١٢ مايو',
                                  style: TextStyle(
                                    color: Color(0xFF141B2B),
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 6. Section 4: Available Seats Configuration (Visual Diagram + Stepper)
  Widget _buildSeatsConfigurationCard(BuildContext context, CreateRideState state) {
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
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Row(
              children: const [
                Icon(Icons.event_seat_rounded, color: Color(0xFF3525CD), size: 18),
                SizedBox(width: 8),
                Text(
                  'كام كرسي فاضي في عربيتك؟',
                  style: TextStyle(
                    color: Color(0xFF141B2B),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            state.vehicleModel.isNotEmpty
                ? 'سعة عربيتك: ${state.vehicleModel} (٤ مقاعد ركاب كحد أقصى)'
                : 'حدد عدد المقاعد المتاحة للركاب (بحد أقصى ٤ مقاعد)',
            style: const TextStyle(
              color: Color(0xFF464555),
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 16),

          // Visual Car Diagram + Stepper Unit
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F3FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                // Car Seat Diagram Container
                Container(
                  width: 240,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Car Front Grill Bar
                      Container(
                        width: 48,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFFDCE2F7),
                          borderRadius: BorderRadius.circular(9999),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Front Row (Driver & Passenger 1)
                      Row(
                        children: [
                          // Passenger 1 (Available)
                          Expanded(
                            child: _buildDiagramSeat(
                              isDriver: false,
                              isAvailable: state.availableSeats >= 1,
                              label: state.availableSeats >= 1 ? 'كرسي متاح' : 'غير متاح',
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Driver
                          Expanded(
                            child: _buildDiagramSeat(
                              isDriver: true,
                              isAvailable: true,
                              label: 'أنت (السائق)',
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // Back Row (Passenger 2 & Passenger 3)
                      Row(
                        children: [
                          // Back Left Seat
                          Expanded(
                            child: _buildDiagramSeat(
                              isDriver: false,
                              isAvailable: state.availableSeats >= 3,
                              label: state.availableSeats >= 3 ? 'كرسي متاح' : 'غير متاح',
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Back Right Seat
                          Expanded(
                            child: _buildDiagramSeat(
                              isDriver: false,
                              isAvailable: state.availableSeats >= 2,
                              label: state.availableSeats >= 2 ? 'كرسي متاح' : 'غير متاح',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Stepper Pill Unit
                Container(
                  width: 240,
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(9999),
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
                      // Minus Button
                      InkWell(
                        key: const ValueKey('decrement_seat'),
                        borderRadius: BorderRadius.circular(9999),
                        onTap: state.availableSeats > 1
                            ? () {
                                context.read<CreateRideCubit>().decrementSeats();
                              }
                            : null,
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: state.availableSeats > 1
                                ? const Color(0xFFF1F3FF)
                                : const Color(0xFFF8FAFC),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.remove_rounded,
                            color: state.availableSeats > 1
                                ? const Color(0xFF3525CD)
                                : const Color(0xFFC7C4D8),
                            size: 20,
                          ),
                        ),
                      ),

                      // Seats Counter Text
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${_toArabicDigits(state.availableSeats)} كراسي',
                            style: const TextStyle(
                              color: Color(0xFF3525CD),
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            'متاحة للحجز',
                            style: TextStyle(
                              color: Color(0xFF464555),
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      // Plus Button
                      InkWell(
                        key: const ValueKey('increment_seat'),
                        borderRadius: BorderRadius.circular(9999),
                        onTap: state.availableSeats < 4
                            ? () {
                                context.read<CreateRideCubit>().incrementSeats();
                              }
                            : null,
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: state.availableSeats < 4
                                ? const Color(0xFF3525CD)
                                : const Color(0xFFC7C4D8),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.add_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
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
    );
  }

  /// Car Diagram Seat Item
  Widget _buildDiagramSeat({
    required bool isDriver,
    required bool isAvailable,
    required String label,
  }) {
    Color bg;
    Color iconColor;
    IconData icon;

    if (isDriver) {
      bg = const Color(0xFF293040);
      iconColor = Colors.white;
      icon = Icons.airline_seat_recline_normal_rounded;
    } else if (isAvailable) {
      bg = const Color(0xFFE2DFFF);
      iconColor = const Color(0xFF3525CD);
      icon = Icons.event_seat_rounded;
    } else {
      bg = const Color(0xFFF1F3FF);
      iconColor = const Color(0xFFC7C4D8);
      icon = Icons.event_seat_outlined;
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 18),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: isDriver
                  ? Colors.white
                  : isAvailable
                      ? const Color(0xFF3525CD)
                      : const Color(0xFF6B7280),
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  /// 7. Section 5: Transparent Passenger Price Calculation (Route-Based)
  Widget _buildPriceCalculationCard(CreateRideState state) {
    final int totalCollection = state.totalExpectedFare;
    final int platformFee = state.platformFee;
    final int netIncome = state.netEarnings;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F3FF),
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
          // Header
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: Color(0xFF4F46E5),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(
                    Icons.account_balance_wallet_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'تسعيرة سِكّة العادلة للمقعد الواحد',
                      style: TextStyle(
                        color: Color(0xFF141B2B),
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'مبنية على استهلاك الوقود وكارتة الطريق',
                      style: TextStyle(
                        color: Color(0xFF464555),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Big Price Display Box
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'سعر الكرسي الثابت:',
                    style: TextStyle(
                      color: Color(0xFF141B2B),
                      fontSize: 14,
                    ),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: const [
                    Text(
                      '٥٠',
                      style: TextStyle(
                        color: Color(0xFF3525CD),
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 4),
                    Text(
                      'ج.م / للراكب',
                      style: TextStyle(
                        color: Color(0xFF464555),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // Transparency Note
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Icon(Icons.info_outline_rounded, color: Color(0xFF3525CD), size: 16),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'السعر محسوب بناءً على مسافة الرحلة (٢٤ كم) واستهلاك البنزين وكارتة الدائري. مشاركة تكاليف حقيقية مش تاكسي ولا ربح تجاري.',
                  style: TextStyle(
                    color: Color(0xFF464555),
                    fontSize: 12,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Estimated Income Breakdown Box
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'إجمالي التحصيل إذا اكتملت الرحلة:',
                        style: TextStyle(
                          color: Color(0xFF464555),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Text(
                      '${_toArabicDigits(totalCollection)} ج.م',
                      style: const TextStyle(
                        color: Color(0xFF141B2B),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Divider(height: 1, color: Color(0xFFE9EDFF)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'رسوم منصة سِكّة وتأمين الطريق (١٠٪):',
                        style: TextStyle(
                          color: Color(0xFF464555),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Text(
                      '${_toArabicDigits(platformFee)} ج.م',
                      style: const TextStyle(
                        color: Color(0xFF464555),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'صافي تقدير دخل الكابتن:',
                        style: TextStyle(
                          color: Color(0xFF22C55E),
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Text(
                      '${_toArabicDigits(netIncome)} ج.م',
                      style: const TextStyle(
                        color: Color(0xFF22C55E),
                        fontSize: 18,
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
    );
  }

  /// 8. Section 6: Route Deviation Notice
  Widget _buildRouteDeviationNoticeCard() {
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: Color(0xFFE1E8FD),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(
                Icons.alt_route_rounded,
                color: Color(0xFF3525CD),
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'مرونة المسار المسموح بها',
                  style: TextStyle(
                    color: Color(0xFF141B2B),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'مستوى الانحراف المسموح: حتى ١ كم بدون أي تأثير على التسعيرة، ومن ١ إلى ٢ كم يلزم إشعار مسبق لراحة كل الركاب.',
                  style: TextStyle(
                    color: Color(0xFF464555),
                    fontSize: 12,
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

  /// 9. Section 7: Payment Methods Accepted
  Widget _buildPaymentMethodsCard(BuildContext context, CreateRideState state) {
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
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Row(
              children: const [
                Icon(Icons.payment_rounded, color: Color(0xFF3525CD), size: 18),
                SizedBox(width: 8),
                Text(
                  'طرق الدفع المسموح بها من الركاب',
                  style: TextStyle(
                    color: Color(0xFF141B2B),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Option 1: Cash
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              context.read<CreateRideCubit>().toggleAcceptCash();
            },
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F3FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: state.acceptCash ? const Color(0xFF3525CD) : const Color(0xFFD1D5DB),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: state.acceptCash
                        ? const Icon(Icons.check_rounded, color: Colors.white, size: 16)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  const Icon(Icons.payments_rounded, color: Color(0xFF3525CD), size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'كاش يد بيد',
                          style: TextStyle(
                            color: Color(0xFF141B2B),
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'الراكب يحاسبك مباشرة عند النزول',
                          style: TextStyle(
                            color: Color(0xFF464555),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 10),

          // Option 2: Sikka Digital Wallet
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              context.read<CreateRideCubit>().toggleAcceptWallet();
            },
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F3FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: state.acceptWallet ? const Color(0xFF3525CD) : const Color(0xFFD1D5DB),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: state.acceptWallet
                        ? const Icon(Icons.check_rounded, color: Colors.white, size: 16)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  const Icon(Icons.account_balance_wallet_rounded, color: Color(0xFF3525CD), size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'محفظة سِكّة الرقمية',
                          style: TextStyle(
                            color: Color(0xFF141B2B),
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'تتحول تلقائياً لحسابك البنكي أو إنستاباي',
                          style: TextStyle(
                            color: Color(0xFF464555),
                            fontSize: 12,
                          ),
                        ),
                      ],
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

  /// 10. Social Captain Note
  Widget _buildSocialCaptainNote() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F3FF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(
                Icons.eco_rounded,
                color: Color(0xFF22C55E),
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              '"نفس السِكّة، نروح سوا." أنت بتساعد في حل أزمة الزحمة وبتقلل البصمة الكربونية للقاهرة.',
              style: TextStyle(
                color: Color(0xFF464555),
                fontSize: 12,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 11. Section 8: Fixed Bottom Action Container ("مراجعة ونشر الرحلة")
  Widget _buildBottomActionSheet(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF111827).withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Container(
          height: 54,
          decoration: BoxDecoration(
            color: const Color(0xFF3525CD),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF3525CD).withValues(alpha: 0.25),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                context.read<CreateRideCubit>().publishRide();
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(
                    Icons.rocket_launch_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'مراجعة ونشر الرحلة',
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
    );
  }

  /// Publish Confirmation Modal Dialog
  void _showPublishConfirmationDialog(BuildContext context) {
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
                  'تم نشر رحلتك بنجاح!',
                  style: TextStyle(
                    color: Color(0xFF141B2B),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'رحلتك متاحة الآن للركاب على نفس خط السير. هيتم إشعارك فور وصول أي طلب ركوب.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3525CD),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                    },
                    child: const Text(
                      'حسناً',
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
        context.read<CreateRideCubit>().resetPublishStatus();
      }
    });
  }

  void _showCaptainLocationPicker(BuildContext context, {required bool isDropoff}) {
    final cubit = context.read<CreateRideCubit>();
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
                          isDropoff ? Icons.location_on_rounded : Icons.directions_car_rounded,
                          color: const Color(0xFF3525CD),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            isDropoff ? 'اختر نقطة الوصول للكابتن' : 'اختر نقطة الانطلاق للكابتن',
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
                        hintText: 'ابحث في أي محافظة أو مسار بمصر...',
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
                                  isDropoff ? Icons.location_on_rounded : Icons.directions_car_rounded,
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
                                  cubit.setDropoffLocation(queryText, resolved.lat, resolved.lng);
                                } else {
                                  cubit.setPickupLocation(queryText, resolved.lat, resolved.lng);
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
                                Icons.alt_route_rounded,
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
                                cubit.setDropoffLocation(loc.title, loc.lat, loc.lng);
                              } else {
                                cubit.setPickupLocation(loc.title, loc.lat, loc.lng);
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
