// lib/data/models/app_notification.dart
enum NotificationType { achievement, sessionComplete, reminder, update, social }

NotificationType parseNotificationType(String s) {
  switch (s.toLowerCase()) {
    case 'achievement': return NotificationType.achievement;
    case 'session_complete':
    case 'sessioncomplete': return NotificationType.sessionComplete;
    case 'reminder': return NotificationType.reminder;
    case 'update': return NotificationType.update;
    case 'social': return NotificationType.social;
    default: return NotificationType.update;
  }
}

class AppNotification {
  final int id;
  final String userId;
  final String title;
  final String message;
  final NotificationType type;
  final bool isRead;
  final DateTime createdAt;
  final String? actionUrl;

  AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    required this.createdAt,
    this.actionUrl,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as int,
      userId: json['user_id'] as String,
      title: json['title'] as String,
      message: json['message'] as String,
      type: parseNotificationType(json['type'] as String),
      isRead: json['is_read'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      actionUrl: json['action_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'message': message,
      'type': type.toString().split('.').last,
      'is_read': isRead,
      'created_at': createdAt.toIso8601String(),
      'action_url': actionUrl,
    };
  }
}