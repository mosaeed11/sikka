import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/router/app_router.dart';
import '../../../core/storage/app_preferences.dart';
import '../../../core/utils/arabic_numbers.dart';
import '../../auth/logic/auth_cubit.dart';
import '../logic/captain_earnings_cubit.dart';
import '../logic/captain_earnings_state.dart';

/// Screen 8: Captain Earnings & Wallet (إيراداتي ومحفظتي)
/// Matches Figma Node: 21:2308 ("09 — Captain Earnings (إيراداتي)")
/// Refactored to use Cubit / BLoC state management.
class CaptainEarningsScreen extends StatelessWidget {
  final CaptainEarningsCubit? cubit;

  const CaptainEarningsScreen({super.key, this.cubit});

  @override
  Widget build(BuildContext context) {
    if (cubit != null) {
      return BlocProvider.value(
        value: cubit!,
        child: const _CaptainEarningsView(),
      );
    }
    return BlocProvider(
      create: (_) => CaptainEarningsCubit(),
      child: const _CaptainEarningsView(),
    );
  }
}

class _CaptainEarningsView extends StatelessWidget {
  const _CaptainEarningsView();

  // Selected Bottom Navigation Index (2 = إيراداتي)
  final int _selectedNavIndex = 2;

  void _showSettlementModal(BuildContext context) {
    final state = context.read<CaptainEarningsCubit>().state;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext modalContext) {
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
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE1E8FD),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.account_balance_wallet_rounded,
                      color: Color(0xFF3525CD),
                      size: 28,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'سداد مستحقات سِكّة',
                  style: TextStyle(
                    color: Color(0xFF141B2B),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'المبلغ المطلوب سداده: ${toArabicDigits(state.outstandingDue)} ج.م عن عمولات رحلات الكاش المحصّلة.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 18),
                // Payment Method option
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F3FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF3525CD), width: 1.5),
                  ),
                  child: Row(
                    children: const [
                      Icon(Icons.bolt_rounded, color: Color(0xFF3525CD), size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'الدفع اللحظي عبر إنستاباي (InstaPay)',
                          style: TextStyle(
                            color: Color(0xFF141B2B),
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Icon(Icons.check_circle_rounded, color: Color(0xFF3525CD), size: 18),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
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
                      Navigator.of(modalContext).pop();
                      context.read<CaptainEarningsCubit>().settleOutstandingDues();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          backgroundColor: Color(0xFF22C55E),
                          behavior: SnackBarBehavior.floating,
                          content: Row(
                            children: [
                              Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'تم سداد المستحقات بنجاح! تم تصفير المديونية.',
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
                    child: Text(
                      'تأكيد وسداد ${toArabicDigits(state.outstandingDue)} ج.م',
                      style: const TextStyle(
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CaptainEarningsCubit, CaptainEarningsState>(
      builder: (context, state) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: const Color(0xFFF8FAFC),
            body: SafeArea(
              child: Column(
                children: [
                  // 1. Top Bar Header
                  _buildTopHeader(context),

                  // Scrollable Earnings & Wallet Body
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // 2. Header & Period Selector (إيراداتي ومحفظتي)
                          _buildHeaderAndPeriodSelector(context, state),

                          const SizedBox(height: 16),

                          // 3. Main Financial Balance Card (Dark Luxury Card)
                          _buildMainBalanceCard(state),

                          const SizedBox(height: 16),

                          // 4. Outstanding Balance & Commission Settlement Box
                          _buildOutstandingSettlementBox(context, state),

                          const SizedBox(height: 16),

                          // 5. Recent Completed Trips & Commission Ledger
                          _buildRecentTripsLedger(state),

                          const SizedBox(height: 16),

                          // 6. Platform Promise Note (عمولة سِكّة ثابتة بنسبة ١٠٪ فقط)
                          _buildPlatformPromiseNote(),

                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),

                  // 7. Persistent Bottom Navigation Bar
                  _buildBottomNavigationBar(context),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// 1. Top Header Bar (Logo, Active Captain Status, Switch Role, Profile)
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
          // Right: Logo + Active Captain Status Badge
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Sikka Logo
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

              // Active Captain Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE1E8FD),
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
                    const SizedBox(width: 6),
                    const Text(
                      'كابتن نشط',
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

          // Left: Switch to Passenger Pill + Profile Circle
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Switch to Passenger Pill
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
                  } catch (_) {}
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

              // Notification button
              InkWell(
                borderRadius: BorderRadius.circular(9999),
                onTap: () {
                  try {
                    context.push(AppRoutes.notifications);
                  } catch (_) {}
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
                      Icons.notifications_none_rounded,
                      color: Color(0xFF464555),
                      size: 20,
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

  /// 2. Header & Period Selector (إيراداتي ومحفظتي + أزرار التصفية الزمنية)
  Widget _buildHeaderAndPeriodSelector(BuildContext context, CaptainEarningsState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Title Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Right: Heading + Subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'إيراداتي ومحفظتي',
                    style: TextStyle(
                      color: Color(0xFF141B2B),
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'شفافية كاملة لرحلاتك وأرباحك مع سِكّة',
                    style: TextStyle(
                      color: Color(0xFF6B7280),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 10),

            // Left: Circular Action Icon (Filter / Download report)
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFE9EDFF),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: const Center(
                child: Icon(
                  Icons.receipt_long_rounded,
                  color: Color(0xFF3525CD),
                  size: 20,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Period Selector Pills
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildPeriodPill(context, 0, 'هذا الأسبوع', isSelected: state.selectedPeriodIndex == 0),
              const SizedBox(width: 8),
              _buildPeriodPill(context, 1, 'الشهر الحالي', isSelected: state.selectedPeriodIndex == 1),
              const SizedBox(width: 8),
              _buildPeriodPill(context, 2, 'إجمالي الرحلات', isSelected: state.selectedPeriodIndex == 2),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPeriodPill(BuildContext context, int index, String label, {required bool isSelected}) {
    return InkWell(
      borderRadius: BorderRadius.circular(9999),
      onTap: () {
        context.read<CaptainEarningsCubit>().selectPeriod(index);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF141B2B) : Colors.white,
          borderRadius: BorderRadius.circular(9999),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF6B7280),
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  /// 3. Main Financial Balance Card (Dark Luxury Card with Glow Blurs)
  Widget _buildMainBalanceCard(CaptainEarningsState state) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF293040),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Background Gradient Decorative Glow Circles
          Positioned(
            left: -40,
            top: -40,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                color: const Color(0xFF3525CD).withValues(alpha: 0.25),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            right: -30,
            bottom: -30,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                color: const Color(0xFF712AE2).withValues(alpha: 0.18),
                shape: BoxShape.circle,
              ),
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Row: Amount & Settlement Day Badge
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Amount Column
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'صافي أرباحك المستحقة',
                            style: TextStyle(
                              color: Color(0xFFC7C4D8),
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                state.netEarnings,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Text(
                                'ج.م',
                                style: TextStyle(
                                  color: Color(0xFFC3C0FF),
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(width: 16),

                      // Settlement Day Pill
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE1E8FD).withValues(alpha: 0.2),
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
                            const SizedBox(width: 6),
                            Text(
                              'التسوية: ${state.settlementDay}',
                              style: const TextStyle(
                                color: Color(0xFFF9F9FF),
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

                const SizedBox(height: 16),

                // Transparent Commission Breakdown Box (Glassmorphic)
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      // Total Rides Revenue
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Icon(
                                  Icons.trending_up_rounded,
                                  color: Color(0xFFC7C4D8),
                                  size: 16,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'إجمالي إيراد المشاوير:',
                                  style: TextStyle(
                                    color: Color(0xFFC7C4D8),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 24),
                            Text(
                              '${state.grossRevenue} ج.م',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 8),
                      const Divider(height: 1, color: Color(0x33C7C4D8)),
                      const SizedBox(height: 8),

                      // Platform 10% Fee
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Icon(
                                  Icons.shield_outlined,
                                  color: Color(0xFFC7C4D8),
                                  size: 16,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'عمولة منصة سِكّة (١٠٪ ثبات أمان):',
                                  style: TextStyle(
                                    color: Color(0xFFC7C4D8),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 24),
                            Text(
                              '${state.platformFee} ج.م',
                              style: const TextStyle(
                                color: Color(0xFFFFDAD6),
                                fontSize: 12,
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

                // Quick Micro Stats Bar (2 sub-cards side by side)
                Row(
                  children: [
                    // Stat 1: Average per ride
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              'متوسط دخل المشوار',
                              style: TextStyle(
                                color: Color(0xFFC7C4D8),
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${state.averagePerRide} ج.م',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(width: 8),

                    // Stat 2: Completed rides count
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              'الرحلات المنفذة',
                              style: TextStyle(
                                color: Color(0xFFC7C4D8),
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${toArabicDigits(state.completedRidesCount)} رحلة',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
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

  /// 4. Outstanding Balance & Commission Settlement Box
  Widget _buildOutstandingSettlementBox(BuildContext context, CaptainEarningsState state) {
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
          // Header Row: Icon + Title + Amount Due
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Right: Soft red/amber icon + Text
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFDAD6).withValues(alpha: 0.5),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.payments_rounded,
                          color: Color(0xFFEF4444),
                          size: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'المبلغ المستحق لسِكّة',
                          style: TextStyle(
                            color: Color(0xFF141B2B),
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 1),
                        Text(
                          'عن رحلات الكاش المحصّلة',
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

                const SizedBox(width: 16),

                // Left: Due Amount
                Text(
                  state.isSettled ? '٠ ج.م' : '${toArabicDigits(state.outstandingDue)} ج.م',
                  style: TextStyle(
                    color: state.isSettled ? const Color(0xFF22C55E) : const Color(0xFFEF4444),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Informational Callout
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F3FF),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Icon(
                  Icons.info_outline_rounded,
                  color: Color(0xFF3525CD),
                  size: 18,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'عند دفع الركاب نقداً، تُحتسب عمولة سِكّة (١٠٪) وتُسجل كمديونية تُسدد أسبوعياً للحفاظ على نشاط حسابك.',
                    style: TextStyle(
                      color: Color(0xFF464555),
                      fontSize: 12,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Settlement CTA Button
          SizedBox(
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: (state.isSettled || state.outstandingDue <= 0) ? const Color(0xFF22C55E) : const Color(0xFF3525CD),
                foregroundColor: Colors.white,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: (state.isSettled || state.outstandingDue <= 0) ? null : () => _showSettlementModal(context),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      (state.isSettled || state.outstandingDue <= 0) ? Icons.check_circle_rounded : Icons.account_balance_wallet_rounded,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      (state.isSettled || state.outstandingDue <= 0)
                          ? 'تم سداد المستحقات بالكامل ✓'
                          : 'سداد المستحقات الآن (${toArabicDigits(state.outstandingDue)} ج.م)',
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

          const SizedBox(height: 10),

          // Trust Meter & Safety Limit Row
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Safety Limit
                Text(
                  'الحد الائتماني: ${toArabicDigits(state.creditLimit)} ج.م',
                  style: const TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(width: 16),

                // Account Status
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text(
                      'الحساب نشط ومستقر',
                      style: TextStyle(
                        color: Color(0xFF22C55E),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.check_circle_rounded,
                      color: Color(0xFF22C55E),
                      size: 14,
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

  /// 5. Recent Completed Trips & Commission Ledger
  Widget _buildRecentTripsLedger(CaptainEarningsState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Section Header
        const Text(
          'سجل الرحلات والمعاملات الأخيرة',
          style: TextStyle(
            color: Color(0xFF141B2B),
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 10),

        if (state.recentTransactions.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Column(
              children: const [
                Icon(
                  Icons.receipt_long_outlined,
                  color: Color(0xFF9CA3AF),
                  size: 36,
                ),
                SizedBox(height: 8),
                Text(
                  'لا توجد رحلات أو معاملات مالية مسجلة حتى الآن',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'ستظهر تفاصيل أرباحك وعمولاتك هنا تلقائياً فور إتمام أول رحلة.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF9CA3AF),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          )
        else
          ...state.recentTransactions.map((tx) {
            final isSettlement = tx.type == 'settlement';
            if (isSettlement) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: const BoxDecoration(
                            color: Color(0xFFE1E8FD),
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.check_circle_outline_rounded,
                              color: Color(0xFF3525CD),
                              size: 18,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'سداد عمولات سِكّة',
                              style: TextStyle(
                                color: Color(0xFF141B2B),
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              tx.referenceNumber ?? 'سداد إلكتروني',
                              style: const TextStyle(
                                color: Color(0xFF6B7280),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Text(
                      '-${toArabicDigits(tx.amount.round())} ج.م',
                      style: const TextStyle(
                        color: Color(0xFFEF4444),
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _buildLedgerItem(
                destination: tx.rideId != null && tx.rideId!.isNotEmpty
                    ? 'رحلة #${tx.rideId}'
                    : 'تحصيل رحلة',
                dotColor: const Color(0xFF3525CD),
                paymentType: tx.type == 'ride_collection' ? 'تحصيل رحلة' : 'معاملة مالية',
                paymentBadgeBg: const Color(0xFFE1E8FD),
                paymentBadgeTextColor: const Color(0xFF3525CD),
                time: tx.createdAt != null
                    ? '${tx.createdAt!.day}/${tx.createdAt!.month}'
                    : 'حديثاً',
                passengersCount: 'رحلة مكتملة',
                collection: '+${toArabicDigits(tx.amount.round())} ج.م',
                fee: '-${toArabicDigits(tx.platformFee.round())} ج.م',
                net: '+${toArabicDigits(tx.netAmount.round())} ج.م',
              ),
            );
          }),
      ],
    );
  }

  Widget _buildLedgerItem({
    required String destination,
    required Color dotColor,
    required String paymentType,
    required Color paymentBadgeBg,
    required Color paymentBadgeTextColor,
    required String time,
    required String passengersCount,
    required String collection,
    required String fee,
    required String net,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Destination & Payment Method Badge
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Destination
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: dotColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      destination,
                      style: const TextStyle(
                        color: Color(0xFF141B2B),
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                const SizedBox(width: 16),

                // Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: paymentBadgeBg,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  child: Text(
                    paymentType,
                    style: TextStyle(
                      color: paymentBadgeTextColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Time & Passengers Count
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.access_time_rounded, color: Color(0xFF6B7280), size: 14),
                  const SizedBox(width: 4),
                  Text(
                    time,
                    style: const TextStyle(
                      color: Color(0xFF6B7280),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.people_outline_rounded, color: Color(0xFF464555), size: 15),
                  const SizedBox(width: 4),
                  Text(
                    passengersCount,
                    style: const TextStyle(
                      color: Color(0xFF464555),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Ledger Financial Strip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F3FF),
              borderRadius: BorderRadius.circular(8),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Collection
                  Text(
                    'التحصيل: $collection',
                    style: const TextStyle(
                      color: Color(0xFF141B2B),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Platform fee
                  Text(
                    'سِكّة: $fee',
                    style: const TextStyle(
                      color: Color(0xFFEF4444),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Net
                  Text(
                    'صافي: $net',
                    style: const TextStyle(
                      color: Color(0xFF22C55E),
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

  /// 6. Platform Promise Note (عمولة سِكّة ثابتة بنسبة ١٠٪ فقط)
  Widget _buildPlatformPromiseNote() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F3FF),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: const BoxDecoration(
              color: Color(0xFFFFE083),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(
                Icons.verified_user_rounded,
                color: Color(0xFF231B00),
                size: 16,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              const TextSpan(
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF464555),
                  height: 1.5,
                ),
                children: [
                  TextSpan(text: 'عمولة سِكّة ثابتة بنسبة '),
                  TextSpan(
                    text: '١٠٪ فقط',
                    style: TextStyle(
                      color: Color(0xFF141B2B),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextSpan(
                    text:
                        ' دون أي رسوم خفية، مخصصة بالكامل لتشغيل المنصة، الفحص الأمني للركاب، وتأمين كل رحلة تشاركها.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 7. Persistent Bottom Navigation Bar
  Widget _buildBottomNavigationBar(BuildContext context) {
    return Container(
      height: 64,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildNavItem(
              index: 0,
              label: 'الرئيسية',
              icon: Icons.home_rounded,
              onTap: () {
                try {
                  context.go(AppRoutes.captainHome);
                } catch (_) {}
              },
            ),
          ),
          Expanded(
            child: _buildNavItem(
              index: 1,
              label: 'رحلاتي',
              icon: Icons.directions_car_rounded,
              onTap: () {
                try {
                  context.push(AppRoutes.myRides, extra: true);
                } catch (_) {}
              },
            ),
          ),
          Expanded(
            child: _buildNavItem(
              index: 2,
              label: 'إيراداتي',
              icon: Icons.account_balance_wallet_rounded,
              onTap: () {},
            ),
          ),
          Expanded(
            child: _buildNavItem(
              index: 3,
              label: 'حسابي',
              icon: Icons.person_rounded,
              onTap: () {
                try {
                  context.push(AppRoutes.profile);
                } catch (_) {}
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final bool isSelected = _selectedNavIndex == index;
    final Color color = isSelected ? const Color(0xFF3525CD) : const Color(0xFF464555);

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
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
