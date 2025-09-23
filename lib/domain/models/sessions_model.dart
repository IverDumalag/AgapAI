class SessionModel {
  final int sessionId;
  final String userId;
  final String sessionName;
  final String summaryText;
  final String? sessionImageUrl;
  final int categoryId;
  final bool isPublic;
  final int numOfListens;
  final DateTime dateCreated;
  final int activeHistoryId;

  SessionModel({
    required this.sessionId,
    required this.userId,
    required this.sessionName,
    required this.summaryText,
    this.sessionImageUrl,
    required this.categoryId,
    required this.isPublic,
    required this.numOfListens,
    required this.dateCreated,
    required this.activeHistoryId,
  });

  factory SessionModel.fromJson(Map<String, dynamic> json) {
    return SessionModel(
      sessionId: json['session_id'] as int,
      userId: json['user_id'] as String,
      sessionName: json['session_name'] as String,
      summaryText: json['summary_text'] as String,
      sessionImageUrl: json['session_image_url'] as String?,
      categoryId: json['category_id'] as int,
      isPublic: json['public'] as bool,
      numOfListens: (json['num_of_listens'] as num?)?.toInt() ?? 0,
      dateCreated: DateTime.parse(json['date_created'] as String),
      activeHistoryId: json['active_history_id'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'session_id': sessionId,
      'user_id': userId,
      'session_name': sessionName,
      'summary_text': summaryText,
      'session_image_url': sessionImageUrl,
      'category_id': categoryId,
      'public': isPublic,
      'num_of_listens': numOfListens,
      'date_created': dateCreated.toIso8601String(),
      'active_history_id': activeHistoryId,
    };
  }

  SessionModel copyWith({
    int? sessionId,
    String? userId,
    String? sessionName,
    String? summaryText,
    String? sessionImageUrl,
    int? categoryId,
    bool? isPublic,
    int? numOfListens,
    DateTime? dateCreated,
    int? activeHistoryId,
  }) {
    return SessionModel(
      sessionId: sessionId ?? this.sessionId,
      userId: userId ?? this.userId,
      sessionName: sessionName ?? this.sessionName,
      summaryText: summaryText ?? this.summaryText,
      sessionImageUrl: sessionImageUrl ?? this.sessionImageUrl,
      categoryId: categoryId ?? this.categoryId,
      isPublic: isPublic ?? this.isPublic,
      numOfListens: numOfListens ?? this.numOfListens,
      dateCreated: dateCreated ?? this.dateCreated,
      activeHistoryId: activeHistoryId ?? this.activeHistoryId,
    );
  }

  @override
  String toString() {
    return 'SessionModel(sessionId: $sessionId, sessionName: $sessionName, userId: $userId, categoryId: $categoryId, numOfListens: $numOfListens)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SessionModel && other.sessionId == sessionId;
  }

  @override
  int get hashCode => sessionId.hashCode;
}
