import 'package:equatable/equatable.dart';
import '../data/notification_model.dart';

class NotificationsState extends Equatable {
  final NotificationCategory selectedCategory;
  final List<NotificationModel> notifications;
  final bool isLoading;
  final String? message;

  const NotificationsState({
    this.selectedCategory = NotificationCategory.all,
    this.notifications = const [],
    this.isLoading = false,
    this.message,
  });

  List<NotificationModel> get filteredNotifications {
    if (selectedCategory == NotificationCategory.all) {
      return notifications;
    }
    return notifications.where((n) => n.category == selectedCategory).toList();
  }

  int get unreadCount => notifications.where((n) => !n.isRead).length;

  NotificationsState copyWith({
    NotificationCategory? selectedCategory,
    List<NotificationModel>? notifications,
    bool? isLoading,
    String? message,
  }) {
    return NotificationsState(
      selectedCategory: selectedCategory ?? this.selectedCategory,
      notifications: notifications ?? this.notifications,
      isLoading: isLoading ?? this.isLoading,
      message: message,
    );
  }

  @override
  List<Object?> get props => [selectedCategory, notifications, isLoading, message];
}
