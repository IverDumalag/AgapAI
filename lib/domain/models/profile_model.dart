class ProfileModel {
  final int profileId;
  final String userId;
  final String? avatarUrl;
  final int totalPoints;
  final int currentStreak;
  final int highestStreak;
  final DateTime? lastActivityDate;
  final String username;
  final String firstName;
  final String lastName;

  ProfileModel({
    required this.profileId,
    required this.userId,
    this.avatarUrl,
    required this.totalPoints,
    required this.currentStreak,
    required this.highestStreak,
    this.lastActivityDate,
    required this.username,
    required this.firstName,
    required this.lastName,
  });

  String get fullName => '$firstName $lastName'.trim();

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      profileId: json['profile_id'] as int,
      userId: json['user_id'] as String,
      avatarUrl: json['avatar_url'] as String?,
      totalPoints: (json['total_points'] as num?)?.toInt() ?? 0,
      currentStreak: (json['current_streak'] as num?)?.toInt() ?? 0,
      highestStreak: (json['highest_streak'] as num?)?.toInt() ?? 0,
      lastActivityDate: json['last_activity_date'] != null
          ? DateTime.parse(json['last_activity_date'] as String)
          : null,
      username: json['username'] as String,
      firstName: json['first_name'] as String,
      lastName: json['last_name'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'profile_id': profileId,
      'user_id': userId,
      'avatar_url': avatarUrl,
      'total_points': totalPoints,
      'current_streak': currentStreak,
      'highest_streak': highestStreak,
      'last_activity_date': lastActivityDate?.toIso8601String(),
      'username': username,
      'first_name': firstName,
      'last_name': lastName,
    };
  }

  // Create a copy with updated fields
  ProfileModel copyWith({
    int? profileId,
    String? userId,
    String? avatarUrl,
    int? totalPoints,
    int? currentStreak,
    int? highestStreak,
    DateTime? lastActivityDate,
    String? username,
    String? firstName,
    String? lastName,
  }) {
    return ProfileModel(
      profileId: profileId ?? this.profileId,
      userId: userId ?? this.userId,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      totalPoints: totalPoints ?? this.totalPoints,
      currentStreak: currentStreak ?? this.currentStreak,
      highestStreak: highestStreak ?? this.highestStreak,
      lastActivityDate: lastActivityDate ?? this.lastActivityDate,
      username: username ?? this.username,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
    );
  }

  @override
  String toString() {
    return 'ProfileModel(profileId: $profileId, userId: $userId, username: $username, fullName: $fullName, totalPoints: $totalPoints, currentStreak: $currentStreak)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProfileModel && other.profileId == profileId;
  }

  @override
  int get hashCode => profileId.hashCode;
}
