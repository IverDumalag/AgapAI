import 'package:flutter/material.dart';

class LeaderboardUser {
  final String id;
  final String name;
  final int points;
  final String avatarUrl;

  LeaderboardUser({
    required this.id,
    required this.name,
    required this.points,
    required this.avatarUrl,
  });

  // Generate initials from name
  String get initials {
    return name.split(' ').map((word) => word.isNotEmpty ? word[0] : '').join('').toUpperCase();
  }
}

enum LeaderboardPeriod { weekly, monthly, allTime }

class LeaderboardViewModel extends ChangeNotifier {
  LeaderboardPeriod _selectedPeriod = LeaderboardPeriod.weekly;
  
  LeaderboardPeriod get selectedPeriod => _selectedPeriod;

  void setPeriod(LeaderboardPeriod period) {
    _selectedPeriod = period;
    notifyListeners();
  }

  String get periodLabel {
    switch (_selectedPeriod) {
      case LeaderboardPeriod.weekly:
        return 'Weekly';
      case LeaderboardPeriod.monthly:
        return 'Monthly';
      case LeaderboardPeriod.allTime:
        return 'All Time';
    }
  }

  // Mock data for leaderboard users
  List<LeaderboardUser> get users {
    switch (_selectedPeriod) {
      case LeaderboardPeriod.weekly:
        return _weeklyUsers;
      case LeaderboardPeriod.monthly:
        return _monthlyUsers;
      case LeaderboardPeriod.allTime:
        return _allTimeUsers;
    }
  }

  // Get top 3 users for podium display
  List<LeaderboardUser> get topThree {
    final sortedUsers = List<LeaderboardUser>.from(users);
    sortedUsers.sort((a, b) => b.points.compareTo(a.points));
    return sortedUsers.take(3).toList();
  }

  // Get remaining users (4th place and below) for list display
  List<LeaderboardUser> get remainingUsers {
    final sortedUsers = List<LeaderboardUser>.from(users);
    sortedUsers.sort((a, b) => b.points.compareTo(a.points));
    return sortedUsers.skip(3).toList();
  }

  final List<LeaderboardUser> _weeklyUsers = [
    LeaderboardUser(id: '1', name: 'anonymous', points: 56, avatarUrl: ''),
    LeaderboardUser(id: '2', name: 'anonymous', points: 45, avatarUrl: ''),
    LeaderboardUser(id: '3', name: 'anonymous', points: 34, avatarUrl: ''),
    LeaderboardUser(id: '4', name: 'anonymous user 1', points: 32, avatarUrl: ''),
    LeaderboardUser(id: '5', name: 'anonymous user 2', points: 32, avatarUrl: ''),
    LeaderboardUser(id: '6', name: 'anonymous user 3', points: 32, avatarUrl: ''),
    LeaderboardUser(id: '7', name: 'anonymous user 4', points: 32, avatarUrl: ''),
  ];

  final List<LeaderboardUser> _monthlyUsers = [
    LeaderboardUser(id: '1', name: 'Sarah Chen', points: 245, avatarUrl: ''),
    LeaderboardUser(id: '2', name: 'Alex Johnson', points: 230, avatarUrl: ''),
    LeaderboardUser(id: '3', name: 'Maria Rodriguez', points: 220, avatarUrl: ''),
    LeaderboardUser(id: '4', name: 'David Kim', points: 210, avatarUrl: ''),
    LeaderboardUser(id: '5', name: 'Emma Wilson', points: 195, avatarUrl: ''),
    LeaderboardUser(id: '6', name: 'James Brown', points: 185, avatarUrl: ''),
    LeaderboardUser(id: '7', name: 'Lisa Park', points: 175, avatarUrl: ''),
  ];

  final List<LeaderboardUser> _allTimeUsers = [
    LeaderboardUser(id: '1', name: 'Dr. Michael Chen', points: 1250, avatarUrl: ''),
    LeaderboardUser(id: '2', name: 'Prof. Sarah Williams', points: 1180, avatarUrl: ''),
    LeaderboardUser(id: '3', name: 'Jennifer Martinez', points: 1120, avatarUrl: ''),
    LeaderboardUser(id: '4', name: 'Robert Johnson', points: 1050, avatarUrl: ''),
    LeaderboardUser(id: '5', name: 'Amanda Davis', points: 980, avatarUrl: ''),
    LeaderboardUser(id: '6', name: 'Kevin Zhang', points: 920, avatarUrl: ''),
    LeaderboardUser(id: '7', name: 'Emily Thompson', points: 890, avatarUrl: ''),
  ];
}