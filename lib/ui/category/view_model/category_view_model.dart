import 'package:flutter/material.dart';
import 'package:agapai/ui/home/view_model/home_view_models.dart';

class CategoryViewModel extends ChangeNotifier {
  final String categoryId;
  final String categoryName;

  CategoryViewModel(this.categoryId, this.categoryName) {
    _loadCategoryData();
  }

  // Category properties
  Color get categoryColor => _getCategoryColor();
  IconData get categoryIcon => _getCategoryIcon();

  // Statistics
  int get totalSessions => _allSessions.length;
  String get formattedActiveLearners => _formatNumber(_activeLearners);
  double get averageRating => _calculateAverageRating();

  // Search and filtering
  String _searchQuery = '';
  String _sortOption = 'recent';

  String get searchQuery => _searchQuery;
  String get sortOption => _sortOption;

  // Sample data
  final int _activeLearners = 1200;
  List<RecentSessionItem> _allSessions = [];

  List<RecentSessionItem> get filteredSessions {
    var sessions = _allSessions.where((session) {
      return session.subject.toLowerCase() == categoryName.toLowerCase();
    }).toList();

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

  void _loadCategoryData() {
    // Load all sessions data
    _allSessions = [
      RecentSessionItem(
        id: '1',
        subject: 'Chemistry',
        title: 'Balancing Chemical Equations',
        dateCreated: DateTime(2025, 1, 25),
        sessionLength: 12 * 60,
        sessionRating: 0.85,
        uploader: 'Dr. Sarah Chen',
        userId: 'user_1',
        listens: 245,
        description:
            'You just make sure the number of atoms is equal on both sides. For H₂ + O₂ → H₂O, we need 2H₂ + O₂ → 2H₂O.',
      ),
      RecentSessionItem(
        id: '2',
        subject: 'Chemistry',
        title: 'Ionic vs Covalent Bonds',
        dateCreated: DateTime(2025, 1, 24),
        sessionLength: 13 * 60,
        sessionRating: 0.71,
        uploader: 'Prof. Michael Rodriguez',
        userId: 'user_2',
        listens: 189,
        description:
            'Ionic bonds happen when electrons transfer, like NaCl. Covalent is sharing, like H₂O.',
      ),
      RecentSessionItem(
        id: '3',
        subject: 'Chemistry',
        title: 'Periodic Table Trends',
        dateCreated: DateTime(2025, 1, 23),
        sessionLength: 15 * 60,
        sessionRating: 0.89,
        uploader: 'Dr. Emily Watson',
        userId: 'user_3',
        listens: 312,
        description:
            'Elements are arranged by atomic number. Properties like electronegativity increase across periods.',
      ),
      RecentSessionItem(
        id: '4',
        subject: 'Biology',
        title: 'Mitosis Stages',
        dateCreated: DateTime(2025, 1, 24),
        sessionLength: 15 * 60,
        sessionRating: 0.88,
        uploader: 'Prof. David Thompson',
        userId: 'user_4',
        listens: 278,
        description:
            'Mitosis has phases—prophase, metaphase, anaphase, telophase. It\'s how cells duplicate for growth.',
      ),
      RecentSessionItem(
        id: '5',
        subject: 'Biology',
        title: 'DNA Structure',
        dateCreated: DateTime(2025, 1, 23),
        sessionLength: 18 * 60,
        sessionRating: 0.92,
        uploader: 'Dr. Lisa Park',
        userId: 'user_5',
        listens: 456,
        description:
            'DNA is shaped like a twisted ladder. The steps are base pairs: A with T, and C with G.',
      ),
      RecentSessionItem(
        id: '6',
        subject: 'English',
        title: 'Subject-Verb Agreement',
        dateCreated: DateTime(2025, 1, 22),
        sessionLength: 10 * 60,
        sessionRating: 0.79,
        uploader: 'Prof. Jennifer Liu',
        userId: 'user_6',
        listens: 167,
        description:
            'The subject and verb must match in number. We say \'She runs\' not \'She run\'.',
      ),
      RecentSessionItem(
        id: '7',
        subject: 'English',
        title: 'Figures of Speech',
        dateCreated: DateTime(2025, 1, 21),
        sessionLength: 14 * 60,
        sessionRating: 0.83,
        uploader: 'Dr. Robert Kim',
        userId: 'user_7',
        listens: 203,
        description:
            'A simile compares using \'like\' or \'as\'—for example, \'as brave as a lion\'.',
      ),
      RecentSessionItem(
        id: '8',
        subject: 'History',
        title: 'French Revolution',
        dateCreated: DateTime(2025, 1, 20),
        sessionLength: 22 * 60,
        sessionRating: 0.86,
        uploader: 'Prof. Maria Gonzalez',
        userId: 'user_8',
        listens: 334,
        description:
            'The people overthrew the monarchy in 1789 because of inequality and high taxes.',
      ),
      RecentSessionItem(
        id: '9',
        subject: 'History',
        title: 'Cold War',
        dateCreated: DateTime(2025, 1, 19),
        sessionLength: 25 * 60,
        sessionRating: 0.89,
        uploader: 'Dr. James Wilson',
        userId: 'user_9',
        listens: 412,
        description:
            'The Cold War wasn\'t fought directly—it was about tension between the US and USSR with proxy wars and nuclear threats.',
      ),
      RecentSessionItem(
        id: '10',
        subject: 'Technology',
        title: 'Introduction to Artificial Intelligence',
        dateCreated: DateTime(2025, 1, 18),
        sessionLength: 18 * 60,
        sessionRating: 0.91,
        uploader: 'Prof. Alex Patel',
        userId: 'user_10',
        listens: 567,
        description:
            'AI is about teaching machines to learn from data. A simple example is how Netflix suggests shows you might like.',
      ),
      RecentSessionItem(
        id: '11',
        subject: 'Technology',
        title: 'The Internet of Things (IoT)',
        dateCreated: DateTime(2025, 1, 17),
        sessionLength: 16 * 60,
        sessionRating: 0.87,
        uploader: 'Dr. Kevin Zhang',
        userId: 'user_11',
        listens: 298,
        description:
            'IoT connects everyday devices—like smart bulbs and watches—so they can share data and work together.',
      ),
      RecentSessionItem(
        id: '12',
        subject: 'Laws',
        title: 'Constitutional Law Basics',
        dateCreated: DateTime(2025, 1, 16),
        sessionLength: 24 * 60,
        sessionRating: 0.88,
        uploader: 'Attorney Sarah Johnson',
        userId: 'user_12',
        listens: 387,
        description:
            'The Constitution is the supreme law that establishes government structure and protects fundamental rights.',
      ),
      RecentSessionItem(
        id: '13',
        subject: 'Laws',
        title: 'Contract Law Principles',
        dateCreated: DateTime(2025, 1, 15),
        sessionLength: 21 * 60,
        sessionRating: 0.85,
        uploader: 'Prof. Thomas Brown',
        userId: 'user_13',
        listens: 256,
        description:
            'A valid contract requires offer, acceptance, consideration, and legal capacity. Both parties must agree to terms.',
      ),
      RecentSessionItem(
          id: '14',
          subject: 'Chemistry',
          title: 'Acid-Base Reactions',
          dateCreated: DateTime(2025, 1, 14),
          sessionLength: 20 * 60,
          sessionRating: 0.84,
          uploader: 'Dr. Amanda Davis',
          userId: 'user_14',
          listens: 198,
          description:
              'Acid-base reactions involve the transfer of protons (H+) between reactants. They are fundamental to many chemical processes.')
    ];
  }

  Color _getCategoryColor() {
    switch (categoryName.toLowerCase()) {
      case 'chemistry':
        return const Color(0xFF4285F4);
      case 'biology':
        return const Color(0xFF4CAF50);
      case 'english':
        return const Color(0xFFFF6B35);
      case 'history':
        return const Color(0xFFE91E63);
      case 'technology':
        return const Color(0xFF00BCD4);
      case 'laws':
        return const Color(0xFF9C27B0);
      default:
        return const Color(0xFF4285F4);
    }
  }

  IconData _getCategoryIcon() {
    switch (categoryName.toLowerCase()) {
      case 'chemistry':
        return Icons.science;
      case 'biology':
        return Icons.biotech;
      case 'english':
        return Icons.menu_book;
      case 'history':
        return Icons.account_balance;
      case 'technology':
        return Icons.computer;
      case 'laws':
        return Icons.gavel;
      default:
        return Icons.science;
    }
  }

  String _formatNumber(int number) {
    if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toString();
  }

  double _calculateAverageRating() {
    final sessions = filteredSessions;
    if (sessions.isEmpty) return 0.0;

    final totalRating =
        sessions.fold(0.0, (sum, session) => sum + session.sessionRating);
    return (totalRating / sessions.length) * 5; // Convert to 5-star scale
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSortOption(String option) {
    _sortOption = option;
    notifyListeners();
  }
}
