class SessionHistoryScoreModel {
  final int scoreId;
  final double accuracy; // 1-100 scale
  final double fluency; // 1-100 scale
  final double coherence; // 1-100 scale
  final double grammar; // 1-100 scale
  final double vocab; // 1-100 scale
  final double overallScore; // 1-100 scale
  final double speakingRate;
  final String feedbackText;
  final DateTime evaluatedAt;
  final int historyId;
  final Map<String, dynamic>? sessionHistory; // Optional nested session history data

  SessionHistoryScoreModel({
    required this.scoreId,
    required this.accuracy,
    required this.fluency,
    required this.coherence,
    required this.grammar,
    required this.vocab,
    required this.overallScore,
    required this.speakingRate,
    required this.feedbackText,
    required this.evaluatedAt,
    required this.historyId,
    this.sessionHistory,
  });

  factory SessionHistoryScoreModel.fromJson(Map<String, dynamic> json) {
    return SessionHistoryScoreModel(
      scoreId: json['score_id'] as int,
      accuracy: (json['accuracy'] as num).toDouble(),
      fluency: (json['fluency'] as num).toDouble(),
      coherence: (json['coherence'] as num).toDouble(),
      grammar: (json['grammar'] as num).toDouble(),
      vocab: (json['vocab'] as num).toDouble(),
      overallScore: (json['overall_score'] as num).toDouble(),
      speakingRate: (json['speaking_rate'] as num).toDouble(),
      feedbackText: json['feedback_text'] as String,
      evaluatedAt: DateTime.parse(json['evaluated_at'] as String),
      historyId: json['history_id'] as int,
      sessionHistory: json['session_history'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'score_id': scoreId,
      'accuracy': accuracy,
      'fluency': fluency,
      'coherence': coherence,
      'grammar': grammar,
      'vocab': vocab,
      'overall_score': overallScore,
      'speaking_rate': speakingRate,
      'feedback_text': feedbackText,
      'evaluated_at': evaluatedAt.toIso8601String(),
      'history_id': historyId,
      if (sessionHistory != null) 'session_history': sessionHistory,
    };
  }

  SessionHistoryScoreModel copyWith({
    int? scoreId,
    double? accuracy,
    double? fluency,
    double? coherence,
    double? grammar,
    double? vocab,
    double? overallScore,
    double? speakingRate,
    String? feedbackText,
    DateTime? evaluatedAt,
    int? historyId,
    Map<String, dynamic>? sessionHistory,
  }) {
    return SessionHistoryScoreModel(
      scoreId: scoreId ?? this.scoreId,
      accuracy: accuracy ?? this.accuracy,
      fluency: fluency ?? this.fluency,
      coherence: coherence ?? this.coherence,
      grammar: grammar ?? this.grammar,
      vocab: vocab ?? this.vocab,
      overallScore: overallScore ?? this.overallScore,
      speakingRate: speakingRate ?? this.speakingRate,
      feedbackText: feedbackText ?? this.feedbackText,
      evaluatedAt: evaluatedAt ?? this.evaluatedAt,
      historyId: historyId ?? this.historyId,
      sessionHistory: sessionHistory ?? this.sessionHistory,
    );
  }

  @override
  String toString() {
    return 'SessionHistoryScoreModel(scoreId: $scoreId, overallScore: $overallScore, accuracy: $accuracy, historyId: $historyId, hasSessionHistory: ${sessionHistory != null})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SessionHistoryScoreModel && other.scoreId == scoreId;
  }

  @override
  int get hashCode => scoreId.hashCode;

  // Helper methods for working with 1-100 scale scores

  /// Convert overall score to 0-1 range for compatibility with existing UI components
  double get overallScoreAsRatio => (overallScore / 100.0).clamp(0.0, 1.0);

  /// Get overall score as formatted string for display
  String get overallScoreFormatted => '${overallScore.round()}%';

  /// Calculate overall score from individual components (1-100 scale)
  static double calculateOverallScore({
    required double accuracy,
    required double fluency,
    required double coherence,
    required double grammar,
    required double vocab,
  }) {
    return (accuracy + fluency + coherence + grammar + vocab) / 5.0;
  }
}
