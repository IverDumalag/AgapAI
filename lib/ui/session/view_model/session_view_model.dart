import 'package:flutter/material.dart';
import 'package:agapai/domain/models/session_item_model.dart';
import 'package:agapai/data/services/categories_services.dart';
import 'package:agapai/data/services/sessions_services.dart';
import 'package:agapai/data/services/pending_deletion_service.dart';
import 'package:agapai/data/services/session_history_services.dart';
import 'package:agapai/data/services/session_history_score_services.dart';
import 'package:agapai/data/services/session_archive_service.dart';

import 'package:agapai/domain/models/sessions_history_scores_model.dart';

import 'package:agapai/domain/models/category_model.dart';
import 'package:agapai/domain/models/pending_deletion_model.dart';
import 'package:agapai/domain/models/session_archive_model.dart';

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
  final PendingDeletionService _pendingDeletionService =
      PendingDeletionService();
  final SessionArchiveService _archiveService = SessionArchiveService();

  final SessionHistoryService _historyService = SessionHistoryService();

  final SessionHistoryScoreService _scoreService = SessionHistoryScoreService();

  // Categories data
  List<CategoryModel> _categories = [];
  bool _categoriesLoading = false;

  // Sessions data
  List<SessionDisplay> _sessions = [];
  bool _sessionsLoading = false;
  final Map<int, String> _categoryCache = {};
  List<PendingDeletionModel> _pendingDeletions = [];
  int _archivedSessionsCount = 0;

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
  List<PendingDeletionModel> get pendingDeletions => _pendingDeletions;
  int get pendingDeletionCount => _pendingDeletions.length;
  int get archivedSessionsCount => _archivedSessionsCount;
  bool get hasPendingDeletions => _pendingDeletions.isNotEmpty;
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

      // OPTIMIZATION: Batch fetch all categories and ratings to avoid N+1 queries
      final sessionIds = userSessions.map((s) => s.sessionId).toList();
      final categoryIds =
          userSessions.map((s) => s.categoryId).toSet().toList();

      // Fetch all categories not in cache
      final uncachedCategoryIds =
          categoryIds.where((id) => !_categoryCache.containsKey(id)).toList();
      if (uncachedCategoryIds.isNotEmpty) {
        try {
          for (final categoryId in uncachedCategoryIds) {
            final category =
                await _categoriesService.getCategoryById(categoryId);
            if (category != null) {
              _categoryCache[categoryId] = category.categoryName;
            }
          }
        } catch (e) {
          print('Error batch fetching categories: $e');
        }
      }

      // Batch fetch all session histories and ratings
      final Map<int, double> sessionRatings = {};
      try {
        for (final sessionId in sessionIds) {
          final history = await _historyService.getSessionHistory(sessionId);
          if (history.isNotEmpty) {
            final latestHistory = history.first;
            final scores = await _scoreService
                .getScoresForSessionHistory(latestHistory.historyId);
            if (scores.isNotEmpty) {
              sessionRatings[sessionId] = scores.first.overallScore;
            }
          }
        }
      } catch (e) {
        print('Error batch fetching ratings: $e');
      }

      // Now convert all sessions using cached/fetched data
      for (final session in userSessions) {
        // Get category name from cache
        final categoryName = _categoryCache[session.categoryId] ?? 'Unknown';

        // Get best accuracy score for this session
        final accuracyScore =
            _getBestAccuracyScoreForSession(session.sessionId, allScores);

        // Convert to SessionItem format
        final sessionItem = SessionItem(
          id: session.sessionId.toString(),
          title: session.sessionName,
          subtitle: categoryName,
          date: session.dateCreated,
        );

        // Get rating from batch-fetched data
        final actualRating = sessionRatings[session.sessionId] ?? 0.0;

        // Create SessionDisplay
        final sessionDisplay = SessionDisplay(
          item: sessionItem,
          sessionLength: _estimateSessionLength(session.summaryText),
          sessionRating: actualRating, // Now using actual scores!
          uploader: 'You', // Since these are user's own sessions
          isPublic: session.isPublic,

          isRatingPercentage:
              true, // Now using raw percentage format (1-100 scale)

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

      // Also load pending deletions and archived sessions count when loading sessions
      await _loadPendingDeletions();
      await _loadArchivedSessionsCount();
      notifyListeners();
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

  // Get the best accuracy score for a session from the provided scores list
  double? _getBestAccuracyScoreForSession(
      int sessionId, List<SessionHistoryScoreModel> allScores) {
    try {
      // Filter scores for this specific session
      // The scores contain session_history relation which has session_id
      final sessionScores = allScores.where((score) {
        // Access the nested session_history data
        final sessionHistory = score.sessionHistory;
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

  /// Delete a session (archive it instead of marking for pending deletion)
  Future<bool> deleteSession(int sessionId) async {
    try {
      print('SessionsTabViewModel: Archiving session $sessionId');
      final success = await _archiveService.archiveSession(sessionId,
          reason: 'user_delete');
      if (success) {
        // Remove from current sessions
        _sessions
            .removeWhere((session) => session.item.id == sessionId.toString());

        // Reload pending deletions and archived sessions count to update UI
        await _loadPendingDeletions();
        await _loadArchivedSessionsCount();
        notifyListeners();
        print('SessionsTabViewModel: Successfully archived session $sessionId');
      } else {
        print('SessionsTabViewModel: Failed to archive session $sessionId');
      }
      return success;
    } catch (e) {
      print('Error archiving session: $e');
      return false;
    }
  }

  /// Restore a session from pending deletion
  Future<bool> restoreSession(int sessionId) async {
    try {
      final success = await _sessionsService.restoreSession(sessionId);
      if (success) {
        // Reload both sessions and pending deletions
        await loadSessions();
        await _loadPendingDeletions();
        notifyListeners();
      }
      return success;
    } catch (e) {
      print('Error restoring session: $e');
      return false;
    }
  }

  /// Restore all pending deletions
  Future<bool> restoreAllPendingSessions() async {
    try {
      bool allSuccessful = true;

      // Create a copy of the list to avoid modification during iteration
      final pendingDeletionsCopy =
          List<PendingDeletionModel>.from(_pendingDeletions);

      for (final deletion in pendingDeletionsCopy) {
        final success =
            await _sessionsService.restoreSession(deletion.sessionId);
        if (!success) {
          allSuccessful = false;
          print('Failed to restore session: ${deletion.sessionId}');
        }
      }

      if (allSuccessful || pendingDeletionsCopy.isNotEmpty) {
        // Reload both sessions and pending deletions
        await loadSessions();
        await _loadPendingDeletions();
        notifyListeners();
      }

      return allSuccessful;
    } catch (e) {
      print('Error restoring all pending sessions: $e');
      return false;
    }
  }

  /// Permanently delete all pending deletions
  Future<bool> permanentlyDeleteAllPendingSessions() async {
    try {
      final deletedCount =
          await _sessionsService.permanentlyDeleteAllPendingDeletions();
      if (deletedCount > 0) {
        _pendingDeletions.clear();
        notifyListeners();
        return true;
      }
      return deletedCount >= 0; // Return true even if 0 (nothing to delete)
    } catch (e) {
      print('Error permanently deleting pending sessions: $e');
      return false;
    }
  }

  /// Load pending deletions from local storage
  Future<void> _loadPendingDeletions() async {
    try {
      _pendingDeletions = await _pendingDeletionService.getPendingDeletions();
    } catch (e) {
      print('Error loading pending deletions: $e');
      _pendingDeletions = [];
    }
  }

  /// Load archived sessions count with retry logic for authentication state
  Future<void> _loadArchivedSessionsCount() async {
    try {
      // Wait a bit longer for auth state to be established on first load
      const maxRetries = 3;
      const retryDelay = Duration(milliseconds: 500);

      for (int attempt = 1; attempt <= maxRetries; attempt++) {
        try {
          _archivedSessionsCount =
              await _archiveService.getArchivedSessionsCount();
          print(
              'SessionsTabViewModel: Successfully loaded archived sessions count: $_archivedSessionsCount (attempt $attempt)');
          return; // Success, exit retry loop
        } catch (e) {
          print(
              'SessionsTabViewModel: Attempt $attempt failed to load archived sessions count: $e');
          if (attempt < maxRetries) {
            print(
                'SessionsTabViewModel: Retrying in ${retryDelay.inMilliseconds}ms...');
            await Future.delayed(retryDelay);
          }
        }
      }

      // All retries failed
      print(
          'SessionsTabViewModel: All retries failed, setting archived sessions count to 0');
      _archivedSessionsCount = 0;
    } catch (e) {
      print('SessionsTabViewModel: Error loading archived sessions count: $e');
      _archivedSessionsCount = 0;
    }
  }

  /// Permanently delete a single session immediately (remove from pending and delete from database)
  Future<bool> permanentlyDeleteSingleSession(int sessionId) async {
    try {
      // Remove from pending deletions first
      await _pendingDeletionService.removeFromPendingDeletion(sessionId);

      // Permanently delete from database
      final success =
          await _sessionsService.permanentlyDeleteSession(sessionId);

      if (success) {
        // Update local state
        await _loadPendingDeletions();
        notifyListeners();
      }

      return success;
    } catch (e) {
      print('Error permanently deleting session $sessionId: $e');
      return false;
    }
  }

  // New methods for archived sessions management

  /// Get archived sessions (these appear in the bin now) with retry logic
  Future<List<SessionArchiveModel>> getArchivedSessions() async {
    const maxRetries = 3;
    const retryDelay = Duration(milliseconds: 500);

    for (int attempt = 1; attempt <= maxRetries; attempt++) {
      try {
        final result = await _archiveService.getArchivedSessions();
        print(
            'SessionsTabViewModel: Successfully loaded ${result.length} archived sessions (attempt $attempt)');
        return result;
      } catch (e) {
        print(
            'SessionsTabViewModel: Attempt $attempt failed to load archived sessions: $e');
        if (attempt < maxRetries) {
          print(
              'SessionsTabViewModel: Retrying in ${retryDelay.inMilliseconds}ms...');
          await Future.delayed(retryDelay);
        }
      }
    }

    // All retries failed
    print('SessionsTabViewModel: All retries failed, returning empty list');
    return [];
  }

  /// Restore an archived session back to live sessions
  Future<bool> restoreArchivedSession(int originalSessionId) async {
    try {
      final success = await _archiveService
          .restoreArchivedSession(originalSessionId, consumeArchive: true);
      if (success) {
        // Reload sessions and pending deletions
        await loadSessions();
        await _loadPendingDeletions();
        await _loadArchivedSessionsCount();
        notifyListeners();
      }
      return success;
    } catch (e) {
      print('Error restoring archived session $originalSessionId: $e');
      return false;
    }
  }

  /// Permanently delete an archived session (cannot be undone)
  Future<bool> permanentlyDeleteArchivedSession(int originalSessionId) async {
    try {
      final success = await _archiveService
          .permanentlyDeleteArchivedSession(originalSessionId);
      if (success) {
        // Update pending deletions to refresh the UI
        await _loadPendingDeletions();
        await _loadArchivedSessionsCount();
        notifyListeners();
      }
      return success;
    } catch (e) {
      print(
          'Error permanently deleting archived session $originalSessionId: $e');
      return false;
    }
  }

  /// Restore all archived sessions
  Future<bool> restoreAllArchivedSessions() async {
    try {
      final archivedSessions = await getArchivedSessions();
      final uniqueSessionIds =
          archivedSessions.map((s) => s.originalSessionId).toSet().toList();

      bool allSuccess = true;
      for (final sessionId in uniqueSessionIds) {
        final success = await _archiveService.restoreArchivedSession(sessionId,
            consumeArchive: true);
        if (!success) {
          allSuccess = false;
        }
      }

      if (allSuccess) {
        await loadSessions();
        await _loadPendingDeletions();
        await _loadArchivedSessionsCount();
        notifyListeners();
      }

      return allSuccess;
    } catch (e) {
      print('Error restoring all archived sessions: $e');
      return false;
    }
  }

  /// Get count of archived sessions
  Future<int> getArchivedSessionsCount() async {
    try {
      return await _archiveService.getArchivedSessionsCount();
    } catch (e) {
      print('Error getting archived sessions count: $e');
      return 0;
    }
  }

  /// Refresh archived sessions count and notify listeners
  Future<void> refreshArchivedSessionsCount() async {
    await _loadArchivedSessionsCount();
    notifyListeners();
  }

  @override
  void dispose() {
    // Don't stop the timer here since it's a singleton service that may be used elsewhere
    // The timer will be stopped when the app is disposed or manually stopped
    super.dispose();
  }

  /// Refresh sessions list
  Future<void> refresh() async {
    await loadSessions();
  }
}
