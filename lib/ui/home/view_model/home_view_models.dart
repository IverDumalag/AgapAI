import 'package:agapai/data/services/auth_service.dart';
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

  RecentSessionItem({
    required this.id,
    required this.subject,
    required this.title,
    required this.dateCreated,
    required this.sessionLength,
    required this.sessionRating,
  });
}

class HomeTabViewModel extends ChangeNotifier {
  final AuthService _authService;
  HomeTabViewModel(this._authService);

  // User profile data
  String _username = '';
  String _firstName = '';
  String _lastName = '';
  String? _avatarUrl;
  int _streakDays = 0;
  int _points = 0;
  bool _isLoading = true;

  // Getters
  String get username => _username;
  String get firstName => _firstName;
  String get lastName => _lastName;
  String? get avatarUrl => _avatarUrl;
  int get streakDays => _streakDays;
  int get points => _points;
  bool get isLoading => _isLoading;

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
    } catch (e) {
      print('Error loading user profile: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Predefined colors for randomization
  static const List<Color> _cardColors = [
    Color(0xFFE3F2FD),
    Color(0xFFF3E5F5),
    Color(0xFFE8F5E8),
    Color(0xFFFFF3E0),
    Color(0xFFFCE4EC),
    Color(0xFFE0F2F1),
    Color(0xFFF1F8E9),
    Color(0xFFFFF8E1),
  ];

  // Helper method to create darker color
  Color _createDarkerColor(Color color) {
    return Color.fromRGBO(
      (color.red * 0.8).round(),
      (color.green * 0.8).round(),
      (color.blue * 0.8).round(),
      1.0,
    );
  }

  // Mock popular categories with colors
  late final List<CategoryItem> _categories = [
    CategoryItem(
      id: 'physics',
      subject: 'Physics',
      sessionCount: 12,
      cardColor: _cardColors[0],
      darkerColor: _createDarkerColor(_cardColors[0]),
    ),
    CategoryItem(
      id: 'math',
      subject: 'Mathematics',
      sessionCount: 8,
      cardColor: _cardColors[1],
      darkerColor: _createDarkerColor(_cardColors[1]),
    ),
    CategoryItem(
      id: 'chemistry',
      subject: 'Chemistry',
      sessionCount: 15,
      cardColor: _cardColors[2],
      darkerColor: _createDarkerColor(_cardColors[2]),
    ),
    CategoryItem(
      id: 'biology',
      subject: 'Biology',
      sessionCount: 10,
      cardColor: _cardColors[3],
      darkerColor: _createDarkerColor(_cardColors[3]),
    ),
    CategoryItem(
      id: 'english',
      subject: 'English',
      sessionCount: 6,
      cardColor: _cardColors[4],
      darkerColor: _createDarkerColor(_cardColors[4]),
    ),
    CategoryItem(
      id: 'history',
      subject: 'History',
      sessionCount: 9,
      cardColor: _cardColors[5],
      darkerColor: _createDarkerColor(_cardColors[5]),
    ),
  ];
  List<CategoryItem> get categories => _categories;

  List<RecentSessionItem> get recentSessions => _recentSessions;
  // Mock recent sessions
  final List<RecentSessionItem> _recentSessions = [
    RecentSessionItem(
      id: '1',
      subject: 'Physics',
      title: 'Newton\'s Law',
      dateCreated: DateTime(2025, 1, 25),
      sessionLength: 95,
      sessionRating: 0.85,
    ),
    RecentSessionItem(
      id: '2',
      subject: 'English',
      title: 'Grammar',
      dateCreated: DateTime(2025, 1, 25),
      sessionLength: 105,
      sessionRating: 0.92,
    ),
    RecentSessionItem(
      id: '3',
      subject: 'Mathematics',
      title: 'Calculus Basics',
      dateCreated: DateTime(2025, 1, 24),
      sessionLength: 75,
      sessionRating: 0.78,
    ),
    RecentSessionItem(
      id: '4',
      subject: 'Chemistry',
      title: 'Periodic Table',
      dateCreated: DateTime(2025, 1, 23),
      sessionLength: 65,
      sessionRating: 0.95,
    ),
    RecentSessionItem(
      id: '5',
      subject: 'Biology',
      title: 'Cell Structure',
      dateCreated: DateTime(2025, 1, 22),
      sessionLength: 85,
      sessionRating: 0.88,
    ),
    RecentSessionItem(
      id: '6',
      subject: 'History',
      title: 'World War II',
      dateCreated: DateTime(2025, 1, 21),
      sessionLength: 11,
      sessionRating: 0.90,
    ),
  ];

  // Example action updating points
  void addPoints(int value) {
    _points += value;
    notifyListeners();
  }
}

class ExploreTabViewModel extends ChangeNotifier {
  final List<String> _items = List.generate(12, (i) => 'Explore Item #$i');
  List<String> get items => _items;
}

class ProfileTabViewModel extends ChangeNotifier {
  final AuthService _authService;

  ProfileTabViewModel(this._authService);

  String _username = '';
  String _firstName = '';
  String _lastName = '';
  String? _avatarUrl;
  bool _isLoading = true;

  String get username => _username;
  String get firstName => _firstName;
  String get lastName => _lastName;
  String get fullName => '$_firstName $_lastName'.trim();
  String? get avatarUrl => _avatarUrl;
  bool get isLoading => _isLoading;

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
      }
    } catch (e) {
      print('Error loading user profile: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
