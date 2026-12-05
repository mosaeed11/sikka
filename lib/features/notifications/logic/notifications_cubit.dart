import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/storage/app_preferences.dart';
import '../../auth/logic/auth_cubit.dart';
import '../data/notification_model.dart';
import '../data/notifications_repo.dart';
import 'notifications_state.dart';

class NotificationsCubit extends Cubit<NotificationsState> {
  final NotificationsRepo _repo;
  NotificationsRepo get repo => _repo;

  NotificationsCubit({
    NotificationsRepo? repo,
    List<NotificationModel>? initialNotifications,
  })  : _repo = repo ?? NotificationsRepo(),
        super(
          NotificationsState(
            notifications: initialNotifications ?? const [],
          ),
        ) {
    if (initialNotifications == null) {
      loadNotifications();
    }
  }

  /// Load notifications from Supabase for current user
  Future<void> loadNotifications({String? userId}) async {
    final user = AuthCubit.currentUserSession ?? AppPreferences.savedUser;
    final effectiveId = userId ?? user?.id ?? SupabaseConfig.currentUserId ?? '';
    if (effectiveId.isEmpty) return;

    emit(state.copyWith(isLoading: true));
    try {
      final rawList = await _repo.getMyNotifications(effectiveId);
      if (isClosed) return;
      final parsed = rawList.map((row) {
        final type = (row['type'] ?? '').toString();
        NotificationCategory cat = NotificationCategory.system;
        if (type.contains('ride') || type.contains('booking')) {
          cat = NotificationCategory.rides;
        } else if (type.contains('corridor') || type.contains('route')) {
          cat = NotificationCategory.corridor;
        } else if (type.contains('pay') || type.contains('wallet') || type.contains('due')) {
          cat = NotificationCategory.financial;
        }

        return NotificationModel(
          id: (row['id'] ?? '').toString(),
          title: (row['title'] ?? 'إشعار جديد').toString(),
          body: (row['body'] ?? '').toString(),
          category: cat,
          routeInfo: row['route_info']?.toString(),
          timeAgo: row['time_ago']?.toString() ?? 'الآن',
          isRead: row['is_read'] == true,
          actionRoute: row['action_route']?.toString(),
          actionText: row['action_text']?.toString(),
        );
      }).toList();

      if (!isClosed) {
        emit(state.copyWith(notifications: parsed, isLoading: false));
      }
    } catch (_) {
      if (!isClosed) {
        emit(state.copyWith(isLoading: false));
      }
    }
  }

  /// Change filter category
  void selectCategory(NotificationCategory category) {
    emit(state.copyWith(selectedCategory: category));
  }

  /// Mark all notifications as read
  Future<void> markAllAsRead() async {
    final updated = state.notifications
        .map((n) => n.copyWith(isRead: true))
        .toList();
    emit(state.copyWith(
      notifications: updated,
      message: 'تم تحديد جميع الإشعارات كمقروءة',
    ));

    final user = AuthCubit.currentUserSession ?? AppPreferences.savedUser;
    final userId = user?.id ?? SupabaseConfig.currentUserId ?? '';
    await _repo.markAllAsRead(userId);
  }

  /// Mark single notification as read
  Future<void> markAsRead(String id) async {
    final updated = state.notifications.map((n) {
      if (n.id == id) {
        return n.copyWith(isRead: true);
      }
      return n;
    }).toList();
    emit(state.copyWith(notifications: updated));
    await _repo.markAsRead(id);
  }

  /// Delete notification
  Future<void> deleteNotification(String id) async {
    final updated = state.notifications.where((n) => n.id != id).toList();
    emit(state.copyWith(
      notifications: updated,
      message: 'تم حذف الإشعار',
    ));
    await _repo.deleteNotification(id);
  }
}
