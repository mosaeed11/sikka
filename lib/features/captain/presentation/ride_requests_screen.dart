import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../logic/ride_requests_cubit.dart';
import '../logic/ride_requests_state.dart';

/// Screen 7: Ride Requests (طلبات الركوب) — Captain operational queue
/// Matches Figma Node: 21:2539 ("04 — Ride Requests (طلبات الركوب)")
/// Uses RideRequestsCubit for reactive BLoC/Cubit state management.
class RideRequestsScreen extends StatelessWidget {
  final RideRequestsCubit? cubit;

  const RideRequestsScreen({super.key, this.cubit});

  @override
  Widget build(BuildContext context) {
    if (cubit != null) {
      return BlocProvider.value(
        value: cubit!,
        child: const _RideRequestsView(),
      );
    }
    return BlocProvider(
      create: (_) => RideRequestsCubit(),
      child: const _RideRequestsView(),
    );
  }
}

class _RideRequestsView extends StatelessWidget {
  const _RideRequestsView();

  String _toArabicDigits(int number) {
    return _toArabicCount(number, minWidth: 2);
  }

  String _toArabicCount(int number, {int minWidth = 1}) {
    const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    final s = minWidth > 1 ? number.toString().padLeft(minWidth, '0') : number.toString();
    return s.split('').map((char) {
      final val = int.tryParse(char);
      return val != null ? arabicDigits[val] : char;
    }).join();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RideRequestsCubit, RideRequestsState>(
      builder: (context, state) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: const Color(0xFFF8FAFC),
            body: SafeArea(
              child: Column(
                children: [
                  // 1. Top Navigation Bar (Header)
                  _buildTopHeader(context),

                  // Scrollable Request Queue Body
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // 2. Active Route Context Sub-header Banner
                          _buildActiveRouteBanner(state),

                          const SizedBox(height: 16),

                          // 3. SECTION 1: Urgent 10-Second Live Incoming Request Card (or clean empty state)
                          if (state.hasPendingRequest)
                            _buildUrgentLiveRequestCard(context, state)
                          else
                            _buildEmptyIncomingRequestsCard(),

                          if (state.queuedPassengerName.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            // 4. SECTION 2: Pending / Queued Request Card
                            _buildPendingQueuedRequestCard(state),
                          ],

                          const SizedBox(height: 16),

                          // 5. SECTION 3: Current Ride Seat Status Tracker
                          _buildSeatOccupancyTrackerCard(state),

                          const SizedBox(height: 16),

                          // 6. SECTION 4: System Rule & Transparency Notice
                          _buildSystemRuleTransparencyNotice(),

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
          // Right: Back Button + Sikka Logo + Title
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Back Button
              InkWell(
                borderRadius: BorderRadius.circular(9999),
                onTap: () {
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  }
                },
                child: Container(
                  width: 40,
                  height: 40,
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

              const SizedBox(width: 10),

              // App Logo
              Image.asset(
                'assets/images/sikka_logo.png',
                height: 28,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Text(
                  'سِكّة',
                  style: TextStyle(
                    color: Color(0xFF3525CD),
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(width: 8),

              // Title
              const Text(
                'طلبات الركوب',
                style: TextStyle(
                  color: Color(0xFF141B2B),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          // Left: Captain Profile Circle
          Container(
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
        ],
      ),
    );
  }

  /// 2. Active Route Context Sub-header Banner
  Widget _buildActiveRouteBanner(RideRequestsState state) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFE1E8FD).withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Right: Car icon + Trip Details
          Expanded(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFF3525CD).withValues(alpha: 0.1),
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
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'رحلة اليوم الحالية',
                        style: TextStyle(
                          color: Color(0xFF6B7280),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        state.rideTitle,
                        style: const TextStyle(
                          color: Color(0xFF141B2B),
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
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

          // Left: Live Status Pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(9999),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 2,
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
                const SizedBox(width: 6),
                const Text(
                  'مباشر الآن',
                  style: TextStyle(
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
    );
  }

  Widget _buildEmptyIncomingRequestsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.hourglass_empty_rounded,
            size: 36,
            color: Color(0xFF3525CD),
          ),
          SizedBox(height: 10),
          Text(
            'لا توجد طلبات ركوب فورية حالياً',
            style: TextStyle(
              color: Color(0xFF141B2B),
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 4),
          Text(
            'ستظهر هنا طلبات الركاب فور إرسالها على رحلتك النشطة.',
            style: TextStyle(
              color: Color(0xFF6B7280),
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// 3. SECTION 1: Urgent 10-Second Live Incoming Request Card
  Widget _buildUrgentLiveRequestCard(BuildContext context, RideRequestsState state) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // A. Urgent Countdown Top Header Strip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: const Color(0xFFF59E0B).withValues(alpha: 0.15),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Right: Timer Icon + Countdown
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.timer_rounded,
                        color: Color(0xFF4E3E00),
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        state.isAccepted
                            ? 'تم قبول الراكب بنجاح'
                            : state.isRejected
                                ? 'تم رفض الطلب'
                                : 'باقي ${_toArabicDigits(state.secondsLeft)} ثواني للرد',
                        style: const TextStyle(
                          color: Color(0xFF4E3E00),
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(width: 12),

                  // Left: Instant Request Pill Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFE083),
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    child: const Text(
                      'طلب فوري',
                      style: TextStyle(
                        color: Color(0xFF231B00),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // B. Visual Progress Bar Strip
          Container(
            height: 6,
            color: const Color(0xFFE9EDFF),
            alignment: Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: (state.secondsLeft / 10).clamp(0.0, 1.0),
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFFF59E0B),
                ),
              ),
            ),
          ),

          // C. Card Content Body
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Passenger Profile Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Right: Avatar with verified badge + Name + Rating
                    Expanded(
                      child: Row(
                        children: [
                          // Avatar Stack with green verified checkmark
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: 56,
                                height: 56,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFE2DFFF),
                                  shape: BoxShape.circle,
                                ),
                                child: ClipOval(
                                  child: Image.asset(
                                    'assets/images/passenger_avatar.png',
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) =>
                                        const Center(
                                      child: Icon(
                                        Icons.person_rounded,
                                        color: Color(0xFF3525CD),
                                        size: 32,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: -2,
                                left: -2,
                                child: Container(
                                  width: 20,
                                  height: 20,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF22C55E),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.check_rounded,
                                      color: Colors.white,
                                      size: 14,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(width: 12),

                          // Name, Verification Pill & Rating
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      state.requestPassengerName.isNotEmpty
                                          ? state.requestPassengerName
                                          : 'راكب سِكّة',
                                      style: const TextStyle(
                                        color: Color(0xFF141B2B),
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF22C55E)
                                            .withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: const Text(
                                        'موثّق بالهوية ✓',
                                        style: TextStyle(
                                          color: Color(0xFF22C55E),
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: AlignmentDirectional.centerStart,
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.star_rounded,
                                        color: Color(0xFFF59E0B),
                                        size: 15,
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        state.requestPassengerRating.toStringAsFixed(2),
                                        style: const TextStyle(
                                          color: Color(0xFF141B2B),
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Text(
                                        '· راكب موثق',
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
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 8),

                    // Left: Requested Seats Pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2DFFF),
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.event_seat_rounded,
                            color: Color(0xFF3525CD),
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            state.requestSeats == 1
                                ? 'مقعد واحد (١)'
                                : '${_toArabicCount(state.requestSeats)} مقاعد',
                            style: const TextStyle(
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

                const SizedBox(height: 14),

                // 2. Route Details Panel (Route-First Spine)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F3FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      // Match Quality Header Pill
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFF22C55E)
                                  .withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(9999),
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Icon(
                                    Icons.check_circle_rounded,
                                    color: Color(0xFF22C55E),
                                    size: 13,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'تطابق مسار ٩٦٪ • نفس السِكّة',
                                    style: TextStyle(
                                      color: Color(0xFF22C55E),
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const Text(
                            '٠ كم انحراف عن طريقك',
                            style: TextStyle(
                              color: Color(0xFF6B7280),
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // Connected Waypoints Spine
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Waypoint Line Spine
                          Column(
                            children: [
                              Container(
                                width: 14,
                                height: 14,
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
                                color: const Color(0xFFD1D5DB),
                              ),
                              Container(
                                width: 14,
                                height: 14,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF141B2B),
                                  borderRadius: BorderRadius.circular(3),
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
                            ],
                          ),

                          const SizedBox(width: 10),

                          // Waypoint Labels
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Pickup
                                const Text(
                                  'نقطة الركوب',
                                  style: TextStyle(
                                    color: Color(0xFF6B7280),
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  state.requestPickup.isNotEmpty
                                      ? state.requestPickup
                                      : state.rideTitle,
                                  style: const TextStyle(
                                    color: Color(0xFF141B2B),
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 14),

                                // Drop-off
                                const Text(
                                  'نقطة النزول',
                                  style: TextStyle(
                                    color: Color(0xFF6B7280),
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  state.requestDropoff.isNotEmpty
                                      ? state.requestDropoff
                                      : 'وجهة الرحلة',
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
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // 3. Pricing & Payment Method Strip
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    // Fare Amount
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'إجمالي الأجرة المستحقة',
                          style: TextStyle(
                            color: Color(0xFF6B7280),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${_toArabicCount(state.requestFare)} ج.م',
                          style: const TextStyle(
                            color: Color(0xFF3525CD),
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (state.requestSeats > 1)
                          Text(
                            '(${_toArabicCount(state.requestSeats)} مقاعد)',
                            style: const TextStyle(
                              color: Color(0xFF6B7280),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                      ],
                    ),

                    // Payment Method Pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE9EDFF),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(
                            Icons.payments_rounded,
                            color: Color(0xFF3525CD),
                            size: 16,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'كاش عند الصعود',
                            style: TextStyle(
                              color: Color(0xFF464555),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // 4. Dual Action Buttons (Accept vs Reject)
                Row(
                  children: [
                    // Accept Button
                    Expanded(
                      flex: 2,
                      child: SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: state.isAccepted
                                ? const Color(0xFF22C55E)
                                : const Color(0xFF3525CD),
                            foregroundColor: Colors.white,
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: state.isAccepted || state.isRejected
                              ? null
                              : () {
                                  context.read<RideRequestsCubit>().acceptRequest();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      backgroundColor: const Color(0xFF22C55E),
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(10)),
                                      content: Row(
                                        children: [
                                          const Icon(Icons.check_circle_rounded,
                                              color: Colors.white, size: 20),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              'تم قبول طلب ${state.requestPassengerName.isNotEmpty ? state.requestPassengerName : 'الراكب'} بنجاح!',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 13,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  state.isAccepted
                                      ? Icons.check_circle_rounded
                                      : Icons.check_rounded,
                                  size: 18,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  state.isAccepted ? 'تم القبول ✓' : 'قبول الراكب ✓',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 10),

                    // Reject Button
                    Expanded(
                      flex: 1,
                      child: SizedBox(
                        height: 52,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: const Color(0xFFE9EDFF),
                            foregroundColor: const Color(0xFF141B2B),
                            side: BorderSide.none,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: state.isAccepted || state.isRejected
                              ? null
                              : () {
                                  context.read<RideRequestsCubit>().rejectRequest();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      backgroundColor: const Color(0xFFEF4444),
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(10)),
                                      content: const Row(
                                        children: [
                                          Icon(Icons.cancel_rounded,
                                              color: Colors.white, size: 20),
                                          SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              'تم رفض الطلب، جارِ تحويله لأقرب كابتن على نفس المسار.',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 13,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                          child: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.close_rounded, size: 16),
                                SizedBox(width: 4),
                                Text(
                                  'رفض',
                                  style: TextStyle(
                                    fontSize: 14,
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
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 4. SECTION 2: Pending / Queued Request Card
  Widget _buildPendingQueuedRequestCard(RideRequestsState state) {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Row
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Right: Title & Queue Icon
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(
                      Icons.hourglass_top_rounded,
                      color: Color(0xFF3525CD),
                      size: 16,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'طلب إضافي في الانتظار',
                      style: TextStyle(
                        color: Color(0xFF141B2B),
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                const SizedBox(width: 12),

                // Left: Queue Status Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9EDFF),
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  child: const Text(
                    'في انتظار حسم الطلب الأول',
                    style: TextStyle(
                      color: Color(0xFF464555),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Passenger Preview Row
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              // Avatar + Name + Rating
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE2DFFF),
                      shape: BoxShape.circle,
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/passenger_avatar.png',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => const Center(
                          child: Icon(
                            Icons.person_rounded,
                            color: Color(0xFF3525CD),
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            state.queuedPassengerName,
                            style: const TextStyle(
                              color: Color(0xFF141B2B),
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.star_rounded,
                            color: Color(0xFFF59E0B),
                            size: 14,
                          ),
                          const SizedBox(width: 2),
                          const Text(
                            '4.9',
                            style: TextStyle(
                              color: Color(0xFFF59E0B),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${state.queuedRequestSeats == 1 ? "مقعد واحد" : "${_toArabicCount(state.queuedRequestSeats)} مقاعد"} • ${_toArabicCount(state.queuedRequestFare)} ج.م',
                        style: const TextStyle(
                          color: Color(0xFF6B7280),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              // Seat Pill Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE1E8FD),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.event_seat_rounded,
                      color: Color(0xFF3525CD),
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${_toArabicCount(state.queuedRequestSeats)} كرسي',
                      style: const TextStyle(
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

          const SizedBox(height: 12),

          // Condensed Route Points
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F3FF),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                // Pickup
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 4,
                      backgroundColor: Color(0xFF3525CD),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'الركوب: ',
                      style: TextStyle(
                        color: Color(0xFF6B7280),
                        fontSize: 12,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        state.requestPickup.isNotEmpty
                            ? state.requestPickup
                            : state.rideTitle,
                        style: const TextStyle(
                          color: Color(0xFF141B2B),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 6),

                // Drop-off
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 4,
                      backgroundColor: Color(0xFF141B2B),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'النزول: ',
                      style: TextStyle(
                        color: Color(0xFF6B7280),
                        fontSize: 12,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        state.requestDropoff.isNotEmpty
                            ? state.requestDropoff
                            : 'وجهة الرحلة',
                        style: const TextStyle(
                          color: Color(0xFF141B2B),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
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

  /// 5. SECTION 3: Current Ride Seat Status Tracker
  Widget _buildSeatOccupancyTrackerCard(RideRequestsState state) {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Row
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Title
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(
                      Icons.airline_seat_recline_normal_rounded,
                      color: Color(0xFF3525CD),
                      size: 18,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'إشغال السيارة',
                      style: TextStyle(
                        color: Color(0xFF141B2B),
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                const SizedBox(width: 12),

                // Status Pill
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: state.isFull
                        ? const Color(0xFF22C55E).withValues(alpha: 0.15)
                        : const Color(0xFFF59E0B).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  child: Text(
                    state.isFull
                        ? 'السيارة مكتملة بالكامل ✓'
                        : (state.totalCapacity - state.activeBookedSeats).clamp(0, state.totalCapacity) == 1
                            ? 'فاضل كرسي واحد فقط'
                            : '${_toArabicCount((state.totalCapacity - state.activeBookedSeats).clamp(0, state.totalCapacity))} مقاعد متاحة',
                    style: TextStyle(
                      color: state.isFull
                          ? const Color(0xFF22C55E)
                          : const Color(0xFFF59E0B),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Seats Visual Indicators Row
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F3FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Occupancy Ratio Text
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_toArabicCount(state.activeBookedSeats)} من ${_toArabicCount(state.totalCapacity)}',
                      style: const TextStyle(
                        color: Color(0xFF141B2B),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'كراسي محجوزة',
                      style: TextStyle(
                        color: Color(0xFF6B7280),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                // Dynamic Seat Visual Cubes
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(state.totalCapacity.clamp(1, 4), (index) {
                    final seatNum = index + 1;
                    final isFilled = seatNum <= state.activeBookedSeats;
                    final isRequested = !isFilled &&
                        state.hasPendingRequest &&
                        seatNum <= (state.currentlyBooked + state.requestSeats);
                    final arNum = _toArabicCount(seatNum);
                    return Padding(
                      padding: EdgeInsets.only(right: index > 0 ? 8 : 0),
                      child: _buildSeatBox(
                        seatNumber: arNum,
                        isFilled: isFilled,
                        label: isRequested ? 'مطلوب' : arNum,
                        isRequested: isRequested,
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Confirmed Passenger Avatars Row
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'الركاب المؤكدين في هذه الرحلة:',
                style: TextStyle(
                  color: Color(0xFF6B7280),
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 8),
              if (state.confirmedPassengers.isEmpty)
                const Text(
                  'لا يوجد ركاب مؤكدون حتى الآن',
                  style: TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 12,
                  ),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: state.confirmedPassengers
                      .map((p) => _buildConfirmedPassengerPill(p))
                      .toList(),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSeatBox({
    required String seatNumber,
    required bool isFilled,
    required String label,
    bool isRequested = false,
  }) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: isFilled
            ? const Color(0xFF3525CD)
            : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: isRequested
            ? Border.all(color: const Color(0xFFF59E0B), width: 1.5)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 2,
          ),
        ],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isFilled
                    ? Icons.check_rounded
                    : Icons.event_seat_rounded,
                color: isFilled
                    ? Colors.white
                    : const Color(0xFFF59E0B),
                size: 14,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  color: isFilled ? Colors.white : const Color(0xFFF59E0B),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildConfirmedPassengerPill(String name) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFE9EDFF),
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 18,
            height: 18,
            decoration: const BoxDecoration(
              color: Color(0xFF3525CD),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(
                Icons.person_rounded,
                color: Colors.white,
                size: 12,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            name,
            style: const TextStyle(
              color: Color(0xFF141B2B),
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 4),
          const Icon(
            Icons.check_circle_rounded,
            color: Color(0xFF22C55E),
            size: 12,
          ),
        ],
      ),
    );
  }

  /// 6. SECTION 4: System Rule & Transparency Notice
  Widget _buildSystemRuleTransparencyNotice() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE9EDFF).withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(
                Icons.info_outline_rounded,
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
                  'نظام الـ ١٠ ثواني لخدمة سريعة',
                  style: TextStyle(
                    color: Color(0xFF141B2B),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'بيضمن سرعة التأكيد للراكب علشان سِكّتك تتحرك في ميعادها بدون تأخير، ولو لم يُقبل الطلب في الوقت بيتحوّل فوراً لكابتن تاني على نفس الخط.',
                  style: TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
