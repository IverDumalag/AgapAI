class PointsModel {
  final int pointId;
  final String userId;
  final String activityName;
  final int points;
  final DateTime dateAwarded;
  final int? historyId;

  PointsModel({
    required this.pointId,
    required this.userId,
    required this.activityName,
    required this.points,
    required this.dateAwarded,
    this.historyId,
  });

  factory PointsModel.fromJson(Map<String, dynamic> json) {
    return PointsModel(
      pointId: json['point_id'] as int,
      userId: json['user_id'] as String,
      activityName: json['activity_name'] as String,
      points: (json['points'] as num).toInt(),
      dateAwarded: DateTime.parse(json['date_awarded'] as String),
      historyId: json['history_id'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'point_id': pointId,
      'user_id': userId,
      'activity_name': activityName,
      'points': points,
      'date_awarded': dateAwarded.toIso8601String(),
      'history_id': historyId,
    };
  }

  PointsModel copyWith({
    int? pointId,
    String? userId,
    String? activityName,
    int? points,
    DateTime? dateAwarded,
    int? historyId,
  }) {
    return PointsModel(
      pointId: pointId ?? this.pointId,
      userId: userId ?? this.userId,
      activityName: activityName ?? this.activityName,
      points: points ?? this.points,
      dateAwarded: dateAwarded ?? this.dateAwarded,
      historyId: historyId ?? this.historyId,
    );
  }

  @override
  String toString() {
    return 'PointsModel(pointId: $pointId, userId: $userId, activityName: $activityName, points: $points, dateAwarded: $dateAwarded)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PointsModel && other.pointId == pointId;
  }

  @override
  int get hashCode => pointId.hashCode;
}
