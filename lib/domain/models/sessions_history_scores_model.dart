class SessionHistoryScoreModel {
  final int scoreId;
  final double accuracy;
  final double fluency;
  final double coherence;
  final double grammar;
  final double vocab;
  final double overallScore;
  final double speakingRate;
  final String feedbackText;
  final DateTime evaluatedAt;
  final int historyId;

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
    );
  }

  @override
  String toString() {
    return 'SessionHistoryScoreModel(scoreId: $scoreId, overallScore: $overallScore, accuracy: $accuracy, historyId: $historyId)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SessionHistoryScoreModel && other.scoreId == scoreId;
  }

  @override
  int get hashCode => scoreId.hashCode;
}
