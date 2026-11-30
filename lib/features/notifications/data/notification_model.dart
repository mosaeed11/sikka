import 'package:equatable/equatable.dart';

enum NotificationCategory {
  all,
  rides,      // طلبات الرحلات
  corridor,   // تنبيهات المسار
  financial,  // الماليات
  system,     // النظام
}

class NotificationModel extends Equatable {
  final String id;
  final String title;
  final String body;
  final NotificationCategory category;
  final String? routeInfo;
  final String? timeAgo;
  final bool isRead;
  final String? actionRoute;
  final String? actionText;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    this.routeInfo,
    this.timeAgo = 'منذ ٥ دقائق',
    this.isRead = false,
    this.actionRoute,
    this.actionText,
  });

  NotificationModel copyWith({
    String? id,
    String? title,
    String? body,
    NotificationCategory? category,
    String? routeInfo,
    String? timeAgo,
    bool? isRead,
    String? actionRoute,
    String? actionText,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      category: category ?? this.category,
      routeInfo: routeInfo ?? this.routeInfo,
      timeAgo: timeAgo ?? this.timeAgo,
      isRead: isRead ?? this.isRead,
      actionRoute: actionRoute ?? this.actionRoute,
      actionText: actionText ?? this.actionText,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        body,
        category,
        routeInfo,
        timeAgo,
        isRead,
        actionRoute,
        actionText,
      ];
}
