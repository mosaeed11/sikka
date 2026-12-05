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

  /// Mark single notification as read in Supabase
  Future<void> markAsRead(String notificationId) async {
    if (!isConnected || notificationId.isEmpty) return;
    try {
      await _client!
          .from('notifications')
          .update({'is_read': true})
          .eq('id', notificationId);
    } catch (e) {
      debugPrint('Error in NotificationsRepo.markAsRead: $e');
    }
  }

  /// Mark all notifications for a user as read in Supabase
  Future<void> markAllAsRead(String userId) async {
    if (!isConnected || userId.isEmpty) return;
    try {
      await _client!
          .from('notifications')
          .update({'is_read': true})
          .eq('user_id', userId)
          .eq('is_read', false);
    } catch (e) {
      debugPrint('Error in NotificationsRepo.markAllAsRead: $e');
    }
  }

  /// Delete notification from Supabase
  Future<void> deleteNotification(String notificationId) async {
    if (!isConnected || notificationId.isEmpty) return;
    try {
      await _client!
          .from('notifications')
          .delete()
          .eq('id', notificationId);
    } catch (e) {
      debugPrint('Error in NotificationsRepo.deleteNotification: $e');
    }
  }
}
