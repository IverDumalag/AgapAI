// lib/ui/activity/view_model/activity_view_model.dart
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:agapai/data/models/activity_item.dart';
import 'package:agapai/data/services/activity_service.dart';

class ActivityViewModel extends ChangeNotifier {
  final _svc = ActivityService();

  List<ActivityItem> items = [];
  bool isLoading = false;
  bool hasMore = true;
  DateTime? _cursor;

  RealtimeChannel? _realtime;

  Future<void> loadInitial({int recentDays = 30}) async {
    isLoading = true; hasMore = true; _cursor = null; notifyListeners();
    try {
      items = await _svc.getActivity(limit: 50);
      _cursor = items.isEmpty ? null : items.last.eventTime;
      _subscribeRealtime();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMore() async {
    if (!hasMore || isLoading) return;
    isLoading = true; notifyListeners();
    try {
      final page = await _svc.getActivity(limit: 50, before: _cursor);
      if (page.isEmpty) {
        hasMore = false;
      } else {
        items.addAll(page);
        _cursor = items.last.eventTime;
      }
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void _subscribeRealtime() {
    _realtime?.unsubscribe();
    final uid = Supabase.instance.client.auth.currentUser?.id;
    if (uid == null) return;

    _realtime = Supabase.instance.client
      .channel('activity-live-$uid')
      .onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'points',
        callback: (_) => _refreshHead(),
      )
      .onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'notifications',
        callback: (_) => _refreshHead(),
      )
      .onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'sessions',
        callback: (_) => _refreshHead(),
      )
      .onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'session_history',
        callback: (_) => _refreshHead(),
      )
      .onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'session_history_scores',
        callback: (_) => _refreshHead(),
      )
      .subscribe();
  }

  Future<void> _refreshHead() async {
    final head = await _svc.getActivity(limit: 20);
    final seen = <String>{ for (final a in items.take(200)) '${a.source}-${a.id}' };
    final merged = [
      ...head.where((a) => !seen.contains('${a.source}-${a.id}')),
      ...items,
    ]..sort((a,b) => b.eventTime.compareTo(a.eventTime));

    items = merged;
    _cursor = items.isEmpty ? null : items.last.eventTime;
    notifyListeners();
  }

  @override
  void dispose() {
    _realtime?.unsubscribe();
    super.dispose();
  }
}