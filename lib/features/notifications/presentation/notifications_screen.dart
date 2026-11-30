import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../data/notification_model.dart';
import '../logic/notifications_cubit.dart';
import '../logic/notifications_state.dart';

/// Screen: 11 & 14 — Notifications Stream (الإشعارات وتنبيهات السِكّة)
/// Figma node id: `21:4207`
class NotificationsScreen extends StatelessWidget {
  final NotificationsCubit? cubit;

  const NotificationsScreen({super.key, this.cubit});

  @override
  Widget build(BuildContext context) {
    if (cubit != null) {
      return BlocProvider.value(
        value: cubit!,
        child: const _NotificationsView(),
      );
    }
    return BlocProvider(
      create: (_) => NotificationsCubit(),
      child: const _NotificationsView(),
    );
  }
}

class _NotificationsView extends StatelessWidget {
  const _NotificationsView();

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
          title: const Text(
            'الإشعارات',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          actions: [
            BlocBuilder<NotificationsCubit, NotificationsState>(
              builder: (context, state) {
                if (state.unreadCount == 0) return const SizedBox.shrink();
                return TextButton.icon(
                  onPressed: () => context.read<NotificationsCubit>().markAllAsRead(),
                  icon: const Icon(Icons.done_all_rounded, size: 18, color: AppColors.brandIndigo),
                  label: const Text(
                    'قراءة الكل',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.brandIndigo,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        body: BlocBuilder<NotificationsCubit, NotificationsState>(
          builder: (context, state) {
            final items = state.filteredNotifications;

            return Column(
              children: [
                // 1. Segmented Scrollable Filter Pills
                _buildFilterPills(context, state),

                // 2. Notifications Stream List
                Expanded(
                  child: items.isEmpty
                      ? _buildEmptyState()
                      : ListView.separated(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          itemCount: items.length,
                          separatorBuilder: (_, index) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final notif = items[index];
                            return _buildNotificationCard(context, notif);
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

  // 1. Filter Pills
  Widget _buildFilterPills(BuildContext context, NotificationsState state) {
    final filters = [
      {'category': NotificationCategory.all, 'label': 'الكل'},
      {'category': NotificationCategory.corridor, 'label': 'تنبيهات المسار'},
      {'category': NotificationCategory.rides, 'label': 'طلبات الرحلات'},
      {'category': NotificationCategory.financial, 'label': 'الماليات'},
      {'category': NotificationCategory.system, 'label': 'النظام'},
    ];

    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(vertical: 8),
      color: AppColors.surfaceDefault,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: filters.length,
        separatorBuilder: (_, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final f = filters[index];
          final cat = f['category'] as NotificationCategory;
          final isSelected = state.selectedCategory == cat;

          return InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => context.read<NotificationsCubit>().selectCategory(cat),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.brandIndigo : AppColors.surfaceSoft,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? AppColors.brandIndigo : AppColors.border,
                ),
              ),
              child: Center(
                child: Text(
                  f['label'] as String,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? Colors.white : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // 2. Notification Card
  Widget _buildNotificationCard(BuildContext context, NotificationModel notif) {
    final iconData = _getCategoryIcon(notif.category);
    final badgeColor = _getCategoryColor(notif.category);

    return Dismissible(
      key: Key(notif.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white, size: 24),
      ),
      onDismissed: (_) {
        context.read<NotificationsCubit>().deleteNotification(notif.id);
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: notif.isRead ? AppColors.surfaceDefault : const Color(0xFFF6F8FE),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: notif.isRead ? AppColors.border : AppColors.brandIndigoLight.withValues(alpha: 0.5),
            width: notif.isRead ? 1 : 1.5,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x05000000),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category Icon Badge
                CircleAvatar(
                  radius: 20,
                  backgroundColor: badgeColor.withValues(alpha: 0.12),
                  child: Icon(iconData, color: badgeColor, size: 20),
                ),
                const SizedBox(width: 12),
                // Title and Time
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              notif.title,
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 14,
                                fontWeight: notif.isRead ? FontWeight.bold : FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (!notif.isRead)
                            Container(
                              width: 8,
                              height: 8,
                              margin: const EdgeInsets.only(right: 6),
                              decoration: const BoxDecoration(
                                color: AppColors.brandIndigo,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        notif.timeAgo ?? '',
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 11,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Body text
            Padding(
              padding: const EdgeInsets.only(right: 52),
              child: Text(
                notif.body,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
            ),
            // Route preview spine (if applicable)
            if (notif.routeInfo != null) ...[
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.only(right: 52),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSoft,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.route_rounded, size: 14, color: AppColors.brandIndigo),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          notif.routeInfo!,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            // Action CTA button (if present)
            if (notif.actionText != null) ...[
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.only(right: 52),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: ElevatedButton(
                    onPressed: () {
                      context.read<NotificationsCubit>().markAsRead(notif.id);
                      if (notif.actionRoute != null) {
                        try {
                          context.push(notif.actionRoute!);
                        } catch (_) {}
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brandIndigo,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      minimumSize: const Size(0, 34),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      elevation: 0,
                    ),
                    child: Text(
                      notif.actionText!,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(NotificationCategory cat) {
    switch (cat) {
      case NotificationCategory.corridor:
        return Icons.alt_route_rounded;
      case NotificationCategory.rides:
        return Icons.directions_car_filled_rounded;
      case NotificationCategory.financial:
        return Icons.account_balance_wallet_rounded;
      case NotificationCategory.system:
        return Icons.verified_user_rounded;
      case NotificationCategory.all:
        return Icons.notifications_rounded;
    }
  }

  Color _getCategoryColor(NotificationCategory cat) {
    switch (cat) {
      case NotificationCategory.corridor:
        return AppColors.brandIndigo;
      case NotificationCategory.rides:
        return AppColors.success;
      case NotificationCategory.financial:
        return const Color(0xFF0284C7);
      case NotificationCategory.system:
        return AppColors.brandViolet;
      case NotificationCategory.all:
        return AppColors.textPrimary;
    }
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_off_outlined, size: 54, color: AppColors.textMuted),
          SizedBox(height: 12),
          Text(
            'لا توجد إشعارات في هذا القسم',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'أي تحديثات جديدة بخصوص مسارك ستظهر هنا مباشرة.',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
