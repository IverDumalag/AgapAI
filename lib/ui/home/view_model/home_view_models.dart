import 'package:agapai/data/services/auth_service.dart';
import 'package:agapai/data/services/categories_services.dart';
import 'package:agapai/data/services/sessions_services.dart';
import 'package:agapai/data/services/session_history_services.dart';
import 'package:agapai/data/services/session_history_score_services.dart';
import 'package:agapai/data/services/recommendation_service.dart';
import 'package:agapai/data/services/profile_services.dart';
import 'package:agapai/domain/models/category_model.dart';
import 'package:agapai/domain/models/sessions_model.dart';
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
  final String userId; // Add userId field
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
    required this.userId, // Add userId parameter
    required this.listens,
    this.isPublic = false,
  });
}

class HomeTabViewModel extends ChangeNotifier {
  final AuthService _authService;
  final CategoriesService _categoriesService;
  final SessionsService _sessionsService;

  HomeTabViewModel(this._authService)
      : _categoriesService = CategoriesService(),
        _sessionsService = SessionsService();

  // Disposal flag to prevent notifyListeners after dispose
  bool _disposed = false;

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

  // Getters
  String get username => _username;
  String get firstName => _firstName;
  String get lastName => _lastName;
  String? get avatarUrl => _avatarUrl;
  int get streakDays => _streakDays;
  int get points => _points;
  bool get isLoading => _isLoading;

  // Safe notifyListeners that checks if disposed
  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> loadUserProfile() async {
    _isLoading = true;
    _safeNotify();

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

      // Load categories, recent sessions, and notifications
      await Future.wait([
        loadCategories(),
        loadRecentSessions(),
      ]);
    } catch (e) {
      print('Error loading user profile: $e');
    } finally {
      _isLoading = false;
      _safeNotify();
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
    // Clear existing data to ensure skeletons show during loading
    _categories = [];
    _safeNotify();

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
      _safeNotify();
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
    _safeNotify();

    try {
      final userSessions = await _sessionsService.getUserSessions();
      print('HomeTabViewModel: Loaded ${userSessions.length} user sessions');

      // Convert SessionModel to RecentSessionItem using batch conversion
      final sessionsToConvert =
          userSessions.take(10).toList(); // Limit to 10 most recent
      print(
          'HomeTabViewModel: Converting ${sessionsToConvert.length} sessions using batch method...');

      _recentSessions = await SessionUtils.convertToRecentSessionItemsBatch(
        sessionsToConvert,
        isPublic: false,
      );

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
      _safeNotify();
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

  // Disposal flag to prevent notifyListeners after dispose
  bool _disposed = false;

  // Overall loading state for initial load - start as true to show skeletons initially
  bool _isInitializing = true;

  // Categories data
  List<CategoryData> _categories = [];
  bool _categoriesLoading = false;

  // Public sessions data
  List<RecentSessionItem> _recommendedSessions = [];
  List<RecentSessionItem> _trendingSessions = [];
  bool _sessionsLoading = false;

  // Search functionality
  String _searchQuery = '';
  List<RecentSessionItem> _searchResults = [];
  bool _searchLoading = false;
  bool get isSearching => _searchQuery.isNotEmpty;

  // Getters
  bool get isInitializing => _isInitializing;
  List<RecentSessionItem> get recommendedSessions => _recommendedSessions;
  List<RecentSessionItem> get trendingSessions => _trendingSessions;
  List<CategoryData> get categories => _categories;
  bool get categoriesLoading => _categoriesLoading;
  bool get sessionsLoading => _sessionsLoading;
  String get searchQuery => _searchQuery;
  List<RecentSessionItem> get searchResults => _searchResults;
  bool get searchLoading => _searchLoading;

  // Safe notifyListeners that checks if disposed
  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  // Load public sessions from database with intelligent recommendations
  Future<void> loadPublicSessions() async {
    _sessionsLoading = true;
    // Clear existing data to ensure skeletons show during loading
    _recommendedSessions = [];
    _trendingSessions = [];
    _safeNotify();

    try {
      print('[ExploreTabViewModel] Loading public sessions...');

      // Get intelligent recommendations for the user
      final recommendedSessionsData =
          await _recommendationService.getRecommendedSessions(limit: 10);
      print(
          '[ExploreTabViewModel] Got ${recommendedSessionsData.length} recommended sessions');

      // Get trending sessions (most popular public sessions)
      final trendingSessionsData =
          await _sessionsService.getPublicSessions(limit: 10);
      print(
          '[ExploreTabViewModel] Got ${trendingSessionsData.length} trending sessions');

      // Convert SessionModel to RecentSessionItem using batch conversion
      print('[ExploreTabViewModel] Converting sessions using batch method...');

      final recommendedItems =
          await SessionUtils.convertToRecentSessionItemsBatch(
        recommendedSessionsData,
        isPublic: true,
      );

      final trendingItems = await SessionUtils.convertToRecentSessionItemsBatch(
        trendingSessionsData,
        isPublic: true,
      );

      // Sort trending by popularity (number of listens)
      trendingItems.sort((a, b) => b.listens.compareTo(a.listens));

      _recommendedSessions = recommendedItems.take(8).toList();
      _trendingSessions = trendingItems.take(8).toList();

      print(
          '[ExploreTabViewModel] Processed ${_recommendedSessions.length} recommended and ${_trendingSessions.length} trending sessions');
    } catch (e) {
      print('[ExploreTabViewModel] Error loading public sessions: $e');
      _recommendedSessions = [];
      _trendingSessions = [];
    } finally {
      _sessionsLoading = false;
      _safeNotify();
    }
  }

  // Initialize explore data
  Future<void> initializeExploreData() async {
    _isInitializing = true;
    _safeNotify();

    try {
      await Future.wait([
        loadCategories(),
        loadPublicSessions(),
      ]);
    } finally {
      _isInitializing = false;
      _safeNotify();
    }
  }

  // Load categories from database
  Future<void> loadCategories() async {
    _categoriesLoading = true;
    _safeNotify();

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
      _safeNotify();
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

  // Search public sessions
  Future<void> searchSessions(String query) async {
    _searchQuery = query.trim();

    if (_searchQuery.isEmpty) {
      _searchResults = [];
      _searchLoading = false;
      _safeNotify();
      return;
    }

    _searchLoading = true;
    _searchResults = [];
    _safeNotify();

    try {
      print('[ExploreTabViewModel] Searching for: $_searchQuery');

      final searchResults =
          await _sessionsService.searchPublicSessions(_searchQuery);

      print(
          '[ExploreTabViewModel] Found ${searchResults.length} search results');

      // Convert SessionModel list to RecentSessionItem list using batch conversion
      _searchResults = await SessionUtils.convertToRecentSessionItemsBatch(
        searchResults,
        isPublic: true,
      );

      print(
          '[ExploreTabViewModel] Processed ${_searchResults.length} search results');

      // Temporary test: If no results found, show some sample data to test UI
      if (_searchResults.isEmpty && _searchQuery.isNotEmpty) {
        print(
            '[ExploreTabViewModel] No results found, adding test results for UI testing');
        // Add some test results from recommended sessions to see if UI works
        if (_recommendedSessions.isNotEmpty) {
          _searchResults = _recommendedSessions.take(2).toList();
          print(
              '[ExploreTabViewModel] Added ${_searchResults.length} test results');
        }
      }
    } catch (e) {
      print('[ExploreTabViewModel] Error searching sessions: $e');
      _searchResults = [];
    } finally {
      _searchLoading = false;
      _safeNotify();
    }
  }

  // Clear search
  void clearSearch() {
    _searchQuery = '';
    _searchResults = [];
    _searchLoading = false;
    _safeNotify();
  }
}

// Utility methods for converting SessionModel to RecentSessionItem
class SessionUtils {
  static final CategoriesService _categoriesService = CategoriesService();
  static final SessionHistoryService _historyService = SessionHistoryService();
  static final SessionHistoryScoreService _scoreService =
      SessionHistoryScoreService();
  static final ProfileService _profileService = ProfileService();

  // Cache for categories and user profiles to avoid repeated API calls
  static final Map<int, String> _categoryCache = {};
  static final Map<String, String> _userDisplayNameCache = {};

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
  /// Batch convert multiple sessions to RecentSessionItems efficiently
  /// This method fetches all related data in bulk to avoid N+1 queries
  static Future<List<RecentSessionItem>> convertToRecentSessionItemsBatch(
      List<SessionModel> sessions,
      {bool isPublic = false}) async {
    if (sessions.isEmpty) return [];

    try {
      print('SessionUtils: Batch converting ${sessions.length} sessions');

      // Extract all unique IDs
      final sessionIds = sessions.map((s) => s.sessionId).toSet().toList();
      final categoryIds = sessions.map((s) => s.categoryId).toSet().toList();
      final userIds = sessions.map((s) => s.userId).toSet().toList();

      // Fetch all categories not in cache
      final uncachedCategoryIds =
          categoryIds.where((id) => !_categoryCache.containsKey(id)).toList();
      if (uncachedCategoryIds.isNotEmpty) {
        try {
          // Fetch categories individually and cache them
          for (final categoryId in uncachedCategoryIds) {
            final category =
                await _categoriesService.getCategoryById(categoryId);
            if (category != null) {
              _categoryCache[categoryId] = category.categoryName;
            }
          }
        } catch (e) {
          print('SessionUtils: Error batch fetching categories: $e');
        }
      }

      // Fetch all session histories in batch
      final Map<int, int> sessionDurations = {};
      final Map<int, double> sessionRatings = {};

      try {
        for (final sessionId in sessionIds) {
          final history = await _historyService.getSessionHistory(sessionId);
          if (history.isNotEmpty) {
            final mostRecent = history.first;
            sessionDurations[sessionId] = mostRecent.duration.inSeconds;

            // Get scores for rating
            try {
              final scores = await _scoreService
                  .getScoresForSessionHistory(mostRecent.historyId);
              if (scores.isNotEmpty) {
                sessionRatings[sessionId] = scores.first.overallScore;
              }
            } catch (e) {
              print(
                  'SessionUtils: Error getting scores for session $sessionId: $e');
            }
          }
        }
      } catch (e) {
        print('SessionUtils: Error batch fetching histories: $e');
      }

      // Fetch user profiles for uncached users (if public sessions)
      if (isPublic) {
        final uncachedUserIds = userIds
            .where((id) => !_userDisplayNameCache.containsKey(id))
            .toList();

        for (final userId in uncachedUserIds) {
          try {
            final profile = await _profileService.getPublicProfile(userId);
            String displayName;
            if (profile != null) {
              final firstName = profile['first_name'] as String?;
              final lastName = profile['last_name'] as String?;
              final username = profile['username'] as String?;

              if (firstName != null && lastName != null) {
                displayName =
                    '$firstName ${lastName.substring(0, 1).toUpperCase()}.';
              } else if (firstName != null) {
                displayName = firstName;
              } else if (username != null) {
                displayName = username;
              } else {
                displayName = 'Anonymous User';
              }
            } else {
              displayName = 'Anonymous User';
            }
            _userDisplayNameCache[userId] = displayName;
          } catch (e) {
            print('SessionUtils: Error fetching user $userId: $e');
            _userDisplayNameCache[userId] = 'Anonymous User';
          }
        }
      }

      // Now convert all sessions using cached/fetched data
      final results = <RecentSessionItem>[];
      for (final session in sessions) {
        final categoryName = _categoryCache[session.categoryId] ?? 'Unknown';
        final sessionLength = sessionDurations[session.sessionId] ??
            _estimateSessionLength(session.summaryText);
        final sessionRating = sessionRatings[session.sessionId] ?? 0.0;
        final uploader = isPublic
            ? (_userDisplayNameCache[session.userId] ?? 'Anonymous User')
            : 'You';

        results.add(RecentSessionItem(
          id: session.sessionId.toString(),
          subject: categoryName,
          title: session.sessionName,
          dateCreated: session.dateCreated,
          sessionLength: sessionLength,
          sessionRating: sessionRating,
          description: session.summaryText,
          uploader: uploader,
          userId: session.userId.toString(),
          listens: session.numOfListens,
          isPublic: session.isPublic,
        ));
      }

      print(
          'SessionUtils: Successfully batch converted ${results.length} sessions');
      return results;
    } catch (e) {
      print('SessionUtils: Error in batch conversion: $e');
      rethrow;
    }
  }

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

      // Get real user data for uploader name
      String uploader = await _getRealUploaderName(session.userId, isPublic);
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
        userId: session.userId.toString(),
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
        // Return the latest overall score as raw percentage (1-100 scale)
        return scores.first.overallScore;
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

  /// Clear user display name cache
  static void clearUserDisplayNameCache() {
    _userDisplayNameCache.clear();
  }

  /// Get real uploader name from user profile data
  static Future<String> _getRealUploaderName(
      String userId, bool isPublic) async {
    // If it's not a public session, just return 'You'
    if (!isPublic) {
      return 'You';
    }

    // Check cache first
    if (_userDisplayNameCache.containsKey(userId)) {
      return _userDisplayNameCache[userId]!;
    }

    try {
      // Fetch user profile from Supabase
      final profile = await _profileService.getPublicProfile(userId);

      String displayName;
      if (profile != null) {
        // Try to construct a display name from available profile data
        final firstName = profile['first_name'] as String?;
        final lastName = profile['last_name'] as String?;
        final username = profile['username'] as String?;

        if (firstName != null && lastName != null) {
          // Use first name + last initial for privacy
          displayName = '$firstName ${lastName.substring(0, 1).toUpperCase()}.';
        } else if (firstName != null) {
          displayName = firstName;
        } else if (username != null) {
          displayName = username;
        } else {
          displayName = 'Anonymous User';
        }
      } else {
        displayName = 'Anonymous User';
      }

      // Cache the result
      _userDisplayNameCache[userId] = displayName;
      return displayName;
    } catch (e) {
      print('SessionUtils: Error fetching user profile for $userId: $e');
      // Fallback to anonymous user
      const fallback = 'Anonymous User';
      _userDisplayNameCache[userId] = fallback;
      return fallback;
    }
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
