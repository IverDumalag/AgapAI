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
  final String? description;
  final String uploader;

  RecentSessionItem({
    required this.id,
    required this.subject,
    required this.title,
    required this.dateCreated,
    required this.sessionLength,
    required this.sessionRating,
    this.description,
    required this.uploader,
  });
}

class NotificationItem {
  final String id;
  final String title;
  final String message;
  final DateTime timestamp;
  final bool isRead;
  final NotificationType type;
  final String? actionUrl;

  NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    required this.isRead,
    required this.type,
    this.actionUrl,
  });
}

enum NotificationType {
  achievement,
  sessionComplete,
  reminder,
  update,
  social,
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

  // Notification data
  late final List<NotificationItem> _notifications = [
    // New notifications (recent)
    NotificationItem(
      id: '1',
      title: 'Congratulations!',
      message: 'You completed the Physics session "Newton\'s Laws" with 95% accuracy!',
      timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
      isRead: false,
      type: NotificationType.achievement,
    ),
    NotificationItem(
      id: '2',
      title: 'New Session Available',
      message: 'A new Chemistry session "Chemical Bonds" has been added to your favorites.',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      isRead: false,
      type: NotificationType.update,
    ),
    // Earlier notifications
    NotificationItem(
      id: '3',
      title: 'Weekly Goal Achieved',
      message: 'Great job! You\'ve completed 5 sessions this week.',
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
      isRead: true,
      type: NotificationType.achievement,
    ),
    NotificationItem(
      id: '4',
      title: 'Session Completed',
      message: 'You finished "Organic Chemistry Basics" with 88% accuracy.',
      timestamp: DateTime.now().subtract(const Duration(days: 3)),
      isRead: true,
      type: NotificationType.sessionComplete,
    ),
    NotificationItem(
      id: '5',
      title: 'Reminder',
      message: 'Don\'t forget to complete your daily learning session!',
      timestamp: DateTime.now().subtract(const Duration(days: 4)),
      isRead: true,
      type: NotificationType.reminder,
    ),
  ];

  // Getters
  String get username => _username;
  String get firstName => _firstName;
  String get lastName => _lastName;
  String? get avatarUrl => _avatarUrl;
  int get streakDays => _streakDays;
  int get points => _points;
  bool get isLoading => _isLoading;
  
  List<NotificationItem> get notifications => _notifications;
  List<NotificationItem> get newNotifications => _notifications.where((n) => !n.isRead).toList();
  List<NotificationItem> get earlierNotifications => _notifications.where((n) => n.isRead).toList();
  int get unreadNotificationCount => _notifications.where((n) => !n.isRead).length;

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
      id: 'chemistry',
      subject: 'Chemistry',
      sessionCount: 15,
      cardColor: _cardColors[0],
      darkerColor: _createDarkerColor(_cardColors[0]),
    ),
    CategoryItem(
      id: 'biology',
      subject: 'Biology',
      sessionCount: 12,
      cardColor: _cardColors[1],
      darkerColor: _createDarkerColor(_cardColors[1]),
    ),
    CategoryItem(
      id: 'english',
      subject: 'English',
      sessionCount: 8,
      cardColor: _cardColors[2],
      darkerColor: _createDarkerColor(_cardColors[2]),
    ),
    CategoryItem(
      id: 'history',
      subject: 'History',
      sessionCount: 10,
      cardColor: _cardColors[3],
      darkerColor: _createDarkerColor(_cardColors[3]),
    ),
    CategoryItem(
      id: 'technology',
      subject: 'Technology',
      sessionCount: 7,
      cardColor: _cardColors[4],
      darkerColor: _createDarkerColor(_cardColors[4]),
    ),
    CategoryItem(
      id: 'laws',
      subject: 'Laws',
      sessionCount: 11,
      cardColor: _cardColors[5],
      darkerColor: _createDarkerColor(_cardColors[5]),
    ),
  ];
  List<CategoryItem> get categories => _categories;

  List<RecentSessionItem> get recentSessions => _recentSessions.take(3).toList();
  // Mock recent sessions
  final List<RecentSessionItem> _recentSessions = [
    RecentSessionItem(
      id: '1',
      subject: 'Chemistry',
      title: 'Balancing Chemical Equations',
      dateCreated: DateTime(2025, 1, 25),
      sessionLength: 12 * 60, // 12 minutes
      sessionRating: 0.85,
      description: 'You just make sure the number of atoms is equal on both sides. For H₂ + O₂ → H₂O, we need 2H₂ + O₂ → 2H₂O.',
      uploader: 'Dr. Sarah Chen',
    ),
    RecentSessionItem(
      id: '2',
      subject: 'Chemistry',
      title: 'Ionic vs Covalent Bonds',
      dateCreated: DateTime(2025, 1, 25),
      sessionLength: 13 * 60, // 13 minutes
      sessionRating: 0.71,
      description: 'Ionic bonds happen when electrons transfer, like NaCl. Covalent is sharing, like H₂O.',
      uploader: 'Prof. Michael Rodriguez',
    ),
    RecentSessionItem(
      id: '3',
      subject: 'Biology',
      title: 'Mitosis Stages',
      dateCreated: DateTime(2025, 1, 24),
      sessionLength: 15 * 60, // 15 minutes
      sessionRating: 0.88,
      description: 'Mitosis has phases—prophase, metaphase, anaphase, telophase. It\'s how cells duplicate for growth.',
      uploader: 'Dr. Lisa Thompson',
    ),
    RecentSessionItem(
      id: '4',
      subject: 'Biology',
      title: 'DNA Structure',
      dateCreated: DateTime(2025, 1, 23),
      sessionLength: 18 * 60, // 18 minutes
      sessionRating: 0.92,
      description: 'DNA is shaped like a twisted ladder. The steps are base pairs: A with T, and C with G.',
      uploader: 'Prof. James Wilson',
    ),
    RecentSessionItem(
      id: '5',
      subject: 'English',
      title: 'Subject-Verb Agreement',
      dateCreated: DateTime(2025, 1, 22),
      sessionLength: 10 * 60, // 10 minutes
      sessionRating: 0.79,
      description: 'The subject and verb must match in number. We say \'She runs\' not \'She run\'.',
      uploader: 'Ms. Amanda Davis',
    ),
    RecentSessionItem(
      id: '6',
      subject: 'English',
      title: 'Figures of Speech',
      dateCreated: DateTime(2025, 1, 21),
      sessionLength: 14 * 60, // 14 minutes
      sessionRating: 0.83,
      description: 'A simile compares using \'like\' or \'as\'—for example, \'as brave as a lion\'.',
      uploader: 'Dr. Robert Johnson',
    ),
    RecentSessionItem(
      id: '7',
      subject: 'History',
      title: 'French Revolution',
      dateCreated: DateTime(2025, 1, 20),
      sessionLength: 22 * 60, // 22 minutes
      sessionRating: 0.86,
      description: 'The people overthrew the monarchy in 1789 because of inequality and high taxes.',
      uploader: 'Prof. Marie Dubois',
    ),
    RecentSessionItem(
      id: '8',
      subject: 'History',
      title: 'Cold War',
      dateCreated: DateTime(2025, 1, 19),
      sessionLength: 25 * 60, // 25 minutes
      sessionRating: 0.89,
      description: 'The Cold War wasn\'t fought directly—it was about tension between the US and USSR with proxy wars and nuclear threats.',
      uploader: 'Dr. Vladimir Petrov',
    ),
    RecentSessionItem(
      id: '9',
      subject: 'Technology',
      title: 'Introduction to Artificial Intelligence',
      dateCreated: DateTime(2025, 1, 18),
      sessionLength: 18 * 60, // 18 minutes
      sessionRating: 0.91,
      description: 'AI is about teaching machines to learn from data. A simple example is how Netflix suggests shows you might like.',
      uploader: 'Dr. Alex Park',
    ),
    RecentSessionItem(
      id: '10',
      subject: 'Technology',
      title: 'The Internet of Things (IoT)',
      dateCreated: DateTime(2025, 1, 17),
      sessionLength: 16 * 60, // 16 minutes
      sessionRating: 0.87,
      description: 'IoT connects everyday devices—like smart bulbs and watches—so they can share data and work together.',
      uploader: 'Prof. Emma Zhang',
    ),
    RecentSessionItem(
      id: '11',
      subject: 'Laws',
      title: 'Constitutional Law Basics',
      dateCreated: DateTime(2025, 1, 16),
      sessionLength: 24 * 60, // 24 minutes
      sessionRating: 0.88,
      description: 'The Constitution is the supreme law that establishes government structure and protects fundamental rights.',
      uploader: 'Judge Patricia Moore',
    ),
    RecentSessionItem(
      id: '12',
      subject: 'Laws',
      title: 'Contract Law Principles',
      dateCreated: DateTime(2025, 1, 15),
      sessionLength: 21 * 60, // 21 minutes
      sessionRating: 0.85,
      description: 'A valid contract requires offer, acceptance, consideration, and legal capacity. Both parties must agree to terms.',
      uploader: 'Attorney David Miller',
    ),
  ];

  // Example action updating points
  void addPoints(int value) {
    _points += value;
    notifyListeners();
  }

  // Notification methods
  void markAllNotificationsAsRead() {
    for (var notification in _notifications) {
      if (!notification.isRead) {
        final updatedNotification = NotificationItem(
          id: notification.id,
          title: notification.title,
          message: notification.message,
          timestamp: notification.timestamp,
          isRead: true,
          type: notification.type,
          actionUrl: notification.actionUrl,
        );
        final index = _notifications.indexWhere((n) => n.id == notification.id);
        if (index != -1) {
          _notifications[index] = updatedNotification;
        }
      }
    }
    notifyListeners();
  }

  void markNotificationAsRead(String notificationId) {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1 && !_notifications[index].isRead) {
      final notification = _notifications[index];
      _notifications[index] = NotificationItem(
        id: notification.id,
        title: notification.title,
        message: notification.message,
        timestamp: notification.timestamp,
        isRead: true,
        type: notification.type,
        actionUrl: notification.actionUrl,
      );
      notifyListeners();
    }
  }
}

class ExploreTabViewModel extends ChangeNotifier {
  // Recommended sessions (curated for the user)
  final List<RecentSessionItem> _recommendedSessions = [
    RecentSessionItem(
      id: 'rec_1',
      subject: 'Chemistry',
      title: 'Organic Chemistry Reactions',
      dateCreated: DateTime.now().subtract(const Duration(days: 2)),
      sessionLength: 18 * 60, // 18 minutes
      sessionRating: 0.89,
      uploader: 'Dr. Jennifer Lee',
    ),
    RecentSessionItem(
      id: 'rec_2',
      subject: 'Mathematics',
      title: 'Calculus: Derivatives and Applications',
      dateCreated: DateTime.now().subtract(const Duration(days: 1)),
      sessionLength: 22 * 60, // 22 minutes
      sessionRating: 0.92,
      uploader: 'Prof. Richard Kumar',
    ),
    RecentSessionItem(
      id: 'rec_3',
      subject: 'Physics',
      title: 'Quantum Mechanics Fundamentals',
      dateCreated: DateTime.now().subtract(const Duration(days: 3)),
      sessionLength: 25 * 60, // 25 minutes
      sessionRating: 0.85,
      uploader: 'Dr. Stephen Hawkins',
    ),
    RecentSessionItem(
      id: 'rec_4',
      subject: 'Biology',
      title: 'Genetics and Heredity',
      dateCreated: DateTime.now().subtract(const Duration(days: 4)),
      sessionLength: 20 * 60, // 20 minutes
      sessionRating: 0.94,
      uploader: 'Prof. Maria Santos',
    ),
  ];

  // Trending sessions (popular across all users)
  final List<RecentSessionItem> _trendingSessions = [
    RecentSessionItem(
      id: 'trend_1',
      subject: 'Technology',
      title: 'Introduction to Machine Learning',
      dateCreated: DateTime.now().subtract(const Duration(hours: 6)),
      sessionLength: 28 * 60, // 28 minutes
      sessionRating: 0.96,
      uploader: 'Dr. Yuki Tanaka',
    ),
    RecentSessionItem(
      id: 'trend_2',
      subject: 'History',
      title: 'World War II: Key Events',
      dateCreated: DateTime.now().subtract(const Duration(days: 1)),
      sessionLength: 24 * 60, // 24 minutes
      sessionRating: 0.91,
      uploader: 'Prof. Winston Churchill III',
    ),
    RecentSessionItem(
      id: 'trend_3',
      subject: 'Economics',
      title: 'Supply and Demand Principles',
      dateCreated: DateTime.now().subtract(const Duration(days: 2)),
      sessionLength: 19 * 60, // 19 minutes
      sessionRating: 0.87,
      uploader: 'Dr. Catherine Smith',
    ),
    RecentSessionItem(
      id: 'trend_4',
      subject: 'Literature',
      title: 'Shakespeare: Romeo and Juliet Analysis',
      dateCreated: DateTime.now().subtract(const Duration(days: 3)),
      sessionLength: 26 * 60, // 26 minutes
      sessionRating: 0.93,
      uploader: 'Dr. Margaret Foster',
    ),
  ];

  // Categories (same as home screen)
  final List<CategoryData> _categories = [
    CategoryData('Chemistry', Icons.science, Colors.orange, 15),
    CategoryData('Biology', Icons.biotech, Colors.green, 12),
    CategoryData('English', Icons.menu_book, Colors.blue, 8),
    CategoryData('History', Icons.history_edu, Colors.brown, 10),
    CategoryData('Technology', Icons.computer, Colors.purple, 7),
    CategoryData('Laws', Icons.gavel, Colors.red, 11),
  ];

  List<RecentSessionItem> get recommendedSessions => _recommendedSessions;
  List<RecentSessionItem> get trendingSessions => _trendingSessions;
  List<CategoryData> get categories => _categories;
}

class CategoryData {
  final String name;
  final IconData icon;
  final Color color;
  final int sessionCount;

  CategoryData(this.name, this.icon, this.color, this.sessionCount);
}

class ProfileTabViewModel extends ChangeNotifier {
  final AuthService _authService;

  ProfileTabViewModel(this._authService);

  String _username = '';
  String _firstName = 'Samantha';
  String _lastName = 'Madrunio';
  String? _avatarUrl;
  bool _isLoading = true;

  // Statistics data
  int _totalSessions = 42;
  int _totalPlays = 156;
  int _avgAccuracy = 87;
  DateTime _joinDate = DateTime(2023, 9, 15);
  int _recentSessions = 8;
  String _mostActiveCategory = 'Physics';
  int _categorySessionCount = 15;
  int _bestAccuracyScore = 95;
  String _bestAccuracySubject = 'Mathematics';
  String _topPlayedSession = 'Newton\'s Laws R...';
  int _topSessionPlays = 24;
  int _savedCategories = 6;
  int _accuracyTrend = 5;

  String get username => _username;
  String get firstName => _firstName;
  String get lastName => _lastName;
  String get fullName => '$_firstName $_lastName'.trim();
  String? get avatarUrl => _avatarUrl;
  bool get isLoading => _isLoading;

  // Statistics getters
  int get totalSessions => _totalSessions;
  int get totalPlays => _totalPlays;
  int get avgAccuracy => _avgAccuracy;
  DateTime get joinDate => _joinDate;
  int get recentSessions => _recentSessions;
  String get mostActiveCategory => _mostActiveCategory;
  int get categorySessionCount => _categorySessionCount;
  int get bestAccuracyScore => _bestAccuracyScore;
  String get bestAccuracySubject => _bestAccuracySubject;
  String get topPlayedSession => _topPlayedSession;
  int get topSessionPlays => _topSessionPlays;
  int get savedCategories => _savedCategories;
  int get accuracyTrend => _accuracyTrend;

  String get joinDateFormatted {
    const months = ['January', 'February', 'March', 'April', 'May', 'June',
                   'July', 'August', 'September', 'October', 'November', 'December'];
    return 'Joined since ${months[_joinDate.month - 1]} ${_joinDate.day}, ${_joinDate.year}';
  }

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

  Future<bool> logout() async {
    try {
      await _authService.logOut();
      return true;
    } catch (e) {
      print('Error during logout: $e');
      return false;
    }
  }
}
