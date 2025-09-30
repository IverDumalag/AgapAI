import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:agapai/data/models/notification_model.dart';

class NotificationService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Fetch user notifications using RPC function
  Future<List<NotificationModel>> getUserNotifications() async {
    try {
      final response = await _supabase.rpc('get_user_notifications');

      return (response as List<dynamic>)
          .map((json) => NotificationModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error fetching notifications: $e');
      return [];
    }
  }

  /// Mark notification as read
  Future<void> markNotificationAsRead(String notificationId) async {
    try {
      await _supabase.rpc('mark_notification_read', params: {
        'notification_id': notificationId,
      });
    } catch (e) {
      print('Error marking notification as read: $e');
      rethrow;
    }
  }

  /// Mark all notifications as read for current user
  Future<void> markAllNotificationsAsRead() async {
    try {
      await _supabase.rpc('mark_all_notifications_read');
    } catch (e) {
      print('Error marking all notifications as read: $e');
      rethrow;
    }
  }

  /// Get unread notification count
  Future<int> getUnreadNotificationCount() async {
    try {
      final response = await _supabase.rpc('get_unread_notification_count');
      return response as int;
    } catch (e) {
      print('Error getting unread notification count: $e');
      return 0;
    }
  }

  /// Subscribe to realtime notifications
  Stream<List<NotificationModel>> subscribeToNotifications() {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return Stream.value([]);

    return _supabase
        .from('notifications')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .map((data) => data
            .map((json) => NotificationModel.fromJson(json))
            .toList());
  }
}