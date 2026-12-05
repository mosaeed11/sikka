import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/config/supabase_config.dart';

/// Repository for Notifications (تنبيهات قبول الرحلات والطلبات والمديونيات)
class NotificationsRepo {
  final SupabaseClient? _client;

  NotificationsRepo({SupabaseClient? client})
      : _client = client ?? (SupabaseConfig.isInitialized ? SupabaseConfig.client : null);

  bool get isConnected => _client != null && SupabaseConfig.isInitialized;

  /// Fetch user notifications from Supabase
  Future<List<Map<String, dynamic>>> getMyNotifications(String userId) async {
    if (!isConnected || userId.isEmpty) {
      return [];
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
