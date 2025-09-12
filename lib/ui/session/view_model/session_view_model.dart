import 'package:flutter/material.dart';
import 'package:agapai/domain/models/session_item_model.dart';

class SessionDisplay {
  final SessionItem item;
  final int sessionLength; // seconds
  final double sessionRating; // 0..1
  final String? description;
  SessionDisplay({
    required this.item, 
    required this.sessionLength, 
    required this.sessionRating,
    this.description,
  });
}

class SessionsTabViewModel extends ChangeNotifier {
  static const List<String> _subjects = ['Chemistry', 'Biology', 'English', 'History', 'Technology', 'Laws', 'Physics'];
  
  static const Map<String, List<Map<String, dynamic>>> _topicsBySubject = {
    'Chemistry': [
      {
        'title': 'Balancing Chemical Equations',
        'description': 'You just make sure the number of atoms is equal on both sides. For H₂ + O₂ → H₂O, we need 2H₂ + O₂ → 2H₂O.'
      },
      {
        'title': 'Ionic vs Covalent Bonds',
        'description': 'Ionic bonds happen when electrons transfer, like NaCl. Covalent is sharing, like H₂O.'
      },
      {
        'title': 'Periodic Table Trends',
        'description': 'Elements are arranged by atomic number. Properties like electronegativity increase across periods.'
      },
      {
        'title': 'Acids and Bases',
        'description': 'Acids donate protons (H+) while bases accept them. pH measures acidity from 0-14.'
      },
    ],
    'Biology': [
      {
        'title': 'Mitosis Stages',
        'description': 'Mitosis has phases—prophase, metaphase, anaphase, telophase. It\'s how cells duplicate for growth.'
      },
      {
        'title': 'DNA Structure',
        'description': 'DNA is shaped like a twisted ladder. The steps are base pairs: A with T, and C with G.'
      },
      {
        'title': 'Photosynthesis Process',
        'description': 'Plants use sunlight, CO₂, and water to make glucose and oxygen. The equation is 6CO₂ + 6H₂O → C₆H₁₂O₆ + 6O₂.'
      },
      {
        'title': 'Cell Organelles',
        'description': 'Mitochondria produce energy, nucleus controls the cell, and ribosomes make proteins.'
      },
    ],
    'English': [
      {
        'title': 'Subject-Verb Agreement',
        'description': 'The subject and verb must match in number. We say \'She runs\' not \'She run\'.'
      },
      {
        'title': 'Figures of Speech',
        'description': 'A simile compares using \'like\' or \'as\'—for example, \'as brave as a lion\'.'
      },
      {
        'title': 'Essay Structure',
        'description': 'Start with introduction, develop ideas in body paragraphs, then conclude with summary.'
      },
      {
        'title': 'Literary Devices',
        'description': 'Metaphors, symbolism, and irony help authors convey deeper meanings in their writing.'
      },
    ],
    'History': [
      {
        'title': 'French Revolution',
        'description': 'The people overthrew the monarchy in 1789 because of inequality and high taxes.'
      },
      {
        'title': 'Cold War',
        'description': 'The Cold War wasn\'t fought directly—it was about tension between the US and USSR with proxy wars and nuclear threats.'
      },
      {
        'title': 'World War II',
        'description': 'Global conflict from 1939-1945 involving major world powers and resulting in significant changes.'
      },
      {
        'title': 'Industrial Revolution',
        'description': 'The shift from manual labor to machine production changed society and economy in the 18th-19th centuries.'
      },
    ],
    'Technology': [
      {
        'title': 'Introduction to Artificial Intelligence',
        'description': 'AI is about teaching machines to learn from data. A simple example is how Netflix suggests shows you might like.'
      },
      {
        'title': 'The Internet of Things (IoT)',
        'description': 'IoT connects everyday devices—like smart bulbs and watches—so they can share data and work together.'
      },
      {
        'title': 'Machine Learning Basics',
        'description': 'Algorithms that learn patterns from data to make predictions or decisions without explicit programming.'
      },
      {
        'title': 'Cybersecurity Fundamentals',
        'description': 'Protecting digital systems from threats using encryption, firewalls, and security protocols.'
      },
    ],
    'Laws': [
      {
        'title': 'Constitutional Law Basics',
        'description': 'The Constitution is the supreme law that establishes government structure and protects fundamental rights.'
      },
      {
        'title': 'Contract Law Principles',
        'description': 'A valid contract requires offer, acceptance, consideration, and legal capacity. Both parties must agree to terms.'
      },
      {
        'title': 'Criminal Law Overview',
        'description': 'Criminal law defines crimes and punishments. The prosecution must prove guilt beyond reasonable doubt.'
      },
      {
        'title': 'Property Rights',
        'description': 'Property law governs ownership, use, and transfer of real estate and personal property rights.'
      },
    ],
    'Physics': [
      {
        'title': 'Newton\'s Laws of Motion',
        'description': 'An object at rest stays at rest unless acted upon by force. F = ma relates force, mass, and acceleration.'
      },
      {
        'title': 'Wave Properties',
        'description': 'Waves have frequency, wavelength, and amplitude. Sound and light are examples of different wave types.'
      },
      {
        'title': 'Energy Conservation',
        'description': 'Energy cannot be created or destroyed, only converted between kinetic and potential forms.'
      },
    ],
  };

  // Base list from domain model with better topics
  late final List<SessionItem> _items = _generateSessionItems();
  
  List<SessionItem> _generateSessionItems() {
    final List<SessionItem> items = [];
    int id = 0;
    
    for (final subject in _subjects) {
      final topics = _topicsBySubject[subject] ?? [];
      for (int i = 0; i < topics.length; i++) {
        items.add(SessionItem(
          id: '$id',
          title: topics[i]['title'],
          subtitle: subject,
          date: DateTime.now().subtract(Duration(days: id)),
        ));
        id++;
      }
    }
    
    return items;
  }

  // Precomputed display list (stable identities to avoid excessive rebuild churn)
  late final List<SessionDisplay> _displays = List.generate(_items.length, (i) {
    final item = _items[i];
    final subject = item.subtitle;
    final topics = _topicsBySubject[subject] ?? [];
    final topicIndex = topics.indexWhere((t) => t['title'] == item.title);
    final description = topicIndex >= 0 ? topics[topicIndex]['description'] : null;
    
    final length = (8 + (i * 3) % 20) * 60; // 8-28 minutes in seconds
    final ratingRaw = 0.55 + (i % 10) * 0.04;
    final rating = ratingRaw > 0.95 ? 0.95 : ratingRaw;
    
    return SessionDisplay(
      item: item, 
      sessionLength: length, 
      sessionRating: rating,
      description: description,
    );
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
