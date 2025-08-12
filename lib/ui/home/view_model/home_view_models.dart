import 'package:flutter/foundation.dart';

class CategoryItem {
  final String id;
  final String name;
  final int iconCodePoint; // using material icon code point
  CategoryItem({required this.id, required this.name, required this.iconCodePoint});
}

class SessionItem {
  final String id;
  final String title;
  final String subtitle;
  final DateTime date;
  SessionItem({required this.id, required this.title, required this.subtitle, required this.date});
}

class HomeTabViewModel extends ChangeNotifier {
  // Mock state for header
  int _streakDays = 5;
  int _points = 1200;

  int get streakDays => _streakDays;
  int get points => _points;

  // Mock popular categories
  final List<CategoryItem> _categories = [
    CategoryItem(id: 'mind', name: 'Mindfulness', iconCodePoint: 0xe3f7), // self_improvement
    CategoryItem(id: 'focus', name: 'Focus', iconCodePoint: 0xe1b9), // bolt
    CategoryItem(id: 'sleep', name: 'Sleep', iconCodePoint: 0xe38d), // bedtime
    CategoryItem(id: 'stress', name: 'Stress', iconCodePoint: 0xe8b2), // favorite
  ];
  List<CategoryItem> get categories => _categories;

  // Mock recent sessions
  final List<SessionItem> _recentSessions = List.generate(
    6,
    (i) => SessionItem(
      id: 's$i',
      title: 'Session ${i + 1}',
      subtitle: i.isEven ? 'Guided • 10 min' : 'Breathing • 5 min',
      date: DateTime.now().subtract(Duration(days: i)),
    ),
  );
  List<SessionItem> get recentSessions => _recentSessions;

  // Example action updating points
  void addPoints(int value) {
    _points += value;
    notifyListeners();
  }
}

class SessionsTabViewModel extends ChangeNotifier {
  final List<String> _sessions = List.generate(20, (i) => 'Session #$i');
  List<String> get sessions => _sessions;
}

class ExploreTabViewModel extends ChangeNotifier {
  final List<String> _items = List.generate(12, (i) => 'Explore Item #$i');
  List<String> get items => _items;
}

class ProfileTabViewModel extends ChangeNotifier {
  final String _username = 'Jane Doe';
  String get username => _username;
}
