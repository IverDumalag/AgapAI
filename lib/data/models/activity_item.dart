// lib/data/models/activity_item.dart
enum ActivitySource { points, notification, session, attempt, score }

ActivitySource parseSource(String s) {
  switch (s) {
    case 'points': return ActivitySource.points;
    case 'notification': return ActivitySource.notification;
    case 'session': return ActivitySource.session;
    case 'attempt': return ActivitySource.attempt;
    case 'score': return ActivitySource.score;
    default: return ActivitySource.notification;
  }
}

class ActivityItem {
  final int id;
  final ActivitySource source;
  final String type;           // e.g. 'daily_checkin', 'session_created'
  final String title;
  final String message;
  final int? points;
  final DateTime eventTime;
  final bool? isRead;          // notifications only
  final int? sessionId;
  final int? historyId;
  final Map<String, dynamic> extra;

  ActivityItem({
    required this.id,
    required this.source,
    required this.type,
    required this.title,
    required this.message,
    required this.eventTime,
    this.points,
    this.isRead,
    this.sessionId,
    this.historyId,
    this.extra = const {},
  });

  factory ActivityItem.fromJson(Map<String, dynamic> j) => ActivityItem(
    id: j['id'] as int,
    source: parseSource(j['source'] as String),
    type: j['type'] as String,
    title: j['title'] as String,
    message: j['message'] as String,
    points: (j['points_val'] as num?)?.toInt(),
    eventTime: DateTime.parse(j['event_time'] as String),
    isRead: j['is_read'] as bool?,
    sessionId: j['session_id'] as int?,
    historyId: j['history_id'] as int?,
    extra: (j['extra'] as Map?)?.cast<String, dynamic>() ?? const {},
  );
}