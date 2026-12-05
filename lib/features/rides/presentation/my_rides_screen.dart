import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/arabic_numbers.dart';
import '../data/ride_model.dart';
import '../logic/my_rides_cubit.dart';
import '../logic/my_rides_state.dart';

/// Screen: My Rides (سجل رحلاتي الحالية والسابقة)
class MyRidesScreen extends StatelessWidget {
  final MyRidesCubit? cubit;
  final bool? isCaptain;

  const MyRidesScreen({super.key, this.cubit, this.isCaptain});

  @override
  Widget build(BuildContext context) {
    if (cubit != null) {
      return BlocProvider.value(
        value: cubit!,
        child: const _MyRidesView(),
      );
    }
    return BlocProvider(
      create: (_) => MyRidesCubit(isCaptain: isCaptain),
      child: const _MyRidesView(),
    );
  }
}

class _MyRidesView extends StatelessWidget {
  const _MyRidesView();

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
                final isCaptain = context.read<MyRidesCubit>().state.isCaptain;
                context.go(isCaptain ? AppRoutes.captainHome : AppRoutes.passengerHome);
              }
            },
          ),
          centerTitle: true,
          title: const Text(
            'سجل رحلاتي',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        body: BlocConsumer<MyRidesCubit, MyRidesState>(
          listener: (context, state) {
            if (state.message != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message!, style: const TextStyle(fontFamily: 'Cairo')),
                  backgroundColor: AppColors.brandIndigo,
                ),
              );
            }
          },
          builder: (context, state) {
            return Column(
              children: [
                // 1. Tab Bar
                _buildTabBar(context, state),

                // 2. Rides List
                Expanded(
                  child: state.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : state.currentList.isEmpty
                          ? _buildEmptyState(context, state.selectedTab, state.isCaptain)
                          : ListView.separated(
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              itemCount: state.currentList.length,
                              separatorBuilder: (_, index) => const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final ride = state.currentList[index];
                                final isUpcoming = state.selectedTab == MyRidesTab.upcoming;
                                return _buildRideCard(context, ride, isUpcoming, state.isCaptain);
                              },
                            ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // 1. Tab Bar
  Widget _buildTabBar(BuildContext context, MyRidesState state) {
    return Container(
      color: AppColors.surfaceDefault,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.surfaceSoft,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => context.read<MyRidesCubit>().selectTab(MyRidesTab.upcoming),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: state.selectedTab == MyRidesTab.upcoming
                        ? AppColors.brandIndigo
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      'الحالية والقادمة (${toArabicDigits(state.upcomingRides.length)})',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: state.selectedTab == MyRidesTab.upcoming
                            ? Colors.white
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => context.read<MyRidesCubit>().selectTab(MyRidesTab.completed),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: state.selectedTab == MyRidesTab.completed
                        ? AppColors.brandIndigo
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      'السابقة والمنتهية (${toArabicDigits(state.completedRides.length)})',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: state.selectedTab == MyRidesTab.completed
                            ? Colors.white
                            : AppColors.textSecondary,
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

  // 2. Ride Card
  Widget _buildRideCard(BuildContext context, RideModel ride, bool isUpcoming, bool isCaptain) {
    final isOngoing = ride.status == 'ongoing';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isOngoing ? AppColors.brandIndigo : AppColors.border,
          width: isOngoing ? 1.5 : 1,
        ),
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
          // Card Header with Status & Price
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, top: 14, bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isOngoing
                        ? AppColors.brandIndigoLight.withValues(alpha: 0.2)
                        : isUpcoming
                            ? const Color(0xFFE0F2FE)
                            : AppColors.surfaceSoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isOngoing) ...[
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.only(left: 6),
                          decoration: const BoxDecoration(
                            color: AppColors.brandIndigo,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                      Text(
                        isOngoing
                            ? 'جارية الآن • تتبع مباشر'
                            : isUpcoming
                                ? 'مجدولة قادمة'
                                : 'مكتملة بنجاح ✓',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isOngoing
                              ? AppColors.brandIndigo
                              : isUpcoming
                                  ? const Color(0xFF0369A1)
                                  : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${toArabicDigits(ride.seatPrice.toInt())} ج.م / مقعد',
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: AppColors.border),

          // Route Nodes
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        const Icon(Icons.circle, size: 10, color: AppColors.success),
                        Container(width: 2, height: 26, color: AppColors.border),
                        const Icon(Icons.location_on, size: 14, color: AppColors.error),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ride.pickupTitle,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            ride.dropoffTitle,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Captain Card Row
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: AppColors.brandIndigoLight,
                      child: Text(
                        ride.captainName.isNotEmpty ? ride.captainName.substring(0, 1) : 'س',
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.brandIndigo,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ride.captainName,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Row(
                            children: [
                              const Icon(Icons.star_rounded, size: 14, color: Color(0xFFF59E0B)),
                              const SizedBox(width: 3),
                              Text(
                                toArabicDigits(ride.captainRating.toStringAsFixed(1)),
                                style: const TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${toArabicDigits(ride.availableSeats)} مقاعد متاحة',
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
          ),

          // Card Action Footer
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: const BoxDecoration(
              color: Color(0xFFF8FAFC),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(18)),
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                if (isOngoing) ...[
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => context.push(AppRoutes.activeRide, extra: ride),
                      icon: const Icon(Icons.navigation_rounded, size: 18, color: Colors.white),
                      label: const Text(
                        'متابعة الرحلة الحالية الآن',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandIndigo,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        elevation: 0,
                      ),
                    ),
                  ),
                ] else if (isUpcoming) ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        if (isCaptain) {
                          context.push(AppRoutes.rideRequests);
                        } else {
                          context.push(AppRoutes.bookingConfirmation);
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.brandIndigo),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text(
                        isCaptain ? 'طلبات الركاب' : 'عرض تفاصيل الحجز',
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.brandIndigo,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () => context.read<MyRidesCubit>().cancelRide(ride.id),
                    child: Text(
                      isCaptain ? 'إلغاء الرحلة' : 'إلغاء الحجز',
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12,
                        color: AppColors.error,
                      ),
                    ),
                  ),
                ] else ...[
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => context.push(isCaptain ? AppRoutes.createRide : AppRoutes.requestRide),
                      icon: const Icon(Icons.repeat_rounded, size: 18, color: Colors.white),
                      label: Text(
                        isCaptain ? 'نشر نفس المسار مجدداً' : 'إعادة حجز نفس المشوار',
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandIndigo,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        elevation: 0,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () => context.push(AppRoutes.rateRide, extra: ride),
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text(
                      'الإيصال',
                      style: TextStyle(fontFamily: 'Cairo', fontSize: 12),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 3. Empty State
  Widget _buildEmptyState(BuildContext context, MyRidesTab tab, bool isCaptain) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.brandIndigoLight.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.directions_car_outlined, size: 44, color: AppColors.brandIndigo),
            ),
            const SizedBox(height: 16),
            Text(
              tab == MyRidesTab.upcoming
                  ? (isCaptain ? 'لا توجد رحلات منشورة حالياً' : 'لا توجد رحلات مجدولة حالياً')
                  : 'لا توجد رحلات سابقة مسجلة',
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              isCaptain
                  ? 'انشر مسارك الآن وشارك تكلفة الرحلة مع ركاب على نفس طريقك.'
                  : 'وفر وقتك ومجهودك وشارك رحلتك مع كابتن على نفس خط سيرك.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => context.go(isCaptain ? AppRoutes.createRide : AppRoutes.requestRide),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandIndigo,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                isCaptain ? 'اعمل رحلة جديدة' : 'دور على رحلة في سِكّتك',
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
