class SessionArchiveModel {
  final int archiveId;
  final DateTime archivedAt;
  final String? archivedBy;
  final String? archiveReason;
  final int originalSessionId;
  final int? originalHistoryId;
  final int? originalScoreId;

  // Session data
  final String sessionUserId;
  final String sessionName;
  final String summaryText;
  final String? sessionImageUrl;
  final int categoryId;
  final bool isPublic;
  final int numOfListens;
  final DateTime sessionDateCreated;

  // History data
  final int? attemptNumber;
  final String? audioUrl;
  final Duration? duration;
  final DateTime? historyCreatedAt;

  // Scores data
  final double? accuracy;
  final double? fluency;
  final double? coherence;
  final double? grammar;
  final double? vocab;
  final double? overallScore;
  final double? speakingRate;
  final String? feedbackText;
  final DateTime? evaluatedAt;

  SessionArchiveModel({
    required this.archiveId,
    required this.archivedAt,
    this.archivedBy,
    this.archiveReason,
    required this.originalSessionId,
    this.originalHistoryId,
    this.originalScoreId,
    required this.sessionUserId,
    required this.sessionName,
    required this.summaryText,
    this.sessionImageUrl,
    required this.categoryId,
    required this.isPublic,
    required this.numOfListens,
    required this.sessionDateCreated,
    this.attemptNumber,
    this.audioUrl,
    this.duration,
    this.historyCreatedAt,
    this.accuracy,
    this.fluency,
    this.coherence,
    this.grammar,
    this.vocab,
    this.overallScore,
    this.speakingRate,
    this.feedbackText,
    this.evaluatedAt,
  });

  factory SessionArchiveModel.fromJson(Map<String, dynamic> json) {
    return SessionArchiveModel(
      archiveId: json['archive_id'] as int,
      archivedAt: DateTime.parse(json['archived_at'] as String),
      archivedBy: json['archived_by'] as String?,
      archiveReason: json['archive_reason'] as String?,
      originalSessionId: json['original_session_id'] as int,
      originalHistoryId: json['original_history_id'] as int?,
      originalScoreId: json['original_score_id'] as int?,
      sessionUserId: json['session_user_id'] as String,
      sessionName: json['session_name'] as String,
      summaryText: json['summary_text'] as String,
      sessionImageUrl: json['session_image_url'] as String?,
      categoryId: json['category_id'] as int,
      isPublic: json['is_public'] as bool,
      numOfListens: (json['num_of_listens'] as num?)?.toInt() ?? 0,
      sessionDateCreated:
          DateTime.parse(json['session_date_created'] as String),
      attemptNumber: json['attempt_number'] as int?,
      audioUrl: json['audio_url'] as String?,
      duration: json['duration'] != null
          ? _parseDuration(json['duration'] as String)
          : null,
      historyCreatedAt: json['history_created_at'] != null
          ? DateTime.parse(json['history_created_at'] as String)
          : null,
      accuracy: (json['accuracy'] as num?)?.toDouble(),
      fluency: (json['fluency'] as num?)?.toDouble(),
      coherence: (json['coherence'] as num?)?.toDouble(),
      grammar: (json['grammar'] as num?)?.toDouble(),
      vocab: (json['vocab'] as num?)?.toDouble(),
      overallScore: (json['overall_score'] as num?)?.toDouble(),
      speakingRate: (json['speaking_rate'] as num?)?.toDouble(),
      feedbackText: json['feedback_text'] as String?,
      evaluatedAt: json['evaluated_at'] != null
          ? DateTime.parse(json['evaluated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'archive_id': archiveId,
      'archived_at': archivedAt.toIso8601String(),
      'archived_by': archivedBy,
      'archive_reason': archiveReason,
      'original_session_id': originalSessionId,
      'original_history_id': originalHistoryId,
      'original_score_id': originalScoreId,
      'session_user_id': sessionUserId,
      'session_name': sessionName,
      'summary_text': summaryText,
      'session_image_url': sessionImageUrl,
      'category_id': categoryId,
      'is_public': isPublic,
      'num_of_listens': numOfListens,
      'session_date_created': sessionDateCreated.toIso8601String(),
      'attempt_number': attemptNumber,
      'audio_url': audioUrl,
      'duration': duration != null ? _formatDuration(duration!) : null,
      'history_created_at': historyCreatedAt?.toIso8601String(),
      'accuracy': accuracy,
      'fluency': fluency,
      'coherence': coherence,
      'grammar': grammar,
      'vocab': vocab,
      'overall_score': overallScore,
      'speaking_rate': speakingRate,
      'feedback_text': feedbackText,
      'evaluated_at': evaluatedAt?.toIso8601String(),
    };
  }

  /// Parse PostgreSQL time format to Duration
  static Duration _parseDuration(String duration) {
    final parts = duration.split(':');
    if (parts.length != 3) return Duration.zero;

    final hours = int.tryParse(parts[0]) ?? 0;
    final minutes = int.tryParse(parts[1]) ?? 0;

    // Handle seconds with possible microseconds
    final secondsParts = parts[2].split('.');
    final seconds = int.tryParse(secondsParts[0]) ?? 0;
    final microseconds = secondsParts.length > 1
        ? int.tryParse(secondsParts[1].padRight(6, '0').substring(0, 6)) ?? 0
        : 0;

    return Duration(
      hours: hours,
      minutes: minutes,
      seconds: seconds,
      microseconds: microseconds,
    );
  }

  /// Format Duration to PostgreSQL time format
  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;
    final microseconds = duration.inMicroseconds % 1000000;

    return '${hours.toString().padLeft(2, '0')}:'
        '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}.'
        '${microseconds.toString().padLeft(6, '0')}';
  }

  @override
  String toString() {
    return 'SessionArchiveModel(archiveId: $archiveId, sessionName: $sessionName, originalSessionId: $originalSessionId)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SessionArchiveModel && other.archiveId == archiveId;
  }

  @override
  int get hashCode => archiveId.hashCode;
}
