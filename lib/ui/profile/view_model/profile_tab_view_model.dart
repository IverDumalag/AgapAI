import 'package:flutter/foundation.dart';
import 'package:agapai/data/services/auth_service.dart';
import 'package:agapai/data/services/profile_services.dart';
import 'package:agapai/data/services/session_history_services.dart';
import 'package:agapai/data/services/session_history_score_services.dart';
import 'package:agapai/data/services/points_services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:agapai/domain/models/profile_model.dart';
import 'package:agapai/domain/models/points_model.dart';

class ProfileTabViewModel extends ChangeNotifier {
  final AuthService _authService;
  final ProfileService _profileService;
  final SessionHistoryService _sessionHistoryService;
  final SessionHistoryScoreService _sessionHistoryScoreService;
  final PointsService _pointsService;

  ProfileTabViewModel(this._authService)
      : _profileService = ProfileService(),
        _sessionHistoryService = SessionHistoryService(),
        _sessionHistoryScoreService = SessionHistoryScoreService(),
        _pointsService = PointsService();

  ProfileModel? _profile;
  bool _isLoading = true;
  String? _error;

  // Statistics cache
  Map<String, dynamic>? _sessionStats;
  Map<String, dynamic>? _scoreStats;
  Map<String, dynamic>? _trendStats;
  String? _mostActiveCategory;
  Map<String, dynamic>? _categoryStats;
  Map<String, dynamic>? _topSessionStats;

  // Chart data cache
  List<int>? _weeklySessions;
  List<double>? _accuracyHistory;
  List<PointsModel>? _pointHistory;

  // Profile getters
  ProfileModel? get profile => _profile;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // User info getters with fallbacks
  String get username => _profile?.username ?? '';
  String get firstName => _profile?.firstName ?? '';
  String get lastName => _profile?.lastName ?? '';
  String get fullName => _profile?.fullName ?? '';
  String? get avatarUrl => _profile?.avatarUrl;
  int get totalPoints => _profile?.totalPoints ?? 0;
  int get currentStreak => _profile?.currentStreak ?? 0;
  int get highestStreak => _profile?.highestStreak ?? 0;
  DateTime? get lastActivityDate => _profile?.lastActivityDate;

  // Statistics data - calculated from session/play data
  int get totalSessions => _sessionStats?['totalSessions'] ?? 0;
  int get totalPlays => _sessionStats?['totalPlays'] ?? 0;
  int get avgAccuracy => (_scoreStats?['avgAccuracy'] ?? 0.0).round();
  DateTime get joinDate =>
      DateTime(2023, 9, 15); // TODO: Get from auth.users created_at
  int get recentSessions => _sessionStats?['recentSessions'] ?? 0;
  String get mostActiveCategory => _mostActiveCategory ?? 'No Category';
  int get categorySessionCount => _categoryStats?['sessionCount'] ?? 0;
  String get bestAccuracySubject => _categoryStats?['bestAccuracySubject'] ?? 'No Subject';
  String get topPlayedSession => _topSessionStats?['sessionName'] ?? '';
  int get topSessionPlays => _topSessionStats?['playCount'] ?? 0;
  int get savedCategories => 0; // TODO: Implement when bookmarks are added
  int get accuracyTrend => _calculateAccuracyTrend();

  // Chart data getters
  List<int> get weeklySessions => _weeklySessions ?? [];
  List<double> get accuracyHistory => _accuracyHistory ?? [];
  List<PointsModel> get pointHistory => _pointHistory ?? [];

  String get joinDateFormatted {
    final months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    return 'Joined ${months[joinDate.month - 1]} ${joinDate.year}';
  }

  /// Load user profile from Supabase
  Future<void> loadUserProfile() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Load profile data
      _profile = await _profileService.getUserProfile();
      if (_profile == null) {
        _error = 'Profile not found';
      } else {
        // Load statistics data in parallel
        await _loadStatistics();
      }
    } catch (e) {
      _error = 'Failed to load profile: ${e.toString()}';
      print('Error loading user profile: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load user statistics from session services
  Future<void> _loadStatistics() async {
    try {
      // Load statistics in parallel
      final futures = await Future.wait([
        _sessionHistoryService.getUserSessionStats(),
        _sessionHistoryScoreService.getUserScoreStats(),
        _sessionHistoryScoreService.getMostActiveCategory(),
        _sessionHistoryScoreService.getAccuracyTrend(),
        _loadCategoryStats(),
        _loadTopSessionStats(),
      ]);

      _sessionStats = futures[0] as Map<String, dynamic>;
      _scoreStats = futures[1] as Map<String, dynamic>;
      _mostActiveCategory = futures[2] as String;
      _trendStats = futures[3] as Map<String, dynamic>;
      _categoryStats = futures[4] as Map<String, dynamic>;
      _topSessionStats = futures[5] as Map<String, dynamic>;

      print(
          'ProfileTabViewModel: Loaded statistics - Sessions: $_sessionStats, Scores: $_scoreStats, Category: $_mostActiveCategory, Trend: $_trendStats, CategoryStats: $_categoryStats, TopSession: $_topSessionStats');

      // Load chart data
      await _loadChartData();
    } catch (e) {
      print('Error loading statistics: $e');
      // Initialize with empty stats if loading fails
      _sessionStats = {
        'totalSessions': 0,
        'totalPlays': 0,
        'recentSessions': 0,
      };
      _scoreStats = {
        'avgAccuracy': 0.0,
        'bestAccuracyScore': 0.0,
        'avgOverallScore': 0.0,
        'bestOverallScore': 0.0,
        'totalScoreEntries': 0,
      };
      _mostActiveCategory = 'No Category';
      _trendStats = {
        'recentAvgAccuracy': 0.0,
        'historicalAvgAccuracy': 0.0,
        'trendPercentage': 0,
        'hasEnoughData': false,
      };
      _categoryStats = {
        'sessionCount': 0,
        'bestAccuracySubject': 'No Subject',
      };
      _topSessionStats = {
        'sessionName': '',
        'playCount': 0,
      };
    }
  }

  /// Load category statistics
  Future<Map<String, dynamic>> _loadCategoryStats() async {
    try {
      // Get the count of sessions per category
      final categoryCount = await _sessionHistoryService.getCategorySessionCount();
      // Get the subject with best accuracy
      final bestSubject = await _sessionHistoryScoreService.getBestAccuracySubject();

      return {
        'sessionCount': categoryCount,
        'bestAccuracySubject': bestSubject,
      };
    } catch (e) {
      print('Error loading category stats: $e');
      return {
        'sessionCount': 0,
        'bestAccuracySubject': 'No Subject',
      };
    }
  }

  /// Load top session statistics
  Future<Map<String, dynamic>> _loadTopSessionStats() async {
    try {
      // Get the most played session
      final topSession = await _sessionHistoryService.getTopPlayedSession();

      return {
        'sessionName': topSession['sessionName'] ?? '',
        'playCount': topSession['playCount'] ?? 0,
      };
    } catch (e) {
      print('Error loading top session stats: $e');
      return {
        'sessionName': '',
        'playCount': 0,
      };
    }
  }

  /// Calculate accuracy trend based on recent vs historical performance
  /// Returns percentage change: positive = improving, negative = declining
  int _calculateAccuracyTrend() {
    try {
      // Use the trend data from the service
      final trendData = _trendStats;
      if (trendData == null) {
        return 0; // No data available
      }

      final hasEnoughData = trendData['hasEnoughData'] as bool? ?? false;
      if (!hasEnoughData) {
        return 0; // Not enough data for reliable trend
      }

      // Return the calculated trend percentage from the service
      return (trendData['trendPercentage'] as num?)?.toInt() ?? 0;
    } catch (e) {
      print('Error calculating accuracy trend: $e');
      return 0;
    }
  }

  /// Update profile information
  Future<bool> updateProfile({
    String? firstName,
    String? lastName,
    String? username,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      // Check username availability if username is being changed
      if (username != null && username != _profile?.username) {
        final isAvailable = await _profileService.isUsernameAvailable(username);
        if (!isAvailable) {
          _error = 'Username is already taken';
          _isLoading = false;
          notifyListeners();
          return false;
        }
      }

      final updatedProfile = await _profileService.updateProfile(
        firstName: firstName,
        lastName: lastName,
        username: username,
      );

      if (updatedProfile != null) {
        _profile = updatedProfile;
        _error = null;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = 'Failed to update profile';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Error updating profile: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Update avatar
  Future<bool> updateAvatar() async {
    try {
      _isLoading = true;
      notifyListeners();

      // Pick image from gallery
      final imageFile = await _profileService.pickImageFromGallery();
      if (imageFile == null) {
        _isLoading = false;
        notifyListeners();
        return false; // User cancelled
      }

      // Upload and update profile
      final avatarUrl = await _profileService.uploadAvatar(imageFile);
      if (avatarUrl != null) {
        // Reload profile to get updated data
        await loadUserProfile();
        return true;
      } else {
        _error = 'Failed to upload avatar';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Error updating avatar: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Add points to user profile
  Future<void> addPoints(int points) async {
    try {
      final updatedProfile = await _profileService.addPoints(points);
      if (updatedProfile != null) {
        _profile = updatedProfile;
        notifyListeners();
      }
    } catch (e) {
      print('Error adding points: $e');
    }
  }

  /// Update streak
  Future<void> updateStreak(int streak) async {
    try {
      final updatedProfile = await _profileService.updateStreak(streak);
      if (updatedProfile != null) {
        _profile = updatedProfile;
        notifyListeners();
      }
    } catch (e) {
      print('Error updating streak: $e');
    }
  }

  /// Remove avatar
  Future<bool> removeAvatar() async {
    try {
      _isLoading = true;
      notifyListeners();

      if (_profile?.avatarUrl != null) {
        // Delete avatar from storage
        await _profileService.deleteAvatar(_profile!.avatarUrl!);

        // Update profile to remove avatar URL
        final updatedProfile = await _profileService.updateProfile(avatarUrl: null);
        if (updatedProfile != null) {
          _profile = updatedProfile;
          _error = null;
          _isLoading = false;
          notifyListeners();
          return true;
        } else {
          _error = 'Failed to remove avatar';
          _isLoading = false;
          notifyListeners();
          return false;
        }
      } else {
        _error = 'No avatar to remove';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Error removing avatar: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Logout user
  Future<bool> logout() async {
    try {
      final success = await _authService.logOut();
      if (success) {
        _profile = null;
        _isLoading = true;
        _error = null;
        notifyListeners();
      }
      return success;
    } catch (e) {
      _error = 'Logout failed: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Refresh user statistics only
  Future<void> refreshStatistics() async {
    try {
      await _loadStatistics();
      notifyListeners();
    } catch (e) {
      print('Error refreshing statistics: $e');
    }
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Get the best accuracy score as a formatted percentage
  String get bestAccuracyScore {
    try {
      final score = _scoreStats?['bestAccuracyScore'] as double? ?? 0.0;
      return score.toStringAsFixed(1);
    } catch (e) {
      return '0.0';
    }
  }

  /// Load chart data from services
  Future<void> _loadChartData() async {
    try {
      // Load chart data in parallel
      final futures = await Future.wait([
        _loadWeeklySessions(),
        _loadAccuracyHistory(),
        _loadPointHistory(),
      ]);

      _weeklySessions = futures[0] as List<int>;
      _accuracyHistory = futures[1] as List<double>;
      _pointHistory = futures[2] as List<PointsModel>;

      print('ProfileTabViewModel: Loaded chart data - Weekly Sessions: ${_weeklySessions?.length}, Accuracy History: ${_accuracyHistory?.length}, Point History: ${_pointHistory?.length}');
    } catch (e) {
      print('Error loading chart data: $e');
      // Initialize with empty data if loading fails
      _weeklySessions = [];
      _accuracyHistory = [];
      _pointHistory = [];
    }
  }

  /// Load weekly sessions data for the last 12 weeks
  Future<List<int>> _loadWeeklySessions() async {
    try {
      final sessionHistory = await _sessionHistoryService.getUserSessionHistory();

      // Group sessions by week (last 12 weeks)
      final now = DateTime.now();
      final weeks = <DateTime, int>{};

      // Initialize last 12 weeks with 0
      for (int i = 11; i >= 0; i--) {
        final weekStart = now.subtract(Duration(days: i * 7));
        final weekKey = DateTime(weekStart.year, weekStart.month, weekStart.day - weekStart.weekday + 1);
        weeks[weekKey] = 0;
      }

      // Count sessions per week
      for (final history in sessionHistory) {
        final createdAt = history.createdAt;
        final weekKey = DateTime(createdAt.year, createdAt.month, createdAt.day - createdAt.weekday + 1);

        if (weeks.containsKey(weekKey)) {
          weeks[weekKey] = (weeks[weekKey] ?? 0) + 1;
        }
      }

      // Return sessions count in chronological order
      return weeks.values.toList();
    } catch (e) {
      print('Error loading weekly sessions: $e');
      return List.filled(12, 0);
    }
  }

  /// Load accuracy history data for the last 12 weeks
  Future<List<double>> _loadAccuracyHistory() async {
    try {
      final scores = await _sessionHistoryScoreService.getUserScores();

      // Group accuracy by week (last 12 weeks)
      final now = DateTime.now();
      final weeks = <DateTime, List<double>>{};

      // Initialize last 12 weeks
      for (int i = 11; i >= 0; i--) {
        final weekStart = now.subtract(Duration(days: i * 7));
        final weekKey = DateTime(weekStart.year, weekStart.month, weekStart.day - weekStart.weekday + 1);
        weeks[weekKey] = [];
      }

      // Collect accuracy scores per week
      for (final score in scores) {
        final evaluatedAt = score.evaluatedAt;
        final weekKey = DateTime(evaluatedAt.year, evaluatedAt.month, evaluatedAt.day - evaluatedAt.weekday + 1);

        if (weeks.containsKey(weekKey)) {
          // Calculate combined accuracy (accuracy + grammar + vocab) / 3
          final accuracy = (score.accuracy + score.grammar + score.vocab) / 3;
          weeks[weekKey]!.add(accuracy);
        }
      }

      // Calculate average accuracy per week
      final accuracyHistory = <double>[];
      for (final weekKey in weeks.keys.toList()..sort()) {
        final accuracies = weeks[weekKey]!;
        final avgAccuracy = accuracies.isNotEmpty
            ? accuracies.reduce((a, b) => a + b) / accuracies.length
            : 0.0;
        accuracyHistory.add(avgAccuracy);
      }

      return accuracyHistory;
    } catch (e) {
      print('Error loading accuracy history: $e');
      return List.filled(12, 0.0);
    }
  }

  /// Load point history data
  Future<List<PointsModel>> _loadPointHistory() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return [];

      final pointsHistory = await _pointsService.getUserPointsHistory(user.id);
      // Return last 20 points transactions for display
      return pointsHistory.take(20).toList();
    } catch (e) {
      print('Error loading point history: $e');
      return [];
    }
  }
}
