import 'package:flutter/foundation.dart';
import 'package:agapai/data/services/profile_services.dart';
import 'package:agapai/data/services/session_history_services.dart';
import 'package:agapai/data/services/session_history_score_services.dart';

class PublicProfileViewModel extends ChangeNotifier {
  final ProfileService _profileService;
  final SessionHistoryService _sessionHistoryService;
  final SessionHistoryScoreService _sessionHistoryScoreService;

  PublicProfileViewModel(String userId)
      : _profileService = ProfileService(),
        _sessionHistoryService = SessionHistoryService(),
        _sessionHistoryScoreService = SessionHistoryScoreService() {
    loadPublicProfile(userId);
  }

  Map<String, dynamic>? _profile;
  bool _isLoading = true;
  String? _error;

  // Statistics cache
  Map<String, dynamic>? _sessionStats;
  Map<String, dynamic>? _scoreStats;
  String? _mostActiveCategory;
  Map<String, dynamic>? _categoryStats;
  Map<String, dynamic>? _topSessionStats;

  // Getters
  Map<String, dynamic>? get profile => _profile;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Profile info getters with fallbacks
  String get username => _profile?['username'] ?? '';
  String get firstName => _profile?['first_name'] ?? '';
  String get lastName => _profile?['last_name'] ?? '';
  String get fullName => '${firstName} ${lastName}'.trim();
  String? get avatarUrl => _profile?['avatar_url'];
  int get totalPoints => _profile?['total_points'] ?? 0;
  int get currentStreak => _profile?['current_streak'] ?? 0;
  int get highestStreak => _profile?['highest_streak'] ?? 0;
  DateTime? get lastActivityDate => _profile?['last_activity_date'] != null
      ? DateTime.parse(_profile!['last_activity_date'])
      : null;

  // Statistics data
  int get totalSessions => _sessionStats?['totalSessions'] ?? 0;
  int get totalPlays => _sessionStats?['totalPlays'] ?? 0;
  int get avgAccuracy => (_scoreStats?['avgAccuracy'] ?? 0.0).round();
  int get recentSessions => _sessionStats?['recentSessions'] ?? 0;
  String get mostActiveCategory => _mostActiveCategory ?? 'No Category';
  int get categorySessionCount => _categoryStats?['sessionCount'] ?? 0;
  String get bestAccuracySubject => _categoryStats?['bestAccuracySubject'] ?? 'No Subject';
  String get topPlayedSession => _topSessionStats?['sessionName'] ?? '';
  int get topSessionPlays => _topSessionStats?['playCount'] ?? 0;

  String get joinDateFormatted {
    // For public profiles, we'll show a generic join date since we don't have access to user creation date
    return 'Member';
  }

  /// Load public profile and statistics for a user
  Future<void> loadPublicProfile(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Load profile data
      _profile = await _profileService.getPublicProfile(userId);
      if (_profile == null) {
        _error = 'Profile not found';
      } else {
        // Load statistics data in parallel
        await _loadStatistics(userId);
      }
    } catch (e) {
      _error = 'Failed to load profile: ${e.toString()}';
      print('Error loading public profile: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load user statistics from session services
  Future<void> _loadStatistics(String userId) async {
    try {
      // Load statistics in parallel
      final futures = await Future.wait([
        _sessionHistoryService.getUserSessionStats(userId: userId),
        _sessionHistoryScoreService.getUserScoreStats(userId: userId),
        _sessionHistoryScoreService.getMostActiveCategory(userId: userId),
        _loadCategoryStats(userId),
        _loadTopSessionStats(userId),
      ]);

      _sessionStats = futures[0] as Map<String, dynamic>;
      _scoreStats = futures[1] as Map<String, dynamic>;
      _mostActiveCategory = futures[2] as String;
      _categoryStats = futures[3] as Map<String, dynamic>;
      _topSessionStats = futures[4] as Map<String, dynamic>;

      print(
          'PublicProfileViewModel: Loaded statistics for user $userId - Sessions: $_sessionStats, Scores: $_scoreStats');
    } catch (e) {
      print('Error loading public profile statistics: $e');
      // Initialize with empty stats if loading fails
      _sessionStats = {
        'totalSessions': 0,
        'totalPlays': 0,
        'recentSessions': 0,
      };
      _scoreStats = {
        'avgAccuracy': 0.0,
        'bestAccuracyScore': 0.0,
      };
      _mostActiveCategory = 'No Category';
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

  /// Load category statistics for a user
  Future<Map<String, dynamic>> _loadCategoryStats(String userId) async {
    try {
      // Get the count of sessions per category
      final categoryCount = await _sessionHistoryService.getCategorySessionCount(userId: userId);
      // Get the subject with best accuracy
      final bestSubject = await _sessionHistoryScoreService.getBestAccuracySubject(userId: userId);

      return {
        'sessionCount': categoryCount,
        'bestAccuracySubject': bestSubject,
      };
    } catch (e) {
      print('Error loading category stats for user $userId: $e');
      return {
        'sessionCount': 0,
        'bestAccuracySubject': 'No Subject',
      };
    }
  }

  /// Load top session statistics for a user
  Future<Map<String, dynamic>> _loadTopSessionStats(String userId) async {
    try {
      // Get the most played session
      final topSession = await _sessionHistoryService.getTopPlayedSession(userId: userId);

      return {
        'sessionName': topSession['sessionName'] ?? '',
        'playCount': topSession['playCount'] ?? 0,
      };
    } catch (e) {
      print('Error loading top session stats for user $userId: $e');
      return {
        'sessionName': '',
        'playCount': 0,
      };
    }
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

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}