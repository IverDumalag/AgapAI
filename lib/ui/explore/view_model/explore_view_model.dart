import 'package:flutter/material.dart';
import 'package:agapai/ui/home/view_model/home_view_models.dart';

class ExploreViewModel extends ChangeNotifier {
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
    notifyListeners();
  }

  // Initialize data
  Future<void> initializeData() async {
    await _exploreTabViewModel.initializeExploreData();
    notifyListeners();
  }

  // Search sessions
  Future<void> searchSessions(String query) async {
    await _exploreTabViewModel.searchSessions(query);
    notifyListeners();
  }

  // Clear search
  void clearSearch() {
    _exploreTabViewModel.clearSearch();
    notifyListeners();
  }
}
