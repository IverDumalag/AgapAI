// Leaderboard period enum
enum LeaderboardPeriod {
  weekly,
  monthly,
  allTime,
}

// Extension to convert string to enum
extension LeaderboardPeriodExtension on LeaderboardPeriod {
  String get displayName {
    switch (this) {
      case LeaderboardPeriod.weekly:
        return 'This Week';
      case LeaderboardPeriod.monthly:
        return 'This Month';
      case LeaderboardPeriod.allTime:
        return 'All Time';
    }
  }

  static LeaderboardPeriod fromString(String period) {
    switch (period) {
      case 'This Week':
        return LeaderboardPeriod.weekly;
      case 'This Month':
        return LeaderboardPeriod.monthly;
      case 'All Time':
      default:
        return LeaderboardPeriod.allTime;
    }
  }
}

// Leaderboard user class
class LeaderboardUser {
  final String userId;
  final String name;
  final String username;
  final int points;
  final int rank;
  final String? avatarUrl;

  LeaderboardUser({
    required this.userId,
    required this.name,
    required this.username,
    required this.points,
    required this.rank,
    this.avatarUrl,
  });

  // Get user initials for avatar
  String get initials {
    if (name.isEmpty) {
      return username.isNotEmpty ? username[0].toUpperCase() : '?';
    }

    final nameParts = name.trim().split(' ');
    if (nameParts.length >= 2) {
      return '${nameParts[0][0]}${nameParts[1][0]}'.toUpperCase();
    } else {
      return nameParts[0][0].toUpperCase();
    }
  }

  // Create from API response map
  factory LeaderboardUser.fromMap(Map<String, dynamic> map) {
    return LeaderboardUser(
      userId: map['user_id'] as String,
      name: map['username'] as String? ?? '', // Using username as name for now
      username: map['username'] as String? ?? '',
      points: (map['total_points'] as num?)?.toInt() ?? 0,
      rank: (map['rank'] as num?)?.toInt() ?? 0,
      avatarUrl: map['avatar_url'] as String?,
    );
  }

  @override
  String toString() {
    return 'LeaderboardUser(userId: $userId, name: $name, points: $points, rank: $rank)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LeaderboardUser && other.userId == userId;
  }

  @override
  int get hashCode => userId.hashCode;
}
