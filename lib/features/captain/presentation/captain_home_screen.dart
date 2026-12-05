import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/router/app_router.dart';
import '../../../core/storage/app_preferences.dart';
import '../../auth/logic/auth_cubit.dart';
import '../logic/captain_home_cubit.dart';
import '../logic/captain_home_state.dart';

/// Screen: 01 — Captain Home (أهلاً بيك يا كابتن)
/// Figma node id: 21:3010
/// Uses CaptainHomeCubit for reactive BLoC/Cubit state management.
class CaptainHomeScreen extends StatelessWidget {
  final CaptainHomeCubit? cubit;

  const CaptainHomeScreen({super.key, this.cubit});

  @override
  Widget build(BuildContext context) {
    if (cubit != null) {
      return BlocProvider.value(
        value: cubit!,
        child: const _CaptainHomeView(),
      );
    }
    return BlocProvider(
      create: (_) => CaptainHomeCubit(),
      child: const _CaptainHomeView(),
    );
  }
}

class _CaptainHomeView extends StatelessWidget {
  const _CaptainHomeView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CaptainHomeCubit, CaptainHomeState>(
      builder: (context, state) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: const Color(0xFFF8FAFC),
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  _buildTopHeader(context, state),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // 1. Welcome & Primary Operational Card
                          _buildWelcomeCard(context, state),
                          const SizedBox(height: 16),

                          // 2. Incoming Live Ride Requests Banner (Urgent Attention Module)
                          _buildIncomingRequestsBanner(context, state),
                          const SizedBox(height: 16),

                          // 3. Today's Upcoming Ride Card (Active Scheduled Trip)
                          _buildUpcomingRideCard(context, state),
                          const SizedBox(height: 16),

                          // 4. Quick Financial Glance Widget
                          _buildFinancialGlanceWidget(context, state),
                          const SizedBox(height: 16),

                          // 5. Quick Rules & Tips Pill
                          _buildSmartReminderPill(),
                          const SizedBox(height: 80), // spacing for bottom navigation
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: _buildBottomNavigationBar(context, state),
          ),
        );
      },
    );
  }

  /// 1. Top Header (Logo + "كابتن نشط" badge, and Role Switcher + Profile Avatar)
  Widget _buildTopHeader(BuildContext context, CaptainHomeState state) {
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
          // Right (RTL start): Sikka Logo + "كابتن نشط" Badge
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                Image.asset(
                  'assets/images/sikka_logo.png',
                  height: 32,
                  width: 86,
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
                InkWell(
                  key: const ValueKey('captain_online_toggle_header'),
                  borderRadius: BorderRadius.circular(9999),
                  onTap: () {
                    context.read<CaptainHomeCubit>().toggleOnlineStatus();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE1E8FD),
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: state.isOnline ? const Color(0xFF22C55E) : const Color(0xFF9CA3AF),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          state.isOnline ? 'كابتن نشط' : 'كابتن غير متصل',
                          style: const TextStyle(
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
          ),
        ),

          const SizedBox(width: 8),

          // Left (RTL end): Passenger Mode Switcher + Profile Avatar
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Switch to Passenger Button
              InkWell(
                borderRadius: BorderRadius.circular(9999),
                onTap: () async {
                  final user = AppPreferences.savedUser ?? AuthCubit.currentUserSession;
                  if (user != null) {
                    final updated = user.copyWith(role: 'passenger');
                    await AppPreferences.saveUser(updated);
                    AuthCubit.currentUserSession = updated;
                  }
                  if (!context.mounted) return;
                  try {
                    context.go(AppRoutes.passengerHome);
                  } catch (_) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('التبديل إلى وضع الراكب'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F3FF),
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Text(
                        'راكب',
                        style: TextStyle(
                          color: Color(0xFF464555),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.swap_horiz_rounded,
                        color: Color(0xFF464555),
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Notification button with badge
              InkWell(
                borderRadius: BorderRadius.circular(9999),
                onTap: () {
                  try {
                    context.push(AppRoutes.notifications);
                  } catch (_) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('شاشة الإشعارات'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  }
                },
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF1F3FF),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.notifications_none_rounded,
                        color: Color(0xFF464555),
                        size: 20,
                      ),
                    ),
                    Positioned(
                      top: 2,
                      right: 2,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFFEF4444),
                          shape: BoxShape.circle,
                        ),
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

  /// 2. Welcome & Primary Operational Card ("صباح الخير يا كابتن أحمد" + "اعمل رحلة جديدة")
  Widget _buildWelcomeCard(BuildContext context, CaptainHomeState state) {
    return Container(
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
      child: Stack(
        clipBehavior: Clip.antiAlias,
        children: [
          // Subtle decorative indigo circle in top corner
          Positioned(
            left: -32,
            top: -32,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: const Color(0xFFE9EDFF).withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Status Row: Greeting & "نشط ومستعد"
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
                        children: [
                          const Text(
                            '👋',
                            style: TextStyle(fontSize: 18),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'صباح الخير يا كابتن ${state.captainName}',
                            style: const TextStyle(
                              color: Color(0xFF141B2B),
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      key: const ValueKey('captain_online_toggle_card'),
                      borderRadius: BorderRadius.circular(9999),
                      onTap: () {
                        context.read<CaptainHomeCubit>().toggleOnlineStatus();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE1E8FD),
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: state.isOnline ? const Color(0xFF22C55E) : const Color(0xFF9CA3AF),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              state.isOnline ? 'نشط ومستعد' : 'غير متصل',
                              style: const TextStyle(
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

                // Question Headline
                const Text(
                  'رايح فين النهاردة؟',
                  style: TextStyle(
                    color: Color(0xFF141B2B),
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
                ),

                const SizedBox(height: 4),

                // Subtitle
                const Text(
                  'شارك سِكّتك مع ناس في طريقك، غطّي مصاريف البنزين واستغل الكراسي الفاضية بذكاء.',
                  style: TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 12,
                    height: 1.45,
                  ),
                ),

                const SizedBox(height: 16),

                // Primary Operational CTA Button ("اعمل رحلة جديدة")
                Container(
                  height: 48,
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
                      onTap: () async {
                        try {
                          await context.push(AppRoutes.createRide);
                          if (context.mounted) {
                            context.read<CaptainHomeCubit>().loadCaptainData();
                          }
                        } catch (_) {}
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Icon(
                                  Icons.add_circle_outline_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'اعمل رحلة جديدة',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const Icon(
                              Icons.arrow_forward_ios_rounded,
                              color: Colors.white,
                              size: 14,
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
        ],
      ),
    );
  }

  /// 3. Incoming Live Ride Requests Banner (Urgent Attention Module)
  Widget _buildIncomingRequestsBanner(BuildContext context, CaptainHomeState state) {
    final pending = state.pendingRequest;
    if (pending == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFE1E8FD),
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
          // Alert Top Row: Amber pulsing dot + "عندك طلب ركوب جديد معلّق!" + "١٠ ثواني" timer
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 9,
                    height: 9,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF59E0B),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'عندك طلب ركوب جديد معلّق!',
                    style: TextStyle(
                      color: Color(0xFF141B2B),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFDAD6).withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.timer_outlined,
                      color: Color(0xFFEF4444),
                      size: 12,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${pending.secondsRemaining == 10 ? "١٠" : pending.secondsRemaining} ثواني',
                      style: const TextStyle(
                        color: Color(0xFFEF4444),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Request Preview Card
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Passenger Info
                Flexible(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Avatar with rating badge
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: const BoxDecoration(
                              color: Color(0xFF3525CD),
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.person_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: -2,
                            left: -2,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(9999),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.1),
                                    blurRadius: 2,
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    pending.rating,
                                    style: const TextStyle(
                                      color: Color(0xFF141B2B),
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Text(
                                    '★',
                                    style: TextStyle(
                                      color: Color(0xFFCEA700),
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              pending.passengerName,
                              style: const TextStyle(
                                color: Color(0xFF141B2B),
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              pending.route,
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

                const SizedBox(width: 8),

                // "مراجعة" Action Button
                InkWell(
                  key: const ValueKey('review_pending_request_btn'),
                  borderRadius: BorderRadius.circular(8),
                  onTap: () {
                    try {
                      context.push(AppRoutes.rideRequests);
                    } catch (_) {}
                  },
                  child: Container(
                    height: 34,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4D44E3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Text(
                            'مراجعة',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            color: Colors.white,
                            size: 10,
                          ),
                        ],
                      ),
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

  /// 4. Today's Upcoming Ride Card (Active Scheduled Trip)
  Widget _buildUpcomingRideCard(BuildContext context, CaptainHomeState state) {
    final upcoming = state.upcomingRide;
    if (upcoming == null) {
      return const SizedBox.shrink();
    }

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
          // Header: "رحلة اليوم • ٠٨:٣٠ ص" + "المتوقع: ١٦٠ ج.م"
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EDFF),
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      color: Color(0xFF3525CD),
                      size: 14,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'رحلة اليوم • ${upcoming.time}',
                      style: const TextStyle(
                        color: Color(0xFF3525CD),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFE1E8FD),
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Text(
                  'المتوقع: ${upcoming.expectedEarnings == 160 ? "١٦٠" : upcoming.expectedEarnings} ج.م',
                  style: const TextStyle(
                    color: Color(0xFF22C55E),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Route Spine Visualization Box
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F3FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                // Vertical Spine Indicator
                Column(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: const BoxDecoration(
                        color: Color(0xFF3525CD),
                        shape: BoxShape.circle,
                      ),
                    ),
                    Container(
                      width: 2,
                      height: 32,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFF3525CD), Color(0xFF141B2B)],
                        ),
                      ),
                    ),
                    Container(
                      width: 12,
                      height: 12,
                      decoration: const BoxDecoration(
                        color: Color(0xFF141B2B),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),

                // Route Texts
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'نقطة الانطلاق',
                        style: TextStyle(
                          color: Color(0xFF6B7280),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        upcoming.pickupPoint,
                        style: const TextStyle(
                          color: Color(0xFF141B2B),
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'الوجهة والوصول',
                        style: TextStyle(
                          color: Color(0xFF6B7280),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        upcoming.dropoffPoint,
                        style: const TextStyle(
                          color: Color(0xFF141B2B),
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // Seat Counter & Occupancy State ("٣ من ٤ كراسي محجوزة" + "باقي كرسي!")
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF9F9FF),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Dynamic seat indicators based on total and booked seats
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(
                        upcoming.totalSeats,
                        (index) => Padding(
                          padding: const EdgeInsets.only(left: 2),
                          child: Icon(
                            index < upcoming.bookedSeats
                                ? Icons.event_seat_rounded
                                : Icons.event_seat_outlined,
                            color: index < upcoming.bookedSeats
                                ? const Color(0xFF3525CD)
                                : const Color(0xFFC7C4D8),
                            size: 16,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${upcoming.bookedSeats == 3 ? "٣" : upcoming.bookedSeats} من ${upcoming.totalSeats == 4 ? "٤" : upcoming.totalSeats} كراسي محجوزة',
                      style: const TextStyle(
                        color: Color(0xFF141B2B),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                if (upcoming.totalSeats - upcoming.bookedSeats > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFE083),
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.airline_seat_recline_normal_rounded,
                          color: Color(0xFF231B00),
                          size: 13,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          upcoming.totalSeats - upcoming.bookedSeats == 1
                              ? 'باقي كرسي!'
                              : 'باقي ${upcoming.totalSeats - upcoming.bookedSeats} كراسي!',
                          style: const TextStyle(
                            color: Color(0xFF231B00),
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

          const SizedBox(height: 10),

          // Confirmed Passengers Cluster
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'الركاب المؤكدين:',
                style: TextStyle(
                  color: Color(0xFF6B7280),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Flexible(
                child: Text(
                  upcoming.confirmedPassengers.join('، '),
                  style: const TextStyle(
                    color: Color(0xFF464555),
                    fontSize: 12,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Quick CTAs
          Container(
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFE1E8FD),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('فتح إدارة الرحلة وتفاصيل الركاب...'),
                      duration: Duration(seconds: 1),
                    ),
                  );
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
                            Icons.people_outline_rounded,
                            color: Color(0xFF3525CD),
                            size: 18,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'إدارة الرحلة وتفاصيل الركاب',
                            style: TextStyle(
                              color: Color(0xFF3525CD),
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
          ),

          const SizedBox(height: 6),

          Center(
            child: TextButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تعديل الميعاد أو خط السير'),
                    duration: Duration(seconds: 1),
                  ),
                );
              },
              icon: const Icon(
                Icons.edit_calendar_rounded,
                color: Color(0xFF6B7280),
                size: 14,
              ),
              label: const Text(
                'تعديل الميعاد أو خط السير',
                style: TextStyle(
                  color: Color(0xFF6B7280),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 5. Quick Financial Glance Widget ("ملخص أسبوعي سريع" + 3 metrics + Goal Progress)
  Widget _buildFinancialGlanceWidget(BuildContext context, CaptainHomeState state) {
    final fin = state.financialSummary;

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
          // Header: "ملخص أسبوعي سريع" + "+١٨٪"
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE9EDFF),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.account_balance_wallet_rounded,
                        color: Color(0xFF3525CD),
                        size: 16,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'ملخص أسبوعي سريع',
                    style: TextStyle(
                      color: Color(0xFF141B2B),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF22C55E).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.arrow_upward_rounded,
                      color: Color(0xFF22C55E),
                      size: 12,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      '+${fin.weeklyGrowthPercentage == 18 ? "١٨" : fin.weeklyGrowthPercentage}٪',
                      style: const TextStyle(
                        color: Color(0xFF22C55E),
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

          // Mini Metrics Strip (3 Columns)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F3FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                // Col 1: إيراد الأسبوع
                Expanded(
                  child: Column(
                    children: [
                      const Text(
                        'إيراد الأسبوع',
                        style: TextStyle(
                          color: Color(0xFF6B7280),
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${fin.weeklyRevenue == 850 ? "٨٥٠" : fin.weeklyRevenue} ج.م',
                        style: const TextStyle(
                          color: Color(0xFF141B2B),
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 1,
                  height: 28,
                  color: const Color(0xFFD1D5DB),
                ),
                // Col 2: عمولة سِكّة (١٠٪)
                Expanded(
                  child: Column(
                    children: [
                      const Text(
                        'عمولة سِكّة (١٠٪)',
                        style: TextStyle(
                          color: Color(0xFF6B7280),
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${fin.commissionAmount == 85 ? "٨٥" : fin.commissionAmount} ج.م',
                        style: const TextStyle(
                          color: Color(0xFF6B7280),
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 1,
                  height: 28,
                  color: const Color(0xFFD1D5DB),
                ),
                // Col 3: صافي أرباحك
                Expanded(
                  child: Column(
                    children: [
                      const Text(
                        'صافي أرباحك',
                        style: TextStyle(
                          color: Color(0xFF22C55E),
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${fin.netEarnings == 765 ? "٧٦٥" : fin.netEarnings} ج.م',
                        style: const TextStyle(
                          color: Color(0xFF22C55E),
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Progress Indicator toward Weekly Gas Goal
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'تغطية مصاريف بنزين الأسبوع (الهدف ${fin.gasGoal == 1000 ? "١٠٠٠" : fin.gasGoal} ج.م)',
                  style: const TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 11,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${(fin.gasGoalProgress * 100).round() == 76 ? "٧٦" : (fin.gasGoalProgress * 100).round()}٪',
                style: const TextStyle(
                  color: Color(0xFF3525CD),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(9999),
            child: LinearProgressIndicator(
              value: fin.gasGoalProgress,
              minHeight: 6,
              backgroundColor: const Color(0xFFE9EDFF),
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF3525CD)),
            ),
          ),

          const SizedBox(height: 12),

          // Bottom Link: "تفاصيل الإيرادات والمحفظة"
          Align(
            alignment: Alignment.centerLeft,
            child: InkWell(
              borderRadius: BorderRadius.circular(4),
              onTap: () {
                try {
                  context.push(AppRoutes.captainEarnings);
                } catch (_) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('فتح تفاصيل الإيرادات والمحفظة...'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                }
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text(
                      'تفاصيل الإيرادات والمحفظة',
                      style: TextStyle(
                        color: Color(0xFF3525CD),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: Color(0xFF3525CD),
                      size: 11,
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

  /// 6. Quick Rules & Tips Pill ("تذكير سِكّة الذكي")
  Widget _buildSmartReminderPill() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFE1E8FD).withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: Color(0xFFFFE083),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(
                Icons.lightbulb_outline_rounded,
                color: Color(0xFF231B00),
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
                  'تذكير سِكّة الذكي',
                  style: TextStyle(
                    color: Color(0xFF141B2B),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'التزامك بنقطة الالتقاء الرئيسية على الطريق السريع بيوفر وقتك ووقت الركاب وبيقلل الزحمة.',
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

  /// 7. Bottom Navigation Bar (الرئيسية, رحلاتي, إيراداتي, الإشعارات, حسابي)
  Widget _buildBottomNavigationBar(BuildContext context, CaptainHomeState state) {
    return Container(
      height: 64,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildNavItem(
              context,
              index: 0,
              label: 'الرئيسية',
              icon: Icons.home_rounded,
              isSelected: state.selectedNavIndex == 0,
            ),
          ),
          Expanded(
            child: _buildNavItem(
              context,
              index: 1,
              label: 'رحلاتي',
              icon: Icons.directions_car_rounded,
              isSelected: state.selectedNavIndex == 1,
            ),
          ),
          Expanded(
            child: _buildNavItem(
              context,
              index: 2,
              label: 'إيراداتي',
              icon: Icons.account_balance_wallet_rounded,
              isSelected: state.selectedNavIndex == 2,
            ),
          ),
          Expanded(
            child: _buildNavItem(
              context,
              index: 3,
              label: 'حسابي',
              icon: Icons.person_rounded,
              isSelected: state.selectedNavIndex == 3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required int index,
    required String label,
    required IconData icon,
    required bool isSelected,
  }) {
    final Color color = isSelected ? const Color(0xFF3525CD) : const Color(0xFF464555);

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () async {
        context.read<CaptainHomeCubit>().selectNavTab(index);
        if (index == 1) {
          try {
            await context.push(AppRoutes.myRides, extra: true);
            if (context.mounted) {
              context.read<CaptainHomeCubit>().loadCaptainData();
            }
          } catch (_) {}
        } else if (index == 2) {
          try {
            context.push(AppRoutes.captainEarnings);
          } catch (_) {}
        } else if (index == 3) {
          try {
            context.push(AppRoutes.profile);
          } catch (_) {}
        }
      },
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  color: color,
                  size: 22,
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
