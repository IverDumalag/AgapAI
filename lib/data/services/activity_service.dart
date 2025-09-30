// lib/data/services/activity_service.dart
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/activity_item.dart';

final _sb = Supabase.instance.client;

class ActivityService {
  Future<List<ActivityItem>> getActivity({
    int limit = 50,
    DateTime? before,
    List<String>? types, // e.g. ['session_created','attempt_recorded']
  }) async {
    final params = <String, dynamic>{'p_limit': limit};
    if (before != null) params['p_before'] = before.toIso8601String();
    if (types != null && types.isNotEmpty) params['p_types'] = types;

    final res = await _sb.rpc('user_activity', params: params);
    final list = (res as List).cast<Map<String, dynamic>>();
    return list.map(ActivityItem.fromJson).toList();
  }

  Future<List<ActivityItem>> getRecent({int days = 7, int limit = 100}) async {
    final res = await _sb.rpc('recent_activity', params: {
      'p_days': days,
      'p_limit': limit,
    });
    final list = (res as List).cast<Map<String, dynamic>>();
    return list.map(ActivityItem.fromJson).toList();
  }
}