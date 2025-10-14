import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:agapai/data/services/auth_service.dart';
import 'package:agapai/data/services/profile_services.dart';
import 'package:agapai/data/services/session_history_services.dart';
import 'package:agapai/data/services/session_history_score_services.dart';
import 'package:agapai/data/services/points_services.dart';
import 'package:agapai/data/services/streak_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:agapai/domain/models/profile_model.dart';
import 'package:agapai/domain/models/points_model.dart';

class ProfileTabViewModel extends ChangeNotifier {
  final AuthService _authService;
  final ProfileService _profileService;
  final SessionHistoryService _sessionHistoryService;
  final SessionHistoryScoreService _sessionHistoryScoreService;
  final PointsService _pointsService;
  final StreakService _streakService;

  ProfileTabViewModel(this._authService)
      : _profileService = ProfileService(),
        _sessionHistoryService = SessionHistoryService(),
        _sessionHistoryScoreService = SessionHistoryScoreService(),
        _pointsService = PointsService(),
        _streakService = StreakService();

  ProfileModel? _profile;
  bool _isLoading = true;
  String? _error;

  // Statistics cache
  Map<String, dynamic>? _sessionStats;
  Map<String, dynamic>? _scoreStats;
  Map<String, dynamic>? _trendStats;
  String? _mostActiveCategory;
  int? _mostActiveCategorySessionCount;
  Map<String, dynamic>? _categoryStats;
  Map<String, dynamic>? _topSessionStats;

  // Chart data cache
  List<int>? _weeklySessions;
  List<double>? _accuracyHistory;
  List<PointsModel>? _pointHistory;

  // NEW: realtime subscription
  RealtimeChannel? _pointsChannel;

  // Streak-related fields
  StreakStatus? _streakStatus;
  Timer? _streakTimer;
  Duration _timeUntilNextStreak = Duration.zero;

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
  int get categorySessionCount => _mostActiveCategorySessionCount ?? 0;
  String get bestAccuracySubject =>
      _categoryStats?['bestAccuracySubject'] ?? 'No Subject';
  String get topPlayedSession => _topSessionStats?['sessionName'] ?? '';
  int get topSessionPlays => _topSessionStats?['playCount'] ?? 0;
  int get savedCategories => 0; // TODO: Implement when bookmarks are added
  int get accuracyTrend => _calculateAccuracyTrend();

  // Chart data getters
  List<int> get weeklySessions => _weeklySessions ?? [];
  List<double> get accuracyHistory => _accuracyHistory ?? [];
  List<PointsModel> get pointHistory => _pointHistory ?? [];

  // Streak getters
  StreakStatus? get streakStatus => _streakStatus;
  Duration get timeUntilNextStreak => _timeUntilNextStreak;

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
    // Get actual join date from auth user metadata
    final user = Supabase.instance.client.auth.currentUser;
    DateTime actualJoinDate = joinDate;
    
    if (user?.createdAt != null) {
      try {
        actualJoinDate = DateTime.parse(user!.createdAt);
      } catch (e) {
        actualJoinDate = joinDate;
      }
    }
    
    return '${months[actualJoinDate.month - 1]} ${actualJoinDate.year}';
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
        // Load streak status
        await _loadStreakStatus();
        // Start realtime after first successful load
        _subscribeToPointsChanges();
      }
    } catch (e) {
      _error = 'Failed to load profile: ${e.toString()}';
      // Error loading user profile
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load streak status and start countdown timer
  Future<void> _loadStreakStatus() async {
    try {
      _streakStatus = await _streakService.fetch();
      _startStreakTimer();
      // Loaded streak status
    } catch (e) {
      // Error loading streak status
      _streakStatus = null;
    }
  }

  /// Start countdown timer for next streak opportunity
  void _startStreakTimer() {
    _streakTimer?.cancel();
    if (_streakStatus == null) return;

    _timeUntilNextStreak = _streakStatus!.timeToReset;

    _streakTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _timeUntilNextStreak = _timeUntilNextStreak - const Duration(seconds: 1);
      if (_timeUntilNextStreak <= Duration.zero) {
        _timeUntilNextStreak = Duration.zero;
        timer.cancel();
        // Optionally refresh streak status when timer expires
        _loadStreakStatus();
      }
      notifyListeners();
    });
  }

  /// Load user statistics from session services
  Future<void> _loadStatistics() async {
    try {
      // Load statistics in parallel using new RPC-based methods
      final futures = await Future.wait([
        _sessionHistoryService.getUserSessionStats(),
        _loadAccuracyStats(),
        _loadMostActiveCategory(),
        _loadAccuracyTrend(),
        _loadCategoryStats(),
        _loadTopSessionStats(),
      ]);

      _sessionStats = futures[0];
      _scoreStats = futures[1];
      final mostActiveData = futures[2];
      _mostActiveCategory = mostActiveData['categoryName'];
      _mostActiveCategorySessionCount = mostActiveData['sessionCount'];
      _trendStats = futures[3];
      _categoryStats = futures[4];
      _topSessionStats = futures[5];

      // Loaded statistics successfully

      // Load chart data
      await _loadChartData();
    } catch (e) {
      // Error loading statistics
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
      _mostActiveCategorySessionCount = 0;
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

  /// Load accuracy statistics using new RPC method
  Future<Map<String, dynamic>> _loadAccuracyStats() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) {
        return {
          'avgAccuracy': 0.0,
          'bestAccuracyScore': 0.0,
          'avgOverallScore': 0.0,
          'bestOverallScore': 0.0,
          'totalScoreEntries': 0,
        };
      }

      // Get all scores for sessions owned by the current user
      final scoresResponse = await Supabase.instance.client
          .from('session_history_scores')
          .select(
              'overall_score, session_history!inner(session_id, sessions!inner(user_id))')
          .eq('session_history.sessions.user_id', user.id);

      if (scoresResponse.isEmpty) {
        return {
          'avgAccuracy': 0.0,
          'bestAccuracyScore': 0.0,
          'avgOverallScore': 0.0,
          'bestOverallScore': 0.0,
          'totalScoreEntries': 0,
        };
      }

      final scores = scoresResponse
          .map((r) => (r['overall_score'] as num).toDouble())
          .toList();
      final avgAccuracy = scores.reduce((a, b) => a + b) / scores.length;
      final bestAccuracyScore = scores.reduce((a, b) => a > b ? a : b);

      return {
        'avgAccuracy': avgAccuracy,
        'bestAccuracyScore': bestAccuracyScore,
        'avgOverallScore': avgAccuracy,
        'bestOverallScore': bestAccuracyScore,
        'totalScoreEntries': scores.length,
      };
    } catch (e) {
      print('Error loading accuracy stats: $e');
      return {
        'avgAccuracy': 0.0,
        'bestAccuracyScore': 0.0,
        'avgOverallScore': 0.0,
        'bestOverallScore': 0.0,
        'totalScoreEntries': 0,
      };
    }
  }

  /// Load most active category using new RPC method
  Future<Map<String, dynamic>> _loadMostActiveCategory() async {
    try {
      final mostActive = await _sessionHistoryScoreService.mostActiveCategory();
      return {
        'categoryName':
            mostActive?['category_name'] as String? ?? 'No Category',
        'sessionCount': mostActive?['session_count'] as int? ?? 0,
      };
    } catch (e) {
      print('Error loading most active category: $e');
      return {
        'categoryName': 'No Category',
        'sessionCount': 0,
      };
    }
  }

  /// Load accuracy trend using new RPC method
  Future<Map<String, dynamic>> _loadAccuracyTrend() async {
    try {
      final trendRows =
          await _sessionHistoryScoreService.accuracyTrend(lastN: 20);
      final scores =
          trendRows.map((r) => (r['overall_score'] as num).toDouble()).toList();

      if (scores.length < 2) {
        return {
          'recentAvgAccuracy': 0.0,
          'historicalAvgAccuracy': 0.0,
          'trendPercentage': 0,
          'hasEnoughData': false,
        };
      }

      // Split into recent (last 5) and historical (rest)
      final recentScores = scores.take(5).toList();
      final historicalScores = scores.skip(5).toList();

      final recentAvg =
          recentScores.reduce((a, b) => a + b) / recentScores.length;
      final historicalAvg =
          historicalScores.reduce((a, b) => a + b) / historicalScores.length;

      final trendPercentage = historicalAvg > 0
          ? ((recentAvg - historicalAvg) / historicalAvg * 100).round()
          : 0;

      return {
        'recentAvgAccuracy': recentAvg,
        'historicalAvgAccuracy': historicalAvg,
        'trendPercentage': trendPercentage,
        'hasEnoughData': scores.length >= 10,
      };
    } catch (e) {
      print('Error loading accuracy trend: $e');
      return {
        'recentAvgAccuracy': 0.0,
        'historicalAvgAccuracy': 0.0,
        'trendPercentage': 0,
        'hasEnoughData': false,
      };
    }
  }

  /// Load category statistics
  Future<Map<String, dynamic>> _loadCategoryStats() async {
    try {
      // Get the subject with best accuracy
      final bestSubject =
          await _sessionHistoryScoreService.bestAccuracySubject();

      return {
        'bestAccuracySubject': bestSubject,
      };
    } catch (e) {
      print('Error loading category stats: $e');
      return {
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
        final updatedProfile =
            await _profileService.updateProfile(avatarUrl: null);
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

  void _subscribeToPointsChanges() {
    _pointsChannel?.unsubscribe();
    final uid = Supabase.instance.client.auth.currentUser?.id;
    if (uid == null) return;

    _pointsChannel = Supabase.instance.client
        .channel('points-changes-$uid')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'points',
          filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq, column: 'user_id', value: uid),
          callback: (payload) async {
            // On any new points row, refresh balance & latest history
            try {
              final currentPoints = await _pointsService.getCurrentPoints();
              final latest = await _pointsService.getPointHistory(limit: 100);
              _profile = _profile?.copyWith(totalPoints: currentPoints);
              _pointHistory = latest;
              notifyListeners();
            } catch (_) {}
          },
        )
        .subscribe();
  }

  @override
  void dispose() {
    _pointsChannel?.unsubscribe();
    _streakTimer?.cancel();
    super.dispose();
  }

  // UI actions
  Future<void> dailyCheckin() async {
    try {
      _isLoading = true;
      notifyListeners();

      await _streakService.dailyCheckin();
      // Refresh streak status after check-in
      await _loadStreakStatus();
      // Realtime will update points, but refresh quickly for snappy UX
      final currentPoints = await _pointsService.getCurrentPoints();
      _profile = _profile?.copyWith(totalPoints: currentPoints);
      _error = null; // Clear any previous errors

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Check-in failed: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Recalculate streak for the current user
  Future<void> recalculateStreak() async {
    try {
      await _streakService.recalcForMe();
      // Refresh streak status after recalculation
      await _loadStreakStatus();
    } catch (e) {
      _error = 'Failed to recalculate streak: $e';
      notifyListeners();
    }
  }

  Future<void> recordListen(int sessionId) async {
    try {
      await _pointsService.recordListen(sessionId);
      // optional: optimistic update not required; realtime will handle
    } catch (e) {
      _error = 'Listen failed: $e';
      notifyListeners();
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

  /// Load chart data from services
  Future<void> _loadChartData() async {
    try {
      // Load chart data in parallel
      final futures = await Future.wait([
        _pointsService.weeklySessions(),
        _pointsService.accuracyTrend(lastN: 10),
        _loadPointHistory(),
      ]);

      _weeklySessions = futures[0] as List<int>;
      _accuracyHistory = futures[1] as List<double>;
      _pointHistory = futures[2] as List<PointsModel>;

      // Loaded chart data successfully
    } catch (e) {
      // Error loading chart data
      // Initialize with empty data if loading fails
      _weeklySessions = [];
      _accuracyHistory = [];
      _pointHistory = [];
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

  /// Get appropriate icon for activity type
  static IconData getActivityIcon(String activityName) {
    final name = activityName.toLowerCase();

    // Session and practice related activities
    if (name.contains('session') ||
        name.contains('practice') ||
        name.contains('attempt')) {
      return Icons.play_circle_outline;
    }

    // Check-in and daily activities
    if (name.contains('check') ||
        name.contains('daily') ||
        name.contains('streak')) {
      return Icons.calendar_today;
    }

    // Achievement and milestone activities
    if (name.contains('achievement') ||
        name.contains('milestone') ||
        name.contains('goal')) {
      return Icons.emoji_events;
    }

    // Accuracy and performance related
    if (name.contains('accuracy') ||
        name.contains('score') ||
        name.contains('performance')) {
      return Icons.trending_up;
    }

    // Listening and audio related
    if (name.contains('listen') ||
        name.contains('audio') ||
        name.contains('record')) {
      return Icons.headphones;
    }

    // Bonus and reward activities
    if (name.contains('bonus') ||
        name.contains('reward') ||
        name.contains('gift')) {
      return Icons.card_giftcard;
    }

    // Default fallback
    return Icons.star;
  }

  /// Format date for display
  static String formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.month}/${date.day}/${date.year}';
    }
  }
}
