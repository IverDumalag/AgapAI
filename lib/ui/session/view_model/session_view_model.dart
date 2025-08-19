import 'package:flutter/material.dart';
import 'package:agapai/domain/models/session_item_model.dart';

class SessionDisplay {
  final SessionItem item;
  final int sessionLength; // seconds
  final double sessionRating; // 0..1
  SessionDisplay({required this.item, required this.sessionLength, required this.sessionRating});
}

class SessionsTabViewModel extends ChangeNotifier {
  static const List<String> _subjects = ['Physics', 'Math', 'English', 'Chemistry', 'Biology', 'History'];

  // Base list from domain model
  final List<SessionItem> _items = List.generate(25, (i) => SessionItem(
        id: '$i',
        title: 'Study Topic #$i',
        subtitle: _subjects[i % _subjects.length],
        date: DateTime.now().subtract(Duration(days: i)),
      ));

  // Precomputed display list (stable identities to avoid excessive rebuild churn)
  late final List<SessionDisplay> _displays = List.generate(_items.length, (i) {
    final length = 50 + (i * 7) % 180; // seconds
    final ratingRaw = 0.55 + (i % 10) * 0.04;
    final rating = ratingRaw > 0.95 ? 0.95 : ratingRaw;
    return SessionDisplay(item: _items[i], sessionLength: length, sessionRating: rating);
  });

  String _query = '';
  String get query => _query;

  String? _activeSubject; // subtitle acts as subject
  String? get activeSubject => _activeSubject;

  List<SessionDisplay> get sessions {
  Iterable<SessionDisplay> list = _displays;
    if (_activeSubject != null) {
      list = list.where((s) => s.item.subtitle == _activeSubject);
    }
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      list = list.where((s) =>
          s.item.title.toLowerCase().contains(q) ||
          s.item.subtitle.toLowerCase().contains(q));
    }
    return list.toList();
  }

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

  List<String> get subjects => _subjects;
}
