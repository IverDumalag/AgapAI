import 'package:flutter/foundation.dart';
import 'package:agapai/data/services/sessions_services.dart';
import 'package:agapai/data/services/categories_services.dart';
import 'package:agapai/domain/models/sessions_model.dart';
import 'package:agapai/domain/models/category_model.dart';
import 'package:agapai/domain/models/pending_deletion_model.dart';

class SessionManagementViewModel extends ChangeNotifier {
  final SessionsService _sessionsService = SessionsService();
  final CategoriesService _categoriesService = CategoriesService();

  List<SessionModel> _sessions = [];
  List<CategoryModel> _categories = [];
  List<PendingDeletionModel> _pendingDeletions = [];
  bool _isLoading = false;
  String? _error;

  List<SessionModel> get sessions => _sessions;
  List<CategoryModel> get categories => _categories;
  List<PendingDeletionModel> get pendingDeletions => _pendingDeletions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  int get pendingDeletionCount => _pendingDeletions.length;
  bool get hasPendingDeletions => _pendingDeletions.isNotEmpty;

  /// Load all user sessions and pending deletions
  Future<void> loadSessions() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // OPTIMIZATION: Load sessions, categories, and pending deletions in parallel
      final results = await Future.wait([
        _sessionsService.getUserSessions(),
        _categoriesService.getAllCategories(),
        _sessionsService.pendingDeletionService.getPendingDeletions(),
      ]);

      _sessions = results[0] as List<SessionModel>;
      _categories = results[1] as List<CategoryModel>;
      _pendingDeletions = results[2] as List<PendingDeletionModel>;
    } catch (e) {
      _error = 'Failed to load sessions: $e';
      print('Error loading sessions: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load pending deletions
  Future<void> loadPendingDeletions() async {
    try {
      _pendingDeletions =
          await _sessionsService.pendingDeletionService.getPendingDeletions();
      notifyListeners();
    } catch (e) {
      print('Error loading pending deletions: $e');
    }
  }

  /// Load categories for dropdown
  Future<void> loadCategories() async {
    try {
      _categories = await _categoriesService.getAllCategories();
    } catch (e) {
      print('Error loading categories: $e');
    }
  }

  /// Mark session for deletion (add to pending deletions)
  Future<bool> deleteSession(int sessionId) async {
    try {
      final success = await _sessionsService.deleteSession(sessionId);
      if (success) {
        _sessions.removeWhere((session) => session.sessionId == sessionId);
        await loadPendingDeletions(); // Refresh pending deletions
        notifyListeners();
      }
      return success;
    } catch (e) {
      _error = 'Failed to delete session: $e';
      notifyListeners();
      return false;
    }
  }

  /// Restore a session from pending deletion
  Future<bool> restoreSession(int sessionId) async {
    try {
      final success = await _sessionsService.restoreSession(sessionId);
      if (success) {
        await loadSessions(); // Refresh all sessions and pending deletions
      }
      return success;
    } catch (e) {
      _error = 'Failed to restore session: $e';
      notifyListeners();
      return false;
    }
  }

  /// Permanently delete all pending deletions
  Future<bool> permanentlyDeleteAllPending() async {
    try {
      final deletedCount =
          await _sessionsService.permanentlyDeleteAllPendingDeletions();
      if (deletedCount >= 0) {
        await loadPendingDeletions(); // Refresh pending deletions
        return true;
      }
      return false;
    } catch (e) {
      _error = 'Failed to permanently delete sessions: $e';
      notifyListeners();
      return false;
    }
  }

  /// Check if a session is pending deletion
  bool isSessionPendingDeletion(int sessionId) {
    return _pendingDeletions.any((pd) => pd.sessionId == sessionId);
  }

  /// Get category name by ID
  String getCategoryName(int categoryId) {
    final category = _categories.firstWhere(
      (cat) => cat.categoryId == categoryId,
      orElse: () => CategoryModel(
        categoryId: categoryId,
        categoryName: 'Unknown',
      ),
    );
    return category.categoryName;
  }

  /// Refresh sessions list
  Future<void> refresh() async {
    await loadSessions();
  }

  /// Placeholder methods for future history and score management
  Future<void> manageHistory(int sessionId) async {
    // TODO: Implement session history management
    // This would show history entries for a specific session
  }

  Future<void> manageScores(int sessionId) async {
    // TODO: Implement session score management
    // This would show score entries for a specific session
  }
}
