import 'package:flutter/material.dart';
import 'package:agapai/ui/home/view_model/home_view_models.dart';
import 'package:agapai/data/services/sessions_services.dart';
import 'package:agapai/data/services/categories_services.dart';
import 'package:agapai/domain/models/category_model.dart';

class CategoryViewModel extends ChangeNotifier {
  final String categoryId;
  final String categoryName;
  final SessionsService _sessionsService = SessionsService();
  final CategoriesService _categoriesService = CategoriesService();

  CategoryViewModel(this.categoryId, this.categoryName) {
    _loadCategoryData();
  }

  // Loading state
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // Category data
  List<RecentSessionItem> _allSessions = [];

  // Statistics
  int get totalSessions => _allSessions.length;
  String get formattedActiveLearners => _formatNumber(_getActiveLearners());
  double get averageRating => _calculateAverageRating();

  // Search and filtering
  String _searchQuery = '';
  String _sortOption = 'recent';

  String get searchQuery => _searchQuery;
  String get sortOption => _sortOption;

  // Category properties
  Color get categoryColor => _getCategoryColor();
  IconData get categoryIcon => _getCategoryIcon();

  List<RecentSessionItem> get filteredSessions {
    var sessions = List<RecentSessionItem>.from(_allSessions);

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      sessions = sessions.where((session) {
        return session.title
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()) ||
            (session.description
                    ?.toLowerCase()
                    .contains(_searchQuery.toLowerCase()) ??
                false);
      }).toList();
    }

    // Apply sorting
    switch (_sortOption) {
      case 'rating':
        sessions.sort((a, b) => b.sessionRating.compareTo(a.sessionRating));
        break;
      case 'duration':
        sessions.sort((a, b) => a.sessionLength.compareTo(b.sessionLength));
        break;
      case 'recent':
      default:
        sessions.sort((a, b) => b.dateCreated.compareTo(a.dateCreated));
        break;
    }

    return sessions;
  }

  Future<void> _loadCategoryData() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Load sessions for this category from Supabase
      final categoryIdInt = int.tryParse(categoryId) ?? 0;
      print(
          'CategoryViewModel: Loading sessions for category ID: $categoryIdInt');

      final sessions =
          await _sessionsService.getSessionsByCategory(categoryIdInt);
      print(
          'CategoryViewModel: Found ${sessions.length} sessions for category $categoryIdInt');

      // Convert SessionModel to RecentSessionItem
      _allSessions = [];
      for (final session in sessions) {
        try {
          print(
              'CategoryViewModel: Converting session: ${session.sessionName}');

          // Use the existing SessionUtils.convertToRecentSessionItem method for consistency
          final recentItem = await SessionUtils.convertToRecentSessionItem(
            session,
            isPublic: session.isPublic,
          );
          // Update the subject to match the category name
          final updatedItem = RecentSessionItem(
            id: recentItem.id,
            subject: categoryName, // Use the category name we already have
            title: recentItem.title,
            dateCreated: recentItem.dateCreated,
            sessionLength: recentItem.sessionLength,
            sessionRating: recentItem.sessionRating,
            description: recentItem.description,
            uploader: recentItem.uploader,
            listens: recentItem.listens,
            isPublic: recentItem.isPublic,
            userId: recentItem.userId,
          );
          _allSessions.add(updatedItem);
          print(
              'CategoryViewModel: Successfully converted session: ${session.sessionName}');
        } catch (e) {
          print(
              'CategoryViewModel: Error converting session ${session.sessionName}: $e');
        }
      }

      print(
          'CategoryViewModel: Total converted sessions: ${_allSessions.length}');

      // Try to get category details
      final categories = await _categoriesService.getAllCategories();
      final category = categories.firstWhere(
        (cat) => cat.categoryId == categoryIdInt,
        orElse: () => CategoryModel(
            categoryId: categoryIdInt, categoryName: categoryName),
      );
      // Update category name if found
      if (category.categoryId == categoryIdInt) {
        // Category found, we could use category.categoryName if needed
      }
    } catch (e) {
      print('Error loading category data: $e');
      _allSessions = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshData() async {
    await _loadCategoryData();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSortOption(String option) {
    _sortOption = option;
    notifyListeners();
  }

  // Helper methods
  int _getActiveLearners() {
    // Calculate unique listeners across all sessions
    final uniqueListeners = <String>{};
    for (final session in _allSessions) {
      uniqueListeners.add(session.uploader);
    }
    return _allSessions.fold(0, (sum, session) => sum + session.listens);
  }

  double _calculateAverageRating() {
    if (_allSessions.isEmpty) return 0.0;
    final totalRating =
        _allSessions.fold(0.0, (sum, session) => sum + session.sessionRating);
    return totalRating / _allSessions.length;
  }

  String _formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toString();
  }

  Color _getCategoryColor() {
    // Default colors based on category name
    switch (categoryName.toLowerCase()) {
      case 'chemistry':
        return const Color(0xFF4CAF50);
      case 'biology':
        return const Color(0xFF2196F3);
      case 'physics':
        return const Color(0xFFFF9800);
      case 'mathematics':
        return const Color(0xFF9C27B0);
      case 'english':
        return const Color(0xFFF44336);
      case 'history':
        return const Color(0xFF795548);
      case 'geography':
        return const Color(0xFF009688);
      case 'computer science':
        return const Color(0xFF607D8B);
      default:
        return const Color(0xFF6C63FF);
    }
  }

  IconData _getCategoryIcon() {
    // Default icons based on category name
    switch (categoryName.toLowerCase()) {
      case 'chemistry':
        return Icons.science;
      case 'biology':
        return Icons.biotech;
      case 'physics':
        return Icons.auto_awesome;
      case 'mathematics':
        return Icons.calculate;
      case 'english':
        return Icons.book;
      case 'history':
        return Icons.history_edu;
      case 'geography':
        return Icons.public;
      case 'computer science':
        return Icons.computer;
      default:
        return Icons.school;
    }
  }
}
