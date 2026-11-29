import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/config/supabase_config.dart';

/// Repository for Notifications (تنبيهات قبول الرحلات والطلبات والمديونيات)
class NotificationsRepo {
  final SupabaseClient? _client;

  NotificationsRepo({SupabaseClient? client})
      : _client = client ?? (SupabaseConfig.isInitialized ? SupabaseConfig.client : null);

  bool get isConnected => _client != null && SupabaseConfig.isInitialized;

  /// Fetch user notifications
  Future<List<Map<String, dynamic>>> getMyNotifications(String userId) async {
    if (!isConnected) {
      return [
        {
          'id': 'notif_1',
          'title': 'تم تأكيد حجز مقعدك!',
          'body': 'الكابتن أحمد محمود أكد حجزك في رحلة الغد إلى التجمع الخامس.',
          'type': 'booking_accepted',
          'created_at': DateTime.now().toIso8601String(),
        },
      ];
    }

    try {
      final response = await _client!
          .from('notifications')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .limit(30);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('Error in NotificationsRepo.getMyNotifications: $e');
      return [];
    }
  }
}
