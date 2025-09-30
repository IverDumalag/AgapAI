import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_activity.dart';

final _sb = Supabase.instance.client;

class ActivityPage {
  final List<UserActivity> items;
  final DateTime? nextBefore; // pass this back into fetchPage(before: ...)
  final bool hasMore;

  ActivityPage({required this.items, required this.nextBefore, required this.hasMore});
}

class ActivityService {
  /// Fetch a page from the activity_feed RPC with keyset pagination.
  ///
  /// - [limit]        : page size
  /// - [before]       : pass the last page's `nextBefore` (or last item's `eventTs`)
  /// - [days]         : set to show only recent window (e.g., 7); null = all-time
  /// - [includeNotifs]: include notifications in the unified feed
  /// - [tz]           : server-side local day (default Asia/Manila)
  Future<ActivityPage> fetchPage({
    int limit = 50,
    DateTime? before,
    int? days,
    bool includeNotifs = true,
    String tz = 'Asia/Manila',
  }) async {
    final params = <String, dynamic>{
      'p_limit': limit,
      'p_include_notifications': includeNotifs,
      'p_tz': tz,
    };
    if (before != null) params['p_before'] = before.toIso8601String();
    if (days != null) params['p_days'] = days;

    final res = await _sb.rpc('activity_feed', params: params);
    final list = (res as List).cast<Map<String, dynamic>>();
    final items = list.map(UserActivity.fromJson).toList();

    // When fewer than limit returned, we've exhausted the feed.
    final hasMore = items.length == limit;
    final nextBefore = items.isNotEmpty ? items.last.eventTs : before;

    return ActivityPage(items: items, nextBefore: nextBefore, hasMore: hasMore);
  }
}