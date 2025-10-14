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

// Rank change enum
enum RankChange {
  up,
  down,
  same,
  new_entry,
}

// Leaderboard user class
class LeaderboardUser {
  final String userId;
  final String name;
  final String username;
  final String? firstName;
  final String? lastName;
  final int points;
  final int rank;
  final String? avatarUrl;
  final int? previousRank;

  LeaderboardUser({
    required this.userId,
    required this.name,
    required this.username,
    this.firstName,
    this.lastName,
    required this.points,
    required this.rank,
    this.avatarUrl,
    this.previousRank,
  });
  
  // Get full name (firstName + lastName) or fallback to username
  String get fullName {
    if (firstName != null && lastName != null && firstName!.isNotEmpty && lastName!.isNotEmpty) {
      return '$firstName $lastName'.trim();
    } else if (firstName != null && firstName!.isNotEmpty) {
      return firstName!;
    } else if (name.isNotEmpty && name != username) {
      return name;
    }
    return username;
  }
  
  // Calculate rank change
  RankChange get rankChange {
    if (previousRank == null) {
      return RankChange.new_entry;
    } else if (rank < previousRank!) {
      return RankChange.up;
    } else if (rank > previousRank!) {
      return RankChange.down;
    }
    return RankChange.same;
  }
  
  // Get rank difference (positive = moved up)
  int? get rankDifference {
    if (previousRank == null) return null;
    return previousRank! - rank;
  }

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
      name: map['name'] as String? ?? map['username'] as String? ?? '',
      username: map['username'] as String? ?? '',
      firstName: map['first_name'] as String?,
      lastName: map['last_name'] as String?,
      points: (map['total_points'] as num?)?.toInt() ?? 0,
      rank: (map['rank'] as num?)?.toInt() ?? 0,
      avatarUrl: map['avatar_url'] as String?,
      previousRank: (map['previous_rank'] as num?)?.toInt(),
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
