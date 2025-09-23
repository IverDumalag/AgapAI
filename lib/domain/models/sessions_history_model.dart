class SessionHistoryModel {
  final int historyId;
  final int sessionId;
  final int attemptNumber;
  final String audioUrl;
  final Duration duration;
  final DateTime createdAt;

  SessionHistoryModel({
    required this.historyId,
    required this.sessionId,
    required this.attemptNumber,
    required this.audioUrl,
    required this.duration,
    required this.createdAt,
  });

  factory SessionHistoryModel.fromJson(Map<String, dynamic> json) {
    return SessionHistoryModel(
      historyId: json['history_id'] as int,
      sessionId: json['session_id'] as int,
      attemptNumber: (json['attempt_number'] as num).toInt(),
      audioUrl: json['audio_url'] as String,
      duration: _parseDuration(json['duration'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'history_id': historyId,
      'session_id': sessionId,
      'attempt_number': attemptNumber,
      'audio_url': audioUrl,
      'duration': _formatDuration(duration),
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Helper method to parse PostgreSQL time format
  static Duration _parseDuration(String timeString) {
    final parts = timeString.split(':');
    if (parts.length != 3) {
      return Duration.zero;
    }

    try {
      final hours = int.parse(parts[0]);
      final minutes = int.parse(parts[1]);
      final secondsParts = parts[2].split('.');
      final seconds = int.parse(secondsParts[0]);
      final microseconds = secondsParts.length > 1
          ? int.parse(secondsParts[1].padRight(6, '0').substring(0, 6))
          : 0;

      return Duration(
        hours: hours,
        minutes: minutes,
        seconds: seconds,
        microseconds: microseconds,
      );
    } catch (e) {
      return Duration.zero;
    }
  }

  // Helper method to format Duration to PostgreSQL time format
  static String _formatDuration(Duration duration) {
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    final microseconds =
        (duration.inMicroseconds % 1000000).toString().padLeft(6, '0');

    return '$hours:$minutes:$seconds.$microseconds';
  }

  SessionHistoryModel copyWith({
    int? historyId,
    int? sessionId,
    int? attemptNumber,
    String? audioUrl,
    Duration? duration,
    DateTime? createdAt,
  }) {
    return SessionHistoryModel(
      historyId: historyId ?? this.historyId,
      sessionId: sessionId ?? this.sessionId,
      attemptNumber: attemptNumber ?? this.attemptNumber,
      audioUrl: audioUrl ?? this.audioUrl,
      duration: duration ?? this.duration,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'SessionHistoryModel(historyId: $historyId, sessionId: $sessionId, attemptNumber: $attemptNumber, duration: $duration)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SessionHistoryModel && other.historyId == historyId;
  }

  @override
  int get hashCode => historyId.hashCode;
}
