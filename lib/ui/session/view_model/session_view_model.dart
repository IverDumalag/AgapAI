import 'package:flutter/material.dart';
import 'package:agapai/domain/models/session_item_model.dart';

class SessionDisplay {
  final SessionItem item;
  final int sessionLength; 
  final double sessionRating; 
  final String uploader;
  SessionDisplay({
    required this.item, 
    required this.sessionLength, 
    required this.sessionRating,
    required this.uploader,
  });
}

class SessionsTabViewModel extends ChangeNotifier {
  static const List<String> _subjects = ['Chemistry', 'Biology', 'English', 'History', 'Technology', 'Laws', 'Physics'];
  
  static const List<String> _uploaders = [
    'Dr. Sarah Chen', 'Prof. Michael Rodriguez', 'Dr. Lisa Thompson', 'Prof. James Wilson', 
    'Ms. Amanda Davis', 'Dr. Robert Johnson', 'Prof. Marie Dubois', 'Dr. Vladimir Petrov',
    'Dr. Alex Park', 'Prof. Emma Zhang', 'Judge Patricia Moore', 'Attorney David Miller',
    'Dr. Jennifer Lee', 'Prof. Richard Kumar', 'Dr. Stephen Hawkins', 'Prof. Maria Santos',
    'Dr. Yuki Tanaka', 'Prof. Winston Churchill III', 'Dr. Catherine Smith', 'Dr. Margaret Foster'
  ];
  
  static const List<Map<String, dynamic>> _topicsBySubject = [
    // Chemistry
    {'title': 'Balancing Chemical Equations and Stoichiometric Calculations', 'subject': 'Chemistry'},
    {'title': 'Understanding Ionic vs Covalent Bonds in Molecular Structures', 'subject': 'Chemistry'},
    {'title': 'Periodic Table Trends and Elemental Properties Analysis', 'subject': 'Chemistry'},
    {'title': 'Acids and Bases: pH Scale and Chemical Reactions', 'subject': 'Chemistry'},
    
    // Biology
    {'title': 'Mitosis Stages and Cell Division Process in Organisms', 'subject': 'Biology'},
    {'title': 'DNA Structure and Genetic Information Storage Systems', 'subject': 'Biology'},
    {'title': 'Photosynthesis Process and Energy Conversion in Plants', 'subject': 'Biology'},
    {'title': 'Cell Organelles and Their Functions in Living Systems', 'subject': 'Biology'},
    
    // English
    {'title': 'Subject-Verb Agreement Rules and Grammar Applications', 'subject': 'English'},
    {'title': 'Figures of Speech and Literary Language Techniques', 'subject': 'English'},
    {'title': 'Essay Structure and Academic Writing Fundamentals', 'subject': 'English'},
    {'title': 'Literary Devices and Symbolic Meaning in Literature', 'subject': 'English'},
    
    // History
    {'title': 'French Revolution: Causes, Events and Historical Impact', 'subject': 'History'},
    {'title': 'Cold War Era: Global Politics and International Relations', 'subject': 'History'},
    {'title': 'World War II: Major Events and Global Consequences', 'subject': 'History'},
    {'title': 'Industrial Revolution and Social Economic Transformation', 'subject': 'History'},
    
    // Technology
    {'title': 'Introduction to Artificial Intelligence and Machine Learning', 'subject': 'Technology'},
    {'title': 'Internet of Things (IoT) and Connected Device Systems', 'subject': 'Technology'},
    {'title': 'Machine Learning Algorithms and Data Science Fundamentals', 'subject': 'Technology'},
    {'title': 'Cybersecurity Principles and Digital Protection Strategies', 'subject': 'Technology'},
    
    // Laws
    {'title': 'Constitutional Law Basics and Government Structure Principles', 'subject': 'Laws'},
    {'title': 'Contract Law Principles and Legal Agreement Formation', 'subject': 'Laws'},
    {'title': 'Criminal Law Overview and Justice System Procedures', 'subject': 'Laws'},
    {'title': 'Property Rights and Real Estate Legal Framework', 'subject': 'Laws'},
    
    // Physics
    {'title': 'Newton\'s Laws of Motion and Classical Mechanics Principles', 'subject': 'Physics'},
    {'title': 'Wave Properties and Electromagnetic Radiation Phenomena', 'subject': 'Physics'},
    {'title': 'Energy Conservation Laws and Thermodynamic Systems', 'subject': 'Physics'},
  ];

  late final List<SessionItem> _items = _generateSessionItems();
  
  List<SessionItem> _generateSessionItems() {
    final List<SessionItem> items = [];
    
    for (int i = 0; i < _topicsBySubject.length; i++) {
      final topic = _topicsBySubject[i];
      items.add(SessionItem(
        id: '$i',
        title: topic['title'],
        subtitle: topic['subject'],
        date: DateTime.now().subtract(Duration(days: i)),
      ));
    }
    
    return items;
  }

  late final List<SessionDisplay> _displays = List.generate(_items.length, (i) {
    final item = _items[i];
    
    final length = (8 + (i * 3) % 20) * 60;
    final ratingRaw = 0.55 + (i % 10) * 0.04;
    final rating = ratingRaw > 0.95 ? 0.95 : ratingRaw;
    
    return SessionDisplay(
      item: item, 
      sessionLength: length, 
      sessionRating: rating,
      uploader: _uploaders[i % _uploaders.length],
    );
  });

  String _query = '';
  String get query => _query;

  String? _activeSubject; 
  String? get activeSubject => _activeSubject;
  
  String? _selectedCategory; 
  String? get selectedCategory => _selectedCategory;

  List<SessionDisplay> get sessions {
  Iterable<SessionDisplay> list = _displays;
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
  
  void setSelectedCategory(String? category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    // Clear active subject when using category filter
    _activeSubject = null;
    notifyListeners();
  }

  List<String> get subjects => _subjects;
}
