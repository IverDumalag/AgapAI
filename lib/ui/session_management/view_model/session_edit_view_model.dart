import 'package:flutter/foundation.dart';
import 'package:agapai/data/services/sessions_services.dart';
import 'package:agapai/data/services/categories_services.dart';
import 'package:agapai/domain/models/sessions_model.dart';
import 'package:agapai/domain/models/category_model.dart';

class SessionEditViewModel extends ChangeNotifier {
  final SessionsService _sessionsService = SessionsService();
  final CategoriesService _categoriesService = CategoriesService();
  final int sessionId;

  SessionEditViewModel(this.sessionId);

  SessionModel? _session;
  List<CategoryModel> _categories = [];
  bool _isLoading = false;
  String? _error;

  // Form fields
  String _sessionName = '';
  String _summaryText = '';
  int? _categoryId;
  String? _sessionImageUrl;
  bool _isPublic = false;

  // Getters
  SessionModel? get session => _session;
  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get error => _error;

  String get sessionName => _sessionName;
  String get summaryText => _summaryText;
  int? get categoryId => _categoryId;
  String? get sessionImageUrl => _sessionImageUrl;
  bool get isPublic => _isPublic;

  /// Initialize - load session and categories
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Load both session and categories
      await Future.wait([
        _loadSession(),
        _loadCategories(),
      ]);
    } catch (e) {
      _error = 'Failed to load session: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadSession() async {
    _session = await _sessionsService.getSessionById(sessionId);
    if (_session != null) {
      _sessionName = _session!.sessionName;
      _summaryText = _session!.summaryText;
      _categoryId = _session!.categoryId;
      _sessionImageUrl = _session!.sessionImageUrl;
      _isPublic = _session!.isPublic;
    }
  }

  Future<void> _loadCategories() async {
    _categories = await _categoriesService.getAllCategories();
  }

  /// Form setters
  void setSessionName(String value) {
    _sessionName = value;
    notifyListeners();
  }

  void setSummaryText(String value) {
    _summaryText = value;
    notifyListeners();
  }

  void setCategoryId(int? value) {
    _categoryId = value;
    notifyListeners();
  }

  void setSessionImageUrl(String? value) {
    _sessionImageUrl = value;
    notifyListeners();
  }

  void setIsPublic(bool value) {
    _isPublic = value;
    notifyListeners();
  }

  /// Validation
  bool get canUpdate =>
      _sessionName.trim().isNotEmpty &&
      _summaryText.trim().isNotEmpty &&
      _categoryId != null;

  /// Update session
  Future<bool> updateSession() async {
    if (!canUpdate) {
      _error = 'Please fill in all required fields';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updatedSession = await _sessionsService.updateSession(
        sessionId,
        sessionName: _sessionName,
        summaryText: _summaryText,
        sessionImageUrl: _sessionImageUrl,
        isPublic: _isPublic,
      );

      if (updatedSession != null) {
        _session = updatedSession;
        return true;
      } else {
        throw Exception('Failed to update session');
      }
    } catch (e) {
      _error = 'Failed to update session: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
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
}
