import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/notification_model.dart';
import '../data/notifications_repo.dart';
import 'notifications_state.dart';

class NotificationsCubit extends Cubit<NotificationsState> {
  final NotificationsRepo _repo;
  NotificationsRepo get repo => _repo;

  NotificationsCubit({NotificationsRepo? repo})
      : _repo = repo ?? NotificationsRepo(),
        super(
          const NotificationsState(
            notifications: [
              NotificationModel(
                id: 'notif_01',
                title: 'لقينا رحلة متوافقة مع مسارك!',
                body: 'كابتن أحمد متوجه من المعادي إلى التجمع الخامس في نفس ميعادك المعتاد (٨:٣٠ ص).',
                category: NotificationCategory.corridor,
                routeInfo: 'محطة مترو المعادي ← شارع التسعين الشمالي',
                timeAgo: 'منذ ١٠ دقائق',
                isRead: false,
                actionText: 'عرض تفاصيل الرحلة',
                actionRoute: '/matching-results',
              ),
              NotificationModel(
                id: 'notif_02',
                title: 'طلب حجز جديد على رحلتك',
                body: 'الراكب كريم عادل طلب حجز مقعد على مسار مصر الجديدة - المعادي.',
                category: NotificationCategory.rides,
                routeInfo: 'ميدان روكسي ← المعادي كورنيش النيل',
                timeAgo: 'منذ ٢٥ دقيقة',
                isRead: false,
                actionText: 'مراجعة طلب الحجز',
                actionRoute: '/ride-requests',
              ),
              NotificationModel(
                id: 'notif_03',
                title: 'إيصال دفع: رحلة مدينة نصر',
                body: 'تم خصم ٤٥ ج.م بنجاح من محفظة سِكّة، وتأكيد وصولك إلى الوجهة.',
                category: NotificationCategory.financial,
                timeAgo: 'أمس، ٦:١٥ م',
                isRead: true,
                actionText: 'عرض إيصال الرحلة',
                actionRoute: '/wallet',
              ),
              NotificationModel(
                id: 'notif_04',
                title: 'تم اعتماد وتوثيق أوراق الكابتن ✓',
                body: 'تهانينا! تمت مراجعة رخصة القيادة والسيارة بنجاح وأصبحت كابتن موثق في سِكّة.',
                category: NotificationCategory.system,
                timeAgo: 'منذ يومين',
                isRead: true,
                actionText: 'عرض ملف التوثيق',
                actionRoute: '/captain-verification',
              ),
            ],
          ),
        );

  /// Change filter category
  void selectCategory(NotificationCategory category) {
    emit(state.copyWith(selectedCategory: category));
  }

  /// Mark all notifications as read
  void markAllAsRead() {
    final updated = state.notifications
        .map((n) => n.copyWith(isRead: true))
        .toList();
    emit(state.copyWith(
      notifications: updated,
      message: 'تم تحديد جميع الإشعارات كمقروءة',
    ));
  }

  /// Mark single notification as read
  void markAsRead(String id) {
    final updated = state.notifications.map((n) {
      if (n.id == id) {
        return n.copyWith(isRead: true);
      }
      return n;
    }).toList();
    emit(state.copyWith(notifications: updated));
  }

  /// Delete notification
  void deleteNotification(String id) {
    final updated = state.notifications.where((n) => n.id != id).toList();
    emit(state.copyWith(
      notifications: updated,
      message: 'تم حذف الإشعار',
    ));
  }
}
