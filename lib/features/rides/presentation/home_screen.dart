import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/router/app_router.dart';
import '../../../core/storage/app_preferences.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/egyptian_locations.dart';
import '../../auth/logic/auth_cubit.dart';
import '../../profile/logic/profile_cubit.dart';
import '../../profile/presentation/widgets/captain_verification_dialog.dart';
import '../logic/passenger_home_cubit.dart';
import '../logic/passenger_home_state.dart';

/// Screen: 01 — Passenger Home (رايح فين؟)
/// Figma node id: 21:1854
/// Uses PassengerHomeCubit for reactive BLoC/Cubit state management.
class HomeScreen extends StatelessWidget {
  final PassengerHomeCubit? cubit;

  const HomeScreen({super.key, this.cubit});

  @override
  Widget build(BuildContext context) {
    if (cubit != null) {
      return BlocProvider.value(
        value: cubit!,
        child: const _HomeScreenView(),
      );
    }
    return BlocProvider(
      create: (_) => PassengerHomeCubit(),
      child: const _HomeScreenView(),
    );
  }
}

class _HomeScreenView extends StatefulWidget {
  const _HomeScreenView();

  @override
  State<_HomeScreenView> createState() => _HomeScreenViewState();
}

class _HomeScreenViewState extends State<_HomeScreenView> {
  final TextEditingController _destinationController = TextEditingController();

  // Cairo Maadi coordinates for OpenStreetMap preview
  static const LatLng _maadiLocation = LatLng(29.9602, 31.2569);

  @override
  void dispose() {
    _destinationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PassengerHomeCubit, PassengerHomeState>(
      listenWhen: (previous, current) =>
          previous.destinationQuery != current.destinationQuery,
      listener: (context, state) {
        if (_destinationController.text != state.destinationQuery) {
          _destinationController.text = state.destinationQuery;
        }
      },
      child: BlocBuilder<PassengerHomeCubit, PassengerHomeState>(
        builder: (context, state) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              backgroundColor: const Color(0xFFF8FAFC),
              body: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    _buildTopHeader(),
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildGreetingSection(),
                            const SizedBox(height: 16),
                            _buildTripSearchCard(context, state),
                            const SizedBox(height: 16),
                            _buildUpcomingRideCard(state),
                            const SizedBox(height: 20),
                            _buildPreviousRidesSection(state),
                            const SizedBox(height: 16),
                            _buildValuePropositionCard(),
                            const SizedBox(height: 16),
                            _buildActiveRidesMapSection(),
                            const SizedBox(height: 32),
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
      ),
    );
  }

  /// 1. Top Header (Logo + Brand + Profile & Notifications)
  Widget _buildTopHeader() {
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
          // Right (RTL start): Sikka Logo and Title
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/sikka_logo.png',
                height: 32,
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
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'سِكّة',
                    style: TextStyle(
                      color: Color(0xFF3525CD),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    'Home',
                    style: TextStyle(
                      color: Color(0xFF6B7280),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Left (RTL end): Role Switcher & Notification action
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Switch to Captain Pill
              InkWell(
                borderRadius: BorderRadius.circular(9999),
                onTap: () async {
                  try {
                    final profileCubit = ProfileCubit();
                    final isVerified = await profileCubit.checkCaptainVerified();
                    if (!mounted) return;
                    if (!isVerified) {
                      showCaptainNotVerifiedDialog(
                        context,
                        onProceed: () {
                          if (mounted) {
                            try {
                              context.go(AppRoutes.captainHome);
                            } catch (_) {}
                          }
                        },
                      );
                    } else {
                      final user = AppPreferences.savedUser ?? AuthCubit.currentUserSession;
                      if (user != null) {
                        final updated = user.copyWith(role: 'captain');
                        await AppPreferences.saveUser(updated);
                        AuthCubit.currentUserSession = updated;
                      }
                      if (mounted) {
                        try {
                          context.go(AppRoutes.captainHome);
                        } catch (_) {}
                      }
                    }
                  } catch (_) {
                    if (mounted) {
                      showCaptainNotVerifiedDialog(
                        context,
                        onProceed: () {
                          if (mounted) {
                            try {
                              context.go(AppRoutes.captainHome);
                            } catch (_) {}
                          }
                        },
                      );
                    }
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
                        'كابتن',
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
                      width: 38,
                      height: 38,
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

  /// 2. Greeting Section with Live Cairo status pill
  Widget _buildGreetingSection() {
    final user = AuthCubit.currentUserSession ?? AppPreferences.savedUser;
    final firstName = (user?.fullName ?? '').trim().split(' ').firstWhere((s) => s.isNotEmpty, orElse: () => '');
    final greetingText = firstName.isNotEmpty ? 'صباح الخير يا $firstName 👋' : 'صباح الخير يا أحمد 👋';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                greetingText,
                style: const TextStyle(
                  color: Color(0xFF141B2B),
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            // Live Status Pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFE9EDFF),
                borderRadius: BorderRadius.circular(9999),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 1,
                    offset: const Offset(0, 1),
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
                  const SizedBox(width: 4),
                  const Text(
                    'مباشر بالقاهرة',
                    style: TextStyle(
                      color: Color(0xFF464555),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'رايح فين النهاردة؟ نفس السِكّة، نوصل سوا وبأوفر تكلفة.',
          style: TextStyle(
            color: Color(0xFF6B7280),
            fontSize: 14,
            fontWeight: FontWeight.normal,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  /// 3. Trip Search Card (Pickup, Destination, Quick chips, CTA Button)
  Widget _buildTripSearchCard(BuildContext context, PassengerHomeState state) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Inputs container with vertical connecting line
          Stack(
            children: [
              // Vertical divider line between pickup and destination dots
              Positioned(
                top: 28,
                bottom: 28,
                right: 18,
                child: Container(
                  width: 2,
                  color: const Color(0xFFC3C0FF),
                ),
              ),
              Column(
                children: [
                  // Pickup location row
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F3FF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        // Blue Dot Icon Indicator
                        Container(
                          width: 28,
                          height: 28,
                          decoration: const BoxDecoration(
                            color: Color(0xFF3525CD),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Label & Value
                        Expanded(
                          child: InkWell(
                            onTap: () => _showPickupPickerModal(context),
                            borderRadius: BorderRadius.circular(8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'موقع الانطلاق',
                                  style: TextStyle(
                                    color: Color(0xFF6B7280),
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  state.pickupQuery,
                                  style: const TextStyle(
                                    color: Color(0xFF141B2B),
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Swap button
                        IconButton(
                          icon: const Icon(Icons.swap_vert_rounded, color: Color(0xFF3525CD), size: 18),
                          tooltip: 'تبديل',
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () {
                            context.read<PassengerHomeCubit>().swapQueries();
                          },
                        ),
                        const SizedBox(width: 8),
                        // GPS Location Action Button
                        InkWell(
                          onTap: () {
                            context.read<PassengerHomeCubit>().updatePickupQuery('المعادي — محطة المترو');
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('تم تحديد موقعك الحالي 📍', style: TextStyle(fontFamily: 'Cairo')),
                                duration: Duration(seconds: 1),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(99),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.04),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.my_location_rounded,
                              color: Color(0xFF4F46E5),
                              size: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Destination location row
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F3FF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        // Yellow Location Pin Indicator
                        Container(
                          width: 28,
                          height: 28,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFFE083),
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.location_on_rounded,
                              color: Color(0xFF231B00),
                              size: 16,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Label & Input
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'رايح فين؟',
                                style: TextStyle(
                                  color: Color(0xFF6B7280),
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              TextField(
                                controller: _destinationController,
                                onChanged: (val) {
                                  context
                                      .read<PassengerHomeCubit>()
                                      .updateDestinationQuery(val);
                                },
                                decoration: const InputDecoration(
                                  hintText:
                                      'اكتب وجهتك (مثلاً: التجمع الخامس، زايد...)',
                                  hintStyle: TextStyle(
                                    color: Color(0xFF777587),
                                    fontSize: 13,
                                  ),
                                  isDense: true,
                                  contentPadding: EdgeInsets.zero,
                                  border: InputBorder.none,
                                ),
                                style: const TextStyle(
                                  color: Color(0xFF141B2B),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Search icon button opens Egypt-wide destination picker
                        IconButton(
                          icon: const Icon(
                            Icons.search_rounded,
                            color: Color(0xFF3525CD),
                            size: 20,
                          ),
                          tooltip: 'بحث في محافظات مصر',
                          onPressed: () => _showDestinationPickerModal(context),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Quick Destination Chips across Egypt
          SizedBox(
            height: 32,
            child: ListView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              children: [
                _buildQuickChip(context, '🚗', 'الشيخ زايد',
                    state.selectedQuickChip == 'الشيخ زايد'),
                const SizedBox(width: 8),
                _buildQuickChip(context, '📍', 'مصر الجديدة',
                    state.selectedQuickChip == 'مصر الجديدة'),
                const SizedBox(width: 8),
                _buildQuickChip(context, '🌊', 'الإسكندرية',
                    state.selectedQuickChip == 'الإسكندرية'),
                const SizedBox(width: 8),
                _buildQuickChip(context, '🏛️', 'المنصورة',
                    state.selectedQuickChip == 'المنصورة'),
                const SizedBox(width: 8),
                _buildQuickChip(context, '📍', 'طنطا',
                    state.selectedQuickChip == 'طنطا'),
                const SizedBox(width: 8),
                _buildQuickChip(context, '🏙️', 'التجمع الخامس',
                    state.selectedQuickChip == 'التجمع الخامس'),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Primary CTA Button: دور على رحلة
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFF4F46E5),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF4F46E5).withValues(alpha: 0.3),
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
                  context.push(
                    AppRoutes.requestRide,
                    extra: {
                      'pickup': state.pickupQuery,
                      'dropoff': state.destinationQuery.isEmpty ? 'التجمع الخامس — كونكورد بلازا' : state.destinationQuery,
                    },
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(
                      Icons.arrow_back_rounded, // Points forward in RTL
                      color: Colors.white,
                      size: 18,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'دور على رحلة',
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

  Widget _buildQuickChip(
      BuildContext context, String emoji, String title, bool isSelected) {
    return InkWell(
      borderRadius: BorderRadius.circular(9999),
      onTap: () {
        context.read<PassengerHomeCubit>().selectQuickDestination(title);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFC3C0FF) : const Color(0xFFE1E8FD),
          borderRadius: BorderRadius.circular(9999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 12)),
            const SizedBox(width: 6),
            Text(
              title,
              style: const TextStyle(
                color: Color(0xFF141B2B),
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 4. Upcoming Confirmed Ride Card (رحلتك القادمة)
  Widget _buildUpcomingRideCard(PassengerHomeState state) {
    final ride = state.upcomingRide;
    if (ride == null) {
      return Container(
        padding: const EdgeInsets.all(16),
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
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: Color(0xFFF1F3FF),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.directions_car_filled_rounded,
                color: Color(0xFF4F46E5),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'رحلتك القادمة',
                    style: TextStyle(
                      color: Color(0xFF141B2B),
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'لا توجد رحلات قادمة مؤكدة حالياً • ابدأ بالبحث واحجز مقعدك',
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
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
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
          // Header Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Car Icon Badge
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.directions_car_filled_rounded,
                  color: Color(0xFF4F46E5),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),

              // Title, Status & Destination
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        const Text(
                          'رحلتك القادمة',
                          style: TextStyle(
                            color: Color(0xFF141B2B),
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        // Confirmed Status Pill
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF22C55E),
                            borderRadius: BorderRadius.circular(9999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 10,
                              ),
                              SizedBox(width: 2),
                              Text(
                                'مؤكدة',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          color: Color(0xFF464555),
                          fontSize: 14,
                        ),
                        children: [
                          TextSpan(text: '${ride.departureTime} إلى '),
                          TextSpan(
                            text: ride.to,
                            style: const TextStyle(
                              color: Color(0xFF141B2B),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Action Arrow Button (to ride details)
              InkWell(
                borderRadius: BorderRadius.circular(9999),
                onTap: () {
                  try {
                    context.push(AppRoutes.rideDetails);
                  } catch (_) {}
                },
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: Color(0xFF3525CD),
                    size: 14,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Captain & Vehicle Info
          Row(
            children: [
              // Captain Avatar
              Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                  color: Color(0xFFE2DFFF),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person,
                  size: 14,
                  color: Color(0xFF3525CD),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                ride.captainName,
                style: const TextStyle(
                  color: Color(0xFF141B2B),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  '• ${ride.carModel} (${ride.carPlate})',
                  style: const TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 12,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 5. Previous Rides Section (سِكك سابقة)
  Widget _buildPreviousRidesSection(PassengerHomeState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: const [
                Icon(
                  Icons.history_rounded,
                  color: Color(0xFF141B2B),
                  size: 18,
                ),
                SizedBox(width: 6),
                Text(
                  'سِكك سابقة',
                  style: TextStyle(
                    color: Color(0xFF141B2B),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            InkWell(
              borderRadius: BorderRadius.circular(4),
              onTap: () {
                try {
                  context.push(AppRoutes.requestRide);
                } catch (_) {}
              },
              child: const Text(
                'عرض السجل',
                style: TextStyle(
                  color: Color(0xFF3525CD),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        if (state.previousRides.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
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
            child: const Row(
              children: [
                Icon(Icons.history_toggle_off_rounded, color: Color(0xFF94A3B8), size: 24),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'لا توجد رحلات سابقة بعد • رحلاتك المكتملة هتظهر هنا تلقائياً',
                    style: TextStyle(
                      color: Color(0xFF6B7280),
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          for (final prev in state.previousRides) ...[
            _buildPreviousRideCard(
              from: 'نقطة الانطلاق',
              to: prev.destination,
              actionTitle: 'حجز تاني',
              actionBg: const Color(0xFFE2DFFF),
              actionTextColor: const Color(0xFF3525CD),
              metaInfo: prev.date,
              priceInfo: '${prev.fare} ج.م',
              metaIcon: Icons.directions_car_rounded,
            ),
            const SizedBox(height: 10),
          ],
      ],
    );
  }

  Widget _buildPreviousRideCard({
    required String from,
    required String to,
    required String actionTitle,
    required Color actionBg,
    required Color actionTextColor,
    required String metaInfo,
    required String priceInfo,
    IconData? metaIcon,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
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
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Route
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        from,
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
                        Icons.arrow_back_rounded, // RTL directional arrow
                        size: 14,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                    Flexible(
                      child: Text(
                        to,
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
              // Action Pill Button
              InkWell(
                borderRadius: BorderRadius.circular(9999),
                onTap: () {
                  try {
                    context.push(AppRoutes.requestRide);
                  } catch (_) {}
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: actionBg,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  child: Text(
                    actionTitle,
                    style: TextStyle(
                      color: actionTextColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Divider(height: 1, thickness: 0.5, color: Color(0xFFF1F3FF)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    if (metaIcon != null) ...[
                      Icon(metaIcon, size: 14, color: const Color(0xFF3525CD)),
                      const SizedBox(width: 4),
                    ],
                    Flexible(
                      child: Text(
                        metaInfo,
                        style: TextStyle(
                          color: metaIcon != null ? const Color(0xFF3525CD) : const Color(0xFF6B7280),
                          fontSize: 12,
                          fontWeight: metaIcon != null ? FontWeight.w600 : FontWeight.normal,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                priceInfo,
                style: const TextStyle(
                  color: Color(0xFF141B2B),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 6. Value Proposition Card ("سِكّة مش تاكسي!")
  Widget _buildValuePropositionCard() {
    return Container(
      padding: const EdgeInsets.all(16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Yellow Handshake Icon Container
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFFFE083),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Icon(
                Icons.people_alt_rounded,
                color: Color(0xFF231B00),
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: 14),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'سِكّة مش تاكسي!',
                  style: TextStyle(
                    color: Color(0xFF141B2B),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'بنتشارك في مسار الرحلة وتكلفتها الحقيقية عشان نوصل بأمان، راحة، وصحبة لطيفة 🤝',
                  style: TextStyle(
                    color: Color(0xFF6B7280),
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

  /// 7. Active Rides Map Preview with OpenStreetMap (flutter_map)
  Widget _buildActiveRidesMapSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE9EDFF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Expanded(
                child: Text(
                  'رحلات نشطة في محيط المعادي',
                  style: TextStyle(
                    color: Color(0xFF141B2B),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: 8),
              Text(
                'تحديث فوري',
                style: TextStyle(
                  color: Color(0xFF3525CD),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // OpenStreetMap Container
          Container(
            height: 120,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 2,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Stack(
                children: [
                  // OpenStreetMap FlutterMap
                  FlutterMap(
                    options: const MapOptions(
                      initialCenter: _maadiLocation,
                      initialZoom: 13.0,
                      interactionOptions: InteractionOptions(
                        flags: InteractiveFlag.none,
                      ),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.sikka.app',
                      ),
                      // Active captain markers
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: const LatLng(29.9620, 31.2590),
                            width: 28,
                            height: 28,
                            child: Container(
                              decoration: const BoxDecoration(
                                color: Color(0xFF3525CD),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.directions_car_filled_rounded,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                          Marker(
                            point: const LatLng(29.9570, 31.2520),
                            width: 28,
                            height: 28,
                            child: Container(
                              decoration: const BoxDecoration(
                                color: Color(0xFF4F46E5),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.directions_car_filled_rounded,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                          Marker(
                            point: const LatLng(29.9650, 31.2500),
                            width: 28,
                            height: 28,
                            child: Container(
                              decoration: const BoxDecoration(
                                color: Color(0xFF22C55E),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.directions_car_filled_rounded,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  // Map Dark Overlay tint
                  Container(
                    color: const Color(0xFF293040).withValues(alpha: 0.15),
                  ),

                  // Center Floating Live Info Pill
                  Center(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.95),
                        borderRadius: BorderRadius.circular(9999),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            blurRadius: 8,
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
                          Flexible(
                            child: const Text(
                              '١٤ كابتن متجهين للتجمع وأكتوبر الآن',
                              style: TextStyle(
                                color: Color(0xFF141B2B),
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
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 8. Bottom Navigation Bar (3 items: الرئيسية، رحلاتي، حسابي)
  Widget _buildBottomNavigationBar(BuildContext context, PassengerHomeState state) {
    return Container(
      height: 64,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(
            context: context,
            state: state,
            index: 0,
            icon: Icons.home_rounded,
            label: 'الرئيسية',
          ),
          _buildNavItem(
            context: context,
            state: state,
            index: 1,
            icon: Icons.directions_car_filled_outlined,
            label: 'رحلاتي',
          ),
          _buildNavItem(
            context: context,
            state: state,
            index: 2,
            icon: Icons.person_outline_rounded,
            label: 'حسابي',
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required BuildContext context,
    required PassengerHomeState state,
    required int index,
    required IconData icon,
    required String label,
    bool hasBadge = false,
  }) {
    final bool isSelected = state.currentNavIndex == index;
    final Color itemColor = isSelected ? const Color(0xFF4F46E5) : const Color(0xFF464555);

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () {
        context.read<PassengerHomeCubit>().changeNavIndex(index);
        if (index == 1) {
          try {
            context.push(AppRoutes.myRides);
          } catch (_) {}
        } else if (index == 2) {
          try {
            context.push(AppRoutes.profile);
          } catch (_) {}
        }
      },
      child: SizedBox(
        width: 60,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  icon,
                  color: itemColor,
                  size: 22,
                ),
                if (hasBadge)
                  Positioned(
                    top: -2,
                    right: -2,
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
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: itemColor,
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPickupPickerModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        String filter = '';
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final filtered = EgyptianLocations.searchLocations(filter);

            return Directionality(
              textDirection: TextDirection.rtl,
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
                  left: 16,
                  right: 16,
                  top: 16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'اختر نقطة الانطلاق في مصر',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF141B2B),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      onChanged: (val) => setSheetState(() => filter = val.trim()),
                      decoration: InputDecoration(
                        hintText: 'ابحث في أي محافظة أو شارع (القاهرة، الإسكندرية، طنطا...)',
                        prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF3525CD)),
                        filled: true,
                        fillColor: const Color(0xFFF1F5F9),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.45),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: filtered.length + (filter.isNotEmpty ? 1 : 0),
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (_, index) {
                          if (filter.isNotEmpty && index == 0) {
                            return ListTile(
                              leading: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFE9EDFF),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.add_location_alt_rounded, color: Color(0xFF3525CD), size: 18),
                              ),
                              title: Text('تحديد: "$filter" في مصر', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF3525CD))),
                              subtitle: const Text('نقطة انطلاق مخصصة بأي مكان في مصر', style: TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
                              onTap: () {
                                context.read<PassengerHomeCubit>().updatePickupQuery(filter);
                                Navigator.pop(ctx);
                              },
                            );
                          }

                          final actualIndex = filter.isNotEmpty ? index - 1 : index;
                          final loc = filtered[actualIndex];
                          return ListTile(
                            leading: const Icon(Icons.location_on_rounded, color: Color(0xFF3525CD)),
                            title: Text(loc.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            subtitle: Text('${loc.area} • ${loc.governorate}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                            onTap: () {
                              context.read<PassengerHomeCubit>().updatePickupQuery(loc.title);
                              Navigator.pop(ctx);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showDestinationPickerModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        String filter = '';
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final filtered = EgyptianLocations.searchLocations(filter);

            return Directionality(
              textDirection: TextDirection.rtl,
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
                  left: 16,
                  right: 16,
                  top: 16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'اختر وجهتك في أي مكان بمصر',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF141B2B),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      onChanged: (val) => setSheetState(() => filter = val.trim()),
                      decoration: InputDecoration(
                        hintText: 'ابحث عن وجهتك (الإسكندرية، المنصورة، زايد، التجمع...)',
                        prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF3525CD)),
                        filled: true,
                        fillColor: const Color(0xFFF1F5F9),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.45),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: filtered.length + (filter.isNotEmpty ? 1 : 0),
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (_, index) {
                          if (filter.isNotEmpty && index == 0) {
                            return ListTile(
                              leading: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFFFF7ED),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.flag_rounded, color: Color(0xFFEA580C), size: 18),
                              ),
                              title: Text('تحديد: "$filter" في مصر', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFFEA580C))),
                              subtitle: const Text('وجهة مخصصة في أي مكان بمصر', style: TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
                              onTap: () {
                                context.read<PassengerHomeCubit>().updateDestinationQuery(filter);
                                Navigator.pop(ctx);
                              },
                            );
                          }

                          final actualIndex = filter.isNotEmpty ? index - 1 : index;
                          final loc = filtered[actualIndex];
                          return ListTile(
                            leading: const Icon(Icons.location_on_rounded, color: Color(0xFFEA580C)),
                            title: Text(loc.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            subtitle: Text('${loc.area} • ${loc.governorate}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                            onTap: () {
                              context.read<PassengerHomeCubit>().updateDestinationQuery(loc.title);
                              Navigator.pop(ctx);
                            },
                          );
                        },
                      ),
                    ),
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
