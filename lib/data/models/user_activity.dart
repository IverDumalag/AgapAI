enum ActivityType { points, score, activity, session, notification, unknown }

ActivityType _parseType(String? s) {
  switch (s) {
    case 'points': return ActivityType.points;
    case 'score': return ActivityType.score;
    case 'activity': return ActivityType.activity;
    case 'session': return ActivityType.session;
    case 'notification': return ActivityType.notification;
    default: return ActivityType.unknown;
  }
}

class UserActivity {
  final DateTime eventTs;        // from RPC: event_ts
  final DateTime eventDate;      // local-day computed on server: event_date
  final ActivityType type;
  final String title;
  final String message;
  final int? points;
  final int? sessionId;
  final String? sessionName;
  final int? historyId;
  final Map<String, dynamic> extra;

  UserActivity({
    required this.eventTs,
    required this.eventDate,
    required this.type,
    required this.title,
    required this.message,
    this.points,
    this.sessionId,
    this.sessionName,
    this.historyId,
    required this.extra,
  });

  factory UserActivity.fromJson(Map<String, dynamic> j) => UserActivity(
    eventTs: DateTime.parse(j['event_ts'] as String),
    eventDate: DateTime.parse(j['event_date'] as String),
    type: _parseType(j['type'] as String?),
    title: (j['title'] as String?) ?? '',
    message: (j['message'] as String?) ?? '',
    points: (j['points'] as num?)?.toInt(),
    sessionId: j['session_id'] as int?,
    sessionName: j['session_name'] as String?,
    historyId: j['history_id'] as int?,
    extra: (j['extra'] as Map?)?.cast<String, dynamic>() ?? const {},
  );
}