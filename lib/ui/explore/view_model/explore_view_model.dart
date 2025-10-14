import 'package:flutter/material.dart';
import 'package:agapai/ui/home/view_model/home_view_models.dart';
import 'package:agapai/ui/core/mixins/safe_notifier_mixin.dart';

class ExploreViewModel extends ChangeNotifier with SafeNotifierMixin {
  final ExploreTabViewModel _exploreTabViewModel;

  ExploreViewModel(this._exploreTabViewModel);

  // Delegate to the main explore tab view model
  bool get isInitializing => _exploreTabViewModel.isInitializing;
  bool get sessionsLoading => _exploreTabViewModel.sessionsLoading;
  bool get categoriesLoading => _exploreTabViewModel.categoriesLoading;
  List<dynamic> get recommendedSessions =>
      _exploreTabViewModel.recommendedSessions;
  List<dynamic> get trendingSessions => _exploreTabViewModel.trendingSessions;
  List<dynamic> get categories => _exploreTabViewModel.categories;

  // Search functionality
  String get searchQuery => _exploreTabViewModel.searchQuery;
  List<dynamic> get searchResults => _exploreTabViewModel.searchResults;
  bool get searchLoading => _exploreTabViewModel.searchLoading;
  bool get isSearching => _exploreTabViewModel.isSearching;

  // Refresh data method
  Future<void> refreshData() async {
    await _exploreTabViewModel.initializeExploreData();
    safeNotify();
  }

  // Initialize data
  Future<void> initializeData() async {
    await _exploreTabViewModel.initializeExploreData();
    safeNotify();
  }

  // Search sessions
  Future<void> searchSessions(String query) async {
    await _exploreTabViewModel.searchSessions(query);
    safeNotify();
  }

  // Clear search
  void clearSearch() {
    _exploreTabViewModel.clearSearch();
    safeNotify();
  }

  @override
  void dispose() {
    markDisposed();
    super.dispose();
  }
}