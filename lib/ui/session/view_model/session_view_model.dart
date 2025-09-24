import 'package:flutter/material.dart';
import 'package:agapai/domain/models/session_item_model.dart';
import 'package:agapai/data/services/categories_services.dart';
import 'package:agapai/data/services/sessions_services.dart';

import 'package:agapai/data/services/session_history_services.dart';
import 'package:agapai/data/services/session_history_score_services.dart';

import 'package:agapai/data/services/session_history_score_services.dart';
import 'package:agapai/domain/models/sessions_history_scores_model.dart';

import 'package:agapai/domain/models/category_model.dart';

enum SessionSortOption {
  recent,
  popular,
  accuracy,
}

class SessionDisplay {
  final SessionItem item;
  final int sessionLength;
  final double sessionRating;
  final String uploader;
  final bool isPublic;

  final bool isRatingPercentage; // If true, sessionRating is 1-100 scale


  final int listens;
  final double? accuracyScore; // Best accuracy score from session history

  SessionDisplay({
    required this.item,
    required this.sessionLength,
    required this.sessionRating,
    required this.uploader,
    required this.isPublic,

    this.isRatingPercentage = false,

    required this.listens,
    this.accuracyScore,

  });
}

class SessionsTabViewModel extends ChangeNotifier {
  final CategoriesService _categoriesService = CategoriesService();
  final SessionsService _sessionsService = SessionsService();

  final SessionHistoryService _historyService = SessionHistoryService();

  final SessionHistoryScoreService _scoreService = SessionHistoryScoreService();

  // Categories data
  List<CategoryModel> _categories = [];
  bool _categoriesLoading = false;

  // Sessions data
  List<SessionDisplay> _sessions = [];
  bool _sessionsLoading = false;
  Map<int, String> _categoryCache = {};

  // Filters
  String _query = '';
  String? _activeSubject;
  String? _selectedCategory;
  SessionSortOption _sortOption = SessionSortOption.recent;

  // Getters
  String get query => _query;
  String? get activeSubject => _activeSubject;
  String? get selectedCategory => _selectedCategory;
  SessionSortOption get sortOption => _sortOption;
  List<CategoryModel> get categories => _categories;
  bool get categoriesLoading => _categoriesLoading;
  bool get sessionsLoading => _sessionsLoading;
  List<String> get categoryNames =>
      ['All'] + _categories.map((c) => c.categoryName).toList();

  // Get filtered and sorted sessions
  List<SessionDisplay> get sessions {
    Iterable<SessionDisplay> list = _sessions;
    
    // Apply filters
    if (_activeSubject != null) {
      list = list.where((s) => s.item.subtitle == _activeSubject);
    }
    if (_selectedCategory != null) {
      list = list.where((s) => s.item.subtitle == _selectedCategory);
    }
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      list = list.where((s) =>
          s.item.title.toLowerCase().contains(q) ||
          s.item.subtitle.toLowerCase().contains(q));
    }
    
    // Convert to list for sorting
    final sortedList = list.toList();
    
    // Apply sorting
    switch (_sortOption) {
      case SessionSortOption.recent:
        sortedList.sort((a, b) => b.item.date.compareTo(a.item.date));
        break;
      case SessionSortOption.popular:
        sortedList.sort((a, b) => b.listens.compareTo(a.listens));
        break;
      case SessionSortOption.accuracy:
        sortedList.sort((a, b) {
          // Sort by accuracy score (descending), nulls at the end
          if (a.accuracyScore == null && b.accuracyScore == null) return 0;
          if (a.accuracyScore == null) return 1;
          if (b.accuracyScore == null) return -1;
          return b.accuracyScore!.compareTo(a.accuracyScore!);
        });
        break;
    }
    
    return sortedList;
  }

  // Load user sessions from database
  Future<void> loadSessions() async {
    _sessionsLoading = true;
    notifyListeners();

    try {
      final userSessions = await _sessionsService.getUserSessions();
      
      // Get all user scores to match with sessions
      final allScores = await _scoreService.getUserScores();
      
      _sessions = [];

      for (final session in userSessions) {
        // Get category name
        final categoryName = await _getCategoryName(session.categoryId);

        // Get best accuracy score for this session
        final accuracyScore = _getBestAccuracyScoreForSession(session.sessionId, allScores);

        // Convert to SessionItem format
        final sessionItem = SessionItem(
          id: session.sessionId.toString(),
          title: session.sessionName,
          subtitle: categoryName,
          date: session.dateCreated,
        );

        // Get actual session rating from database
        final actualRating = await _getActualSessionRating(session.sessionId);

        // Create SessionDisplay
        final sessionDisplay = SessionDisplay(
          item: sessionItem,
          sessionLength: _estimateSessionLength(session.summaryText),
          sessionRating: actualRating, // Now using actual scores!
          uploader: 'You', // Since these are user's own sessions
          isPublic: session.isPublic,

          isRatingPercentage: false, // Using ratio format (0-1 scale)

          listens: session.numOfListens,
          accuracyScore: accuracyScore,

        );

        _sessions.add(sessionDisplay);
      }
    } catch (e) {
      print('Error loading sessions: $e');
      _sessions = [];
    } finally {
      _sessionsLoading = false;
      notifyListeners();
    }
  }

  // Get category name with caching
  Future<String> _getCategoryName(int categoryId) async {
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

  // Estimate session length based on text content
  int _estimateSessionLength(String summaryText) {
    // Rough estimate: 150 words per minute reading speed
    // Average 5 characters per word
    final wordCount = summaryText.length / 5;
    final minutes = (wordCount / 150).ceil();
    return (minutes * 60).clamp(5 * 60, 60 * 60); // 5-60 minutes
  }

  /// Get the actual overall score for a session from session history
  Future<double> _getActualSessionRating(int sessionId) async {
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

  // Get the best accuracy score for a session from the provided scores list
  double? _getBestAccuracyScoreForSession(int sessionId, List<SessionHistoryScoreModel> allScores) {
    try {
      // Filter scores for this specific session
      // The scores contain session_history relation which has session_id
      final sessionScores = allScores.where((score) {
        // Access the nested session_history data
        final sessionHistory = (score as dynamic).session_history;
        if (sessionHistory != null) {
          final sessionIdFromScore = sessionHistory['session_id'];
          return sessionIdFromScore == sessionId;
        }
        return false;
      }).toList();
      
      if (sessionScores.isEmpty) return null;
      
      // Return the highest overall score
      return sessionScores
          .map((score) => score.overallScore)
          .reduce((a, b) => a > b ? a : b);
    } catch (e) {
      print('Error getting accuracy score for session $sessionId: $e');
      return null;
    }
  }

  // Filter methods
  void setQuery(String value) {
    if (value == _query) return;
    _query = value;
    notifyListeners();
  }

  void toggleSubject(String? subject) {
    if (_activeSubject == subject) {
      _activeSubject = null;
    } else {
      _activeSubject = subject;
    }
    notifyListeners();
  }

  void setSelectedCategory(String? category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    // Clear active subject when using category filter
    _activeSubject = null;
    notifyListeners();
  }

  void setSortOption(SessionSortOption option) {
    if (_sortOption == option) return;
    _sortOption = option;
    notifyListeners();
  }

  List<String> get subjects {
    // Get unique subjects from sessions
    final subjects = _sessions.map((s) => s.item.subtitle).toSet().toList();
    subjects.sort();
    return subjects;
  }

  // Load categories from database
  Future<void> loadCategories() async {
    _categoriesLoading = true;
    notifyListeners();

    try {
      _categories = await _categoriesService.getAllCategories();
    } catch (e) {
      print('Error loading categories: $e');
      _categories = [];
    } finally {
      _categoriesLoading = false;
      notifyListeners();
    }
  }

  /// Delete a session
  Future<bool> deleteSession(int sessionId) async {
    try {
      final success = await _sessionsService.deleteSession(sessionId);
      if (success) {
        _sessions
            .removeWhere((session) => session.item.id == sessionId.toString());
        notifyListeners();
      }
      return success;
    } catch (e) {
      print('Error deleting session: $e');
      return false;
    }
  }

  /// Refresh sessions list
  Future<void> refresh() async {
    await loadSessions();
  }
}
