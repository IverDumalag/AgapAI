import 'package:agapai/domain/models/sessions_model.dart';

class PendingDeletionModel {
  final int sessionId;
  final String sessionName;
  final DateTime markedForDeletionAt;
  final String userId;

  PendingDeletionModel({
    required this.sessionId,
    required this.sessionName,
    required this.markedForDeletionAt,
    required this.userId,
  });

  factory PendingDeletionModel.fromSession(SessionModel session) {
    return PendingDeletionModel(
      sessionId: session.sessionId,
      sessionName: session.sessionName,
      markedForDeletionAt: DateTime.now(),
      userId: session.userId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'session_id': sessionId,
      'session_name': sessionName,
      'marked_for_deletion_at': markedForDeletionAt.toIso8601String(),
      'user_id': userId,
    };
  }

  factory PendingDeletionModel.fromJson(Map<String, dynamic> json) {
    return PendingDeletionModel(
      sessionId: json['session_id'] as int,
      sessionName: json['session_name'] as String,
      markedForDeletionAt:
          DateTime.parse(json['marked_for_deletion_at'] as String),
      userId: json['user_id'] as String,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PendingDeletionModel && other.sessionId == sessionId;
  }

  @override
  int get hashCode => sessionId.hashCode;

  /// Check if this pending deletion has expired (10 minutes)
  bool get isExpired {
    final now = DateTime.now();
    final expiryTime =
        markedForDeletionAt.add(const Duration(minutes: 10, seconds: 1));
    return now.isAfter(expiryTime);
  }

  /// Get remaining time before automatic deletion
  Duration get timeUntilExpiry {
    final now = DateTime.now();
    final expiryTime =
        markedForDeletionAt.add(const Duration(minutes: 10, seconds: 1));
    final remaining = expiryTime.difference(now);
    return remaining.isNegative ? Duration.zero : remaining;
  }

  /// Get expiry time
  DateTime get expiryTime {
    return markedForDeletionAt.add(const Duration(minutes: 10, seconds: 1));
  }
}
