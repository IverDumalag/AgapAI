import 'package:flutter/material.dart';
import '../../../data/services/points_services.dart';
import '../../../data/services/auth_service.dart';
import '../../../domain/models/leaderboard_models.dart';

class LeaderboardViewModel extends ChangeNotifier {
  final PointsService _pointsService;
  final AuthService _authService = AuthService();

  // State variables
  bool _isLoading = false;
  LeaderboardPeriod _selectedPeriod = LeaderboardPeriod.allTime;
  List<LeaderboardUser> _leaderboardData = [];
  String? _errorMessage;
  int _userRank = -1;
  String? _currentUserId;

  // Getters
  bool get isLoading => _isLoading;
  LeaderboardPeriod get selectedPeriod => _selectedPeriod;
  List<LeaderboardUser> get leaderboardData => _leaderboardData;
  String? get errorMessage => _errorMessage;
  int get userRank => _userRank;
  String? get currentUserId => _currentUserId;

  // Available periods
  final List<LeaderboardPeriod> availablePeriods = [
    LeaderboardPeriod.allTime,
    LeaderboardPeriod.monthly,
    LeaderboardPeriod.weekly
  ];

  LeaderboardViewModel([PointsService? pointsService])
      : _pointsService = pointsService ?? PointsService() {
    _initializeUser();
  }

  void _initializeUser() async {
    final user = _authService.getCurrentUser();
    _currentUserId = user?.id;
    await loadLeaderboard();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  // Change selected period and reload data
  Future<void> changePeriod(LeaderboardPeriod period) async {
    if (_selectedPeriod != period) {
      _selectedPeriod = period;
      notifyListeners();
      await loadLeaderboard();
    }
  }

  // Set period (for compatibility with UI)
  Future<void> setPeriod(LeaderboardPeriod period) async {
    await changePeriod(period);
  }

  // Load leaderboard data based on selected period
  Future<void> loadLeaderboard() async {
    _setLoading(true);
    _setError(null);

    try {
      List<Map<String, dynamic>> data;
      String rankPeriod;

      switch (_selectedPeriod) {
        case LeaderboardPeriod.weekly:
          rankPeriod = 'weekly';
          break;
        case LeaderboardPeriod.monthly:
          rankPeriod = 'monthly';
          break;
        case LeaderboardPeriod.allTime:
          rankPeriod = 'all-time';
          break;
      }

      // OPTIMIZATION: Load leaderboard data and user rank in parallel
      final results = await Future.wait([
        _selectedPeriod == LeaderboardPeriod.weekly
            ? _pointsService.getWeeklyLeaderboard()
            : _selectedPeriod == LeaderboardPeriod.monthly
                ? _pointsService.getMonthlyLeaderboard()
                : _pointsService.getAllTimeLeaderboard(),
        if (_currentUserId != null)
          _pointsService.getUserRank(_currentUserId!, rankPeriod),
      ]);

      data = results[0] as List<Map<String, dynamic>>;
      if (_currentUserId != null && results.length > 1) {
        _userRank = results[1] as int;
      }

      // Add ranks to the data before converting
      for (int i = 0; i < data.length; i++) {
        data[i]['rank'] = i + 1;
      }

      // Convert to LeaderboardUser objects
      _leaderboardData =
          data.map((item) => LeaderboardUser.fromMap(item)).toList();
    } catch (e) {
      // Reset data on error but keep the period selection
      _leaderboardData = [];
      _userRank = -1;

      // Provide more helpful error messages
      String errorMessage = 'Failed to load leaderboard';
      if (e.toString().contains('Could not find a relationship')) {
        errorMessage = 'Database setup required. Please contact support.';
      } else if (e.toString().contains('points')) {
        errorMessage = 'Leaderboard data is being set up. Try again later.';
      }

      _setError(errorMessage);
      print('Error loading leaderboard: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Refresh leaderboard data
  Future<void> refreshLeaderboard() async {
    await loadLeaderboard();
  }

  // Get user's position in current leaderboard
  int getUserPositionInCurrentLeaderboard() {
    if (_currentUserId == null) return -1;

    for (int i = 0; i < _leaderboardData.length; i++) {
      if (_leaderboardData[i].userId == _currentUserId) {
        return i + 1;
      }
    }
    return -1;
  }

  // Check if current user is in top 3
  bool isUserInTopThree() {
    final position = getUserPositionInCurrentLeaderboard();
    return position > 0 && position <= 3;
  }

  // Get top 3 users
  List<LeaderboardUser> get topThree {
    return _leaderboardData.take(3).toList();
  }

  // Get remaining users (4th place and below)
  List<LeaderboardUser> get remainingUsers {
    return _leaderboardData.skip(3).toList();
  }

  // Get user's current points for selected period
  Future<int> getCurrentUserPoints() async {
    if (_currentUserId == null) return 0;

    try {
      switch (_selectedPeriod) {
        case LeaderboardPeriod.allTime:
          return await _pointsService.getUserTotalPoints(_currentUserId!);
        case LeaderboardPeriod.monthly:
          final monthlyData = await _pointsService.getMonthlyLeaderboard();
          final userEntry = monthlyData.firstWhere(
            (entry) => entry['user_id'] == _currentUserId,
            orElse: () => {'points': 0},
          );
          return userEntry['points'] as int;
        case LeaderboardPeriod.weekly:
          final weeklyData = await _pointsService.getWeeklyLeaderboard();
          final userEntry = weeklyData.firstWhere(
            (entry) => entry['user_id'] == _currentUserId,
            orElse: () => {'points': 0},
          );
          return userEntry['points'] as int;
      }
    } catch (e) {
      print('Error getting current user points: $e');
      return 0;
    }
  }

  // Get period display text
  String getPeriodDisplayText() {
    switch (_selectedPeriod) {
      case LeaderboardPeriod.weekly:
        return 'This Week';
      case LeaderboardPeriod.monthly:
        return 'This Month';
      case LeaderboardPeriod.allTime:
        return 'All Time';
    }
  }

  // Format points for display
  String formatPoints(int points) {
    if (points >= 1000000) {
      return '${(points / 1000000).toStringAsFixed(1)}M';
    } else if (points >= 1000) {
      return '${(points / 1000).toStringAsFixed(1)}K';
    } else {
      return points.toString();
    }
  }

  // Get rank suffix (1st, 2nd, 3rd, 4th, etc.)
  String getRankSuffix(int rank) {
    if (rank == 1) return '1st';
    if (rank == 2) return '2nd';
    if (rank == 3) return '3rd';
    return '${rank}th';
  }

  // Get medal emoji for top 3
  String getMedalEmoji(int rank) {
    switch (rank) {
      case 1:
        return '🥇';
      case 2:
        return '🥈';
      case 3:
        return '🥉';
      default:
        return '';
    }
  }

  // Clear error message
  void clearError() {
    _setError(null);
  }
}
