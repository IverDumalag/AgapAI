import 'package:flutter/foundation.dart';
import 'package:agapai/data/services/sessions_services.dart';
import 'package:agapai/data/services/session_history_services.dart';
import 'package:agapai/data/services/session_history_score_services.dart';
import 'package:agapai/data/services/categories_services.dart';
import 'package:agapai/domain/models/sessions_model.dart';
import 'package:agapai/domain/models/category_model.dart';

class SessionManagementViewModel extends ChangeNotifier {
  final SessionsService _sessionsService = SessionsService();
  final SessionHistoryService _historyService = SessionHistoryService();
  final SessionHistoryScoreService _scoreService = SessionHistoryScoreService();
  final CategoriesService _categoriesService = CategoriesService();

  List<SessionModel> _sessions = [];
  List<CategoryModel> _categories = [];
  bool _isLoading = false;
  String? _error;

  List<SessionModel> get sessions => _sessions;
  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Load all user sessions
  Future<void> loadSessions() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _sessions = await _sessionsService.getUserSessions();
      await loadCategories();
    } catch (e) {
      _error = 'Failed to load sessions: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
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

  /// Delete a session
  Future<bool> deleteSession(int sessionId) async {
    try {
      final success = await _sessionsService.deleteSession(sessionId);
      if (success) {
        _sessions.removeWhere((session) => session.sessionId == sessionId);
        notifyListeners();
      }
      return success;
    } catch (e) {
      _error = 'Failed to delete session: $e';
      notifyListeners();
      return false;
    }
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
