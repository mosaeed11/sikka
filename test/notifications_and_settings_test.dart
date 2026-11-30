import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sikka/features/notifications/data/notification_model.dart';
import 'package:sikka/features/notifications/logic/notifications_cubit.dart';
import 'package:sikka/features/notifications/presentation/notifications_screen.dart';
import 'package:sikka/features/profile/presentation/settings_screen.dart';

void main() {
  group('NotificationsCubit Unit Tests', () {
    test('initial state has notifications and unread count', () {
      final cubit = NotificationsCubit();
      expect(cubit.state.notifications.isNotEmpty, true);
      expect(cubit.state.unreadCount, 2);
      cubit.close();
    });

    test('selectCategory filters notifications list', () {
      final cubit = NotificationsCubit();
      cubit.selectCategory(NotificationCategory.financial);
      expect(cubit.state.selectedCategory, NotificationCategory.financial);
      expect(cubit.state.filteredNotifications.length, 1);
      cubit.close();
    });

    test('markAllAsRead marks all notifications as read', () {
      final cubit = NotificationsCubit();
      cubit.markAllAsRead();
      expect(cubit.state.unreadCount, 0);
      cubit.close();
    });
  });

  group('NotificationsScreen Widget Tests', () {
    testWidgets('renders filter pills and notification cards', (tester) async {
      final cubit = NotificationsCubit();

      await tester.pumpWidget(
        MaterialApp(
          home: NotificationsScreen(cubit: cubit),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('الإشعارات'), findsOneWidget);
      expect(find.text('الكل'), findsOneWidget);
      expect(find.text('تنبيهات المسار'), findsOneWidget);
      expect(find.text('طلبات الرحلات'), findsOneWidget);
      expect(find.text('لقينا رحلة متوافقة مع مسارك!'), findsOneWidget);

      cubit.close();
    });
  });

  group('SettingsScreen Widget Tests', () {
    testWidgets('renders settings rows and switches', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: SettingsScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('الإعدادات'), findsOneWidget);
      expect(find.text('لغة التطبيق'), findsOneWidget);
      expect(find.text('المظهر'), findsOneWidget);
      expect(find.text('تنبيهات الرحلات المتطابقة الفورية'), findsOneWidget);
      expect(find.text('عن سِكّة وروح المجتمع'), findsOneWidget);
    });
  });
}
