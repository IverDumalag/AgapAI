enum NotificationType {
  achievement,
  sessionComplete,
  reminder,
  update,
  social,
}

class NotificationItem {
  final String id;
  final String title;
  final String message;
  final DateTime timestamp;
  final bool isRead;
  final NotificationType type;
  final String? actionUrl;

  NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    required this.isRead,
    required this.type,
    this.actionUrl,
  });
}

class NotificationModel {
  final String id;
  final String userId;
  final String title;
  final String message;
  final NotificationType type;
  final bool isRead;
  final DateTime createdAt;
  final String? actionUrl;

  NotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    required this.createdAt,
    this.actionUrl,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      title: json['title'] as String,
      message: json['message'] as String,
      type: _parseNotificationType(json['type'] as String),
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

  // Convert to NotificationItem for UI compatibility
  NotificationItem toNotificationItem() {
    return NotificationItem(
      id: id,
      title: title,
      message: message,
      timestamp: createdAt,
      isRead: isRead,
      type: type,
      actionUrl: actionUrl,
    );
  }

  static NotificationType _parseNotificationType(String type) {
    switch (type.toLowerCase()) {
      case 'achievement':
        return NotificationType.achievement;
      case 'session_complete':
      case 'sessioncomplete':
        return NotificationType.sessionComplete;
      case 'reminder':
        return NotificationType.reminder;
      case 'update':
        return NotificationType.update;
      case 'social':
        return NotificationType.social;
      default:
        return NotificationType.update;
    }
  }
}