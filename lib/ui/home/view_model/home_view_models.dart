import 'package:agapai/data/services/auth_service.dart';
import 'package:agapai/data/services/categories_services.dart';
import 'package:agapai/data/services/sessions_services.dart';
import 'package:agapai/data/services/session_history_services.dart';
import 'package:agapai/data/services/session_history_score_services.dart';
import 'package:agapai/data/services/recommendation_service.dart';
import 'package:agapai/domain/models/category_model.dart';
import 'package:agapai/domain/models/sessions_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class CategoryItem {
  final String id;
  final String subject;
  final int sessionCount;
  final Color cardColor;
  final Color darkerColor;

  CategoryItem({
    required this.id,
    required this.subject,
    required this.sessionCount,
    required this.cardColor,
    required this.darkerColor,
  });
}

class RecentSessionItem {
  final String id;
  final String subject;
  final String title;
  final DateTime dateCreated;
  final int sessionLength;
  final double sessionRating;
  final String? description;
  final String uploader;
  final int listens;
  final bool isPublic;

  RecentSessionItem({
    required this.id,
    required this.subject,
    required this.title,
    required this.dateCreated,
    required this.sessionLength,
    required this.sessionRating,
    this.description,
    required this.uploader,
    required this.listens,
    this.isPublic = false,
  });
}

class NotificationItem {
  final String id;
  final String title;
  final String message;
  final DateTime timestamp;
  final bool isRead;
  final NotificationType type;
  final String? actionUrl;

  NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    required this.isRead,
    required this.type,
    this.actionUrl,
  });
}

enum NotificationType {
  achievement,
  sessionComplete,
  reminder,
  update,
  social,
}

class HomeTabViewModel extends ChangeNotifier {
  final AuthService _authService;
  final CategoriesService _categoriesService;
  final SessionsService _sessionsService;

  HomeTabViewModel(this._authService)
      : _categoriesService = CategoriesService(),
        _sessionsService = SessionsService();

  // User profile data
  String _username = '';
  String _firstName = '';
  String _lastName = '';
  String? _avatarUrl;
  int _streakDays = 0;
  int _points = 0;
  bool _isLoading = true;

  // Categories data
  List<CategoryData> _categories = [];
  bool _categoriesLoading = false;

  // Notification data
  late final List<NotificationItem> _notifications = [
    // New notifications (recent)
    NotificationItem(
      id: '1',
      title: 'Congratulations!',
      message:
          'You completed the Physics session "Newton\'s Laws" with 95% accuracy!',
      timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
      isRead: false,
      type: NotificationType.achievement,
    ),
    NotificationItem(
      id: '2',
      title: 'New Session Available',
      message:
          'A new Chemistry session "Chemical Bonds" has been added to your favorites.',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      isRead: false,
      type: NotificationType.update,
    ),
    // Earlier notifications
    NotificationItem(
      id: '3',
      title: 'Weekly Goal Achieved',
      message: 'Great job! You\'ve completed 5 sessions this week.',
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
      isRead: true,
      type: NotificationType.achievement,
    ),
    NotificationItem(
      id: '4',
      title: 'Session Completed',
      message: 'You finished "Organic Chemistry Basics" with 88% accuracy.',
      timestamp: DateTime.now().subtract(const Duration(days: 3)),
      isRead: true,
      type: NotificationType.sessionComplete,
    ),
    NotificationItem(
      id: '5',
      title: 'Reminder',
      message: 'Don\'t forget to complete your daily learning session!',
      timestamp: DateTime.now().subtract(const Duration(days: 4)),
      isRead: true,
      type: NotificationType.reminder,
    ),
  ];

  // Getters
  String get username => _username;
  String get firstName => _firstName;
  String get lastName => _lastName;
  String? get avatarUrl => _avatarUrl;
  int get streakDays => _streakDays;
  int get points => _points;
  bool get isLoading => _isLoading;

  List<NotificationItem> get notifications => _notifications;
  List<NotificationItem> get newNotifications =>
      _notifications.where((n) => !n.isRead).toList();
  List<NotificationItem> get earlierNotifications =>
      _notifications.where((n) => n.isRead).toList();
  int get unreadNotificationCount =>
      _notifications.where((n) => !n.isRead).length;

  Future<void> loadUserProfile() async {
    _isLoading = true;
    notifyListeners();

    try {
      final profileData = await _authService.getUserProfile();
      if (profileData != null) {
        _username = profileData['username'] ?? '';
        _firstName = profileData['first_name'] ?? '';
        _lastName = profileData['last_name'] ?? '';
        _avatarUrl = profileData['avatar_url'];
        _points = profileData['total_points'] ?? 0;
        _streakDays = profileData['current_streak'] ?? 0;
      }

      // Load categories and recent sessions
      await Future.wait([
        loadCategories(),
        loadRecentSessions(),
      ]);
    } catch (e) {
      print('Error loading user profile: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get icon for category based on name
  IconData _getIconForCategory(String categoryName) {
    final key = categoryName.toLowerCase().replaceAll(' ', '');
    return SessionUtils.categoryIcons[key] ?? Icons.category;
  }

  // Get color for category based on index
  Color _getColorForCategory(int index) {
    return SessionUtils
        .categoryColors[index % SessionUtils.categoryColors.length];
  }

  List<CategoryData> get categories => _categories;
  bool get categoriesLoading => _categoriesLoading;

  // Load categories from database
  Future<void> loadCategories() async {
    _categoriesLoading = true;
    notifyListeners();

    try {
      final categoriesWithCount =
          await _categoriesService.getCategoriesWithSessionCount();
      _categories = categoriesWithCount.map((data) {
        final category = data['category'] as CategoryModel;
        final sessionCount = data['sessionCount'] as int;
        final colorIndex = categoriesWithCount.indexOf(data);

        return CategoryData(
          category.categoryId,
          category.categoryName,
          _getIconForCategory(category.categoryName),
          _getColorForCategory(colorIndex),
          sessionCount,
        );
      }).toList();
    } catch (e) {
      print('Error loading categories: $e');
      // Fallback to empty list on error
      _categories = [];
    } finally {
      _categoriesLoading = false;
      notifyListeners();
    }
  }

  // Recent sessions data
  List<RecentSessionItem> _recentSessions = [];
  bool _recentSessionsLoading = false;

  List<RecentSessionItem> get recentSessions =>
      _recentSessions.take(3).toList();
  bool get recentSessionsLoading => _recentSessionsLoading;

  // Load recent sessions from database
  Future<void> loadRecentSessions() async {
    _recentSessionsLoading = true;
    notifyListeners();

    try {
      final userSessions = await _sessionsService.getUserSessions();
      print('HomeTabViewModel: Loaded ${userSessions.length} user sessions');

      // Convert SessionModel to RecentSessionItem
      _recentSessions = [];
      for (final session in userSessions.take(10)) {
        // Limit to 10 most recent
        print(
            'HomeTabViewModel: Processing session: ${session.sessionName} (ID: ${session.sessionId})');
        final recentItem =
            await SessionUtils.convertToRecentSessionItem(session);
        _recentSessions.add(recentItem);
      }

      print(
          'HomeTabViewModel: Final recent sessions count: ${_recentSessions.length}');
      // Print session titles for debugging
      for (final session in _recentSessions) {
        print('HomeTabViewModel: - ${session.title} (${session.subject})');
      }
    } catch (e) {
      print('Error loading recent sessions: $e');
      _recentSessions = [];
    } finally {
      _recentSessionsLoading = false;
      notifyListeners();
    }
  }

  // Example action updating points
  void addPoints(int value) {
    _points += value;
    notifyListeners();
  }

  // Notification methods
  void markAllNotificationsAsRead() {
    for (var notification in _notifications) {
      if (!notification.isRead) {
        final updatedNotification = NotificationItem(
          id: notification.id,
          title: notification.title,
          message: notification.message,
          timestamp: notification.timestamp,
          isRead: true,
          type: notification.type,
          actionUrl: notification.actionUrl,
        );
        final index = _notifications.indexWhere((n) => n.id == notification.id);
        if (index != -1) {
          _notifications[index] = updatedNotification;
        }
      }
    }
    notifyListeners();
  }

  void markNotificationAsRead(String notificationId) {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1 && !_notifications[index].isRead) {
      final notification = _notifications[index];
      _notifications[index] = NotificationItem(
        id: notification.id,
        title: notification.title,
        message: notification.message,
        timestamp: notification.timestamp,
        isRead: true,
        type: notification.type,
        actionUrl: notification.actionUrl,
      );
      notifyListeners();
    }
  }

  /// Refresh all home screen data
  Future<void> refresh() async {
    // Load user profile and all related data
    await loadUserProfile();
  }
}

class ExploreTabViewModel extends ChangeNotifier {
  final CategoriesService _categoriesService = CategoriesService();
  final SessionsService _sessionsService = SessionsService();
  final RecommendationService _recommendationService = RecommendationService();

  // Categories data
  List<CategoryData> _categories = [];
  bool _categoriesLoading = false;

  // Public sessions data
  List<RecentSessionItem> _recommendedSessions = [];
  List<RecentSessionItem> _trendingSessions = [];
  bool _sessionsLoading = false;

  List<RecentSessionItem> get recommendedSessions => _recommendedSessions;
  List<RecentSessionItem> get trendingSessions => _trendingSessions;
  List<CategoryData> get categories => _categories;
  bool get categoriesLoading => _categoriesLoading;
  bool get sessionsLoading => _sessionsLoading;

  // Load public sessions from database with intelligent recommendations
  Future<void> loadPublicSessions() async {
    _sessionsLoading = true;
    notifyListeners();

    try {
      print('[ExploreTabViewModel] Loading public sessions...');

      // Get intelligent recommendations for the user
      final recommendedSessionsData = await _recommendationService.getRecommendedSessions(limit: 10);
      print('[ExploreTabViewModel] Got ${recommendedSessionsData.length} recommended sessions');

      // Get trending sessions (most popular public sessions)
      final trendingSessionsData = await _sessionsService.getPublicSessions(limit: 10);
      print('[ExploreTabViewModel] Got ${trendingSessionsData.length} trending sessions');

      // Convert SessionModel to RecentSessionItem for recommended sessions
      final recommendedItems = <RecentSessionItem>[];
      for (final session in recommendedSessionsData) {
        final recentItem = await SessionUtils.convertToRecentSessionItem(
          session,
          isPublic: true,
        );
        recommendedItems.add(recentItem);
      }

      // Convert SessionModel to RecentSessionItem for trending sessions
      final trendingItems = <RecentSessionItem>[];
      for (final session in trendingSessionsData) {
        final recentItem = await SessionUtils.convertToRecentSessionItem(
          session,
          isPublic: true,
        );
        trendingItems.add(recentItem);
      }

      // Sort trending by popularity (number of listens)
      trendingItems.sort((a, b) => b.listens.compareTo(a.listens));

      _recommendedSessions = recommendedItems.take(8).toList();
      _trendingSessions = trendingItems.take(8).toList();

      print('[ExploreTabViewModel] Processed ${_recommendedSessions.length} recommended and ${_trendingSessions.length} trending sessions');
      
    } catch (e) {
      print('[ExploreTabViewModel] Error loading public sessions: $e');
      _recommendedSessions = [];
      _trendingSessions = [];
    } finally {
      _sessionsLoading = false;
      notifyListeners();
    }
  }

  // Initialize explore data
  Future<void> initializeExploreData() async {
    await Future.wait([
      loadCategories(),
      loadPublicSessions(),
    ]);
  }

  // Load categories from database
  Future<void> loadCategories() async {
    _categoriesLoading = true;
    notifyListeners();

    try {
      final categoriesWithCount =
          await _categoriesService.getCategoriesWithSessionCount();
      _categories = categoriesWithCount.map((data) {
        final category = data['category'] as CategoryModel;
        final sessionCount = data['sessionCount'] as int;
        final colorIndex = categoriesWithCount.indexOf(data);

        return CategoryData(
          category.categoryId,
          category.categoryName,
          _getIconForCategory(category.categoryName),
          _getColorForCategory(colorIndex),
          sessionCount,
        );
      }).toList();
    } catch (e) {
      print('Error loading categories: $e');
      _categories = [];
    } finally {
      _categoriesLoading = false;
      notifyListeners();
    }
  }

  IconData _getIconForCategory(String categoryName) {
    final key = categoryName.toLowerCase().replaceAll(' ', '');
    return SessionUtils.categoryIcons[key] ?? Icons.category;
  }

  Color _getColorForCategory(int index) {
    return SessionUtils
        .categoryColors[index % SessionUtils.categoryColors.length];
  }
}

// Utility methods for converting SessionModel to RecentSessionItem
class SessionUtils {
  static final CategoriesService _categoriesService = CategoriesService();

  static final SessionHistoryService _historyService = SessionHistoryService();
  static final SessionHistoryScoreService _scoreService =
      SessionHistoryScoreService();

  static Map<int, String> _categoryCache = {};

  // Shared category icons and colors
  static const Map<String, IconData> categoryIcons = {
    'chemistry': Icons.science,
    'biology': Icons.biotech,
    'english': Icons.menu_book,
    'history': Icons.history_edu,
    'technology': Icons.computer,
    'laws': Icons.gavel,
    'physics': Icons.auto_awesome,
    'mathematics': Icons.calculate,
    'literature': Icons.library_books,
    'geography': Icons.public,
  };

  static const List<Color> categoryColors = [
    Colors.orange,
    Colors.green,
    Colors.blue,
    Colors.brown,
    Colors.purple,
    Colors.red,
    Colors.teal,
    Colors.indigo,
    Colors.pink,
    Colors.cyan,
  ];

  /// Convert SessionModel to RecentSessionItem
  static Future<RecentSessionItem> convertToRecentSessionItem(
      SessionModel session,
      {bool isPublic = false}) async {
    try {
      print(
          'SessionUtils: Converting session ${session.sessionId} - ${session.sessionName}');

      // Get category name from cache or fetch it
      String categoryName = await _getCategoryName(session.categoryId);
      print('SessionUtils: Got category name: $categoryName');

      // Get actual duration from session history
      int sessionLength = await _getActualSessionDuration(session.sessionId);
      print('SessionUtils: Got session length: $sessionLength');

      // Generate appropriate uploader name
      String uploader =
          isPublic ? _generateUploaderName(session.sessionName) : 'You';
      print('SessionUtils: Got uploader: $uploader');

      // Get actual overall score from session history scores
      double sessionRating = await _getActualSessionRating(session.sessionId);
      print('SessionUtils: Got session rating: $sessionRating');

      final recentItem = RecentSessionItem(
        id: session.sessionId.toString(),
        subject: categoryName,
        title: session.sessionName,
        dateCreated: session.dateCreated,
        sessionLength: sessionLength, // Now using actual duration!
        sessionRating: sessionRating, // Now using actual scores!
        description: session.summaryText,
        uploader: uploader,
        listens: session.numOfListens,
        isPublic: session.isPublic,
      );

      print(
          'SessionUtils: Successfully converted session ${session.sessionId}');
      return recentItem;
    } catch (e) {
      print('SessionUtils: Error converting session ${session.sessionId}: $e');
      rethrow;
    }
  }

  /// Get category name with caching
  static Future<String> _getCategoryName(int categoryId) async {
    if (_categoryCache.containsKey(categoryId)) {
      return _categoryCache[categoryId]!;
    }

    try {
      final category = await _categoriesService.getCategoryById(categoryId);
      final categoryName = category?.categoryName ?? 'Unknown';
      _categoryCache[categoryId] = categoryName;
      return categoryName;
    } catch (e) {
      print('Error getting category name for ID $categoryId: $e');
      return 'Unknown';
    }
  }

  /// Get actual session duration from session history
  static Future<int> _getActualSessionDuration(int sessionId) async {
    try {
      final sessionHistory = await _historyService.getSessionHistory(sessionId);
      if (sessionHistory.isNotEmpty) {
        // Use the duration from the most recent session history entry
        final mostRecent = sessionHistory
            .reduce((a, b) => a.createdAt.isAfter(b.createdAt) ? a : b);
        return mostRecent.duration.inSeconds;
      }
    } catch (e) {
      print('Error fetching session duration for session $sessionId: $e');
    }

    // Fallback to estimation if no history found
    return _estimateSessionLength('');
  }

  /// Calculate estimated session length based on summary text
  static int _estimateSessionLength(String summaryText) {
    // Rough estimate: 150 words per minute reading speed
    // Average 5 characters per word
    final wordCount = summaryText.length / 5;
    final minutes = (wordCount / 150).ceil();
    return (minutes * 60).clamp(5 * 60, 60 * 60); // 5-60 minutes
  }

  /// Get the actual overall score for a session from session history
  static Future<double> _getActualSessionRating(int sessionId) async {
    try {
      // First get session history entries for this session
      final sessionHistory = await _historyService.getSessionHistory(sessionId);

      if (sessionHistory.isEmpty) {
        // No session history found, return 0.0
        return 0.0;
      }

      // Get scores for the latest session history entry
      final latestHistory = sessionHistory.first;
      final scores = await _scoreService
          .getScoresForSessionHistory(latestHistory.historyId);

      if (scores.isNotEmpty) {
        // Return the latest overall score as a ratio for display
        return scores.first.overallScoreAsRatio;
      }

      // Fallback to 0.0 if no scores found
      return 0.0;
    } catch (e) {
      print('Error fetching session rating: $e');
      return 0.0;
    }
  }

  /// Clear category cache (useful when categories are updated)
  static void clearCategoryCache() {
    _categoryCache.clear();
  }

  /// Generate a realistic uploader name for public sessions
  static String _generateUploaderName(String sessionTitle) {
    final uploaders = [
      'Dr. Sarah Chen',
      'Prof. Michael Rodriguez',
      'Dr. Lisa Thompson',
      'Prof. James Wilson',
      'Ms. Amanda Davis',
      'Dr. Robert Johnson',
      'Prof. Marie Dubois',
      'Dr. Vladimir Petrov',
      'Dr. Alex Park',
      'Prof. Emma Zhang',
      'Judge Patricia Moore',
      'Attorney David Miller',
      'Dr. Jennifer Lee',
      'Prof. Richard Kumar',
      'Dr. Stephen Hawkins',
      'Prof. Maria Santos',
      'Dr. Yuki Tanaka',
      'Prof. Winston Churchill III',
      'Dr. Catherine Smith',
      'Dr. Margaret Foster'
    ];

    // Use hash of session title to get consistent uploader for same session
    final hash = sessionTitle.hashCode.abs();
    return uploaders[hash % uploaders.length];
  }
}

class CategoryData {
  final int id;
  final String name;
  final IconData icon;
  final Color color;
  final int sessionCount;

  CategoryData(this.id, this.name, this.icon, this.color, this.sessionCount);
}
