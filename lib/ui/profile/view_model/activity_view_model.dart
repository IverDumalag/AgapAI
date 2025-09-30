import 'package:flutter/foundation.dart';
import 'package:agapai/data/models/user_activity.dart';
import 'package:agapai/data/services/activity_service.dart';

class ActivityViewModel extends ChangeNotifier {
  final _svc = ActivityService();

  bool isLoading = false;
  bool isPaging = false;
  bool hasMore = true;
  DateTime? _cursor; // pass as p_before
  final List<UserActivity> items = [];

  Future<void> loadInitial({int? recentDays}) async {
    isLoading = true; notifyListeners();
    try {
      final page = await _svc.fetchPage(limit: 50, days: recentDays, includeNotifs: true);
      items
        ..clear()
        ..addAll(page.items);
      _cursor = page.nextBefore;
      hasMore = page.hasMore;
    } finally {
      isLoading = false; notifyListeners();
    }
  }

  Future<void> loadMore() async {
    if (isPaging || !hasMore) return;
    isPaging = true; notifyListeners();
    try {
      final page = await _svc.fetchPage(limit: 50, before: _cursor, includeNotifs: true);
      items.addAll(page.items);
      _cursor = page.nextBefore;
      hasMore = page.hasMore;
    } finally {
      isPaging = false; notifyListeners();
    }
  }
}