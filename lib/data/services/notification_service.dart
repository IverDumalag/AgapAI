// lib/data/services/notifications_service.dart
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/app_notification.dart';

final _sb = Supabase.instance.client;

class NotificationsService {
  Future<List<AppNotification>> fetch({
    int limit = 50,
    DateTime? before,
    bool onlyUnread = false,
  }) async {
    // JSON-param call
    final res = await _sb.rpc('get_user_notifications', params: {
      'params': {
        'limit': limit,
        if (before != null) 'before': before.toIso8601String(),
        'only_unread': onlyUnread,
      }
    });
    final rows = (res as List).cast<Map<String, dynamic>>();
    return rows.map(AppNotification.fromJson).toList();
  }

  Future<int> unreadCount() async {
    final res = await _sb.rpc('get_unread_notification_count');
    return (res as int?) ?? 0;
  }

  Future<void> markOneRead(int id) async {
    await _sb.rpc('mark_notification_read', params: {'p_id': id});
  }

  Future<void> markAllRead() async {
    await _sb.rpc('mark_all_notifications_read');
  }
}