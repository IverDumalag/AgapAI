import 'package:flutter/material.dart';

// Route paths
class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String landing = '/landing';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  // Password reset flow
  static const String resetPasswordCode = '/reset-password-code';
  static const String resetPasswordNew = '/reset-password-new';
  static const String resetPasswordSuccess = '/reset-password-success';
  static const String home = '/home';
  static const String verifyEmail = '/verify-email';
  static const String checkMail = '/check-mail';

  // Notifications
  static const String notifications = '/notifications';

  // Bottom navigation branches (roots of each tab)
  static const String homeTab = '/home/tab';
  static const String sessionsTab = '/sessions/tab';
  static const String exploreTab = '/explore/tab';
  static const String leaderboardTab = '/leaderboard/tab';
  static const String profileTab = '/profile/tab';

  // Activity Log
  static const String activityLog = '/activity-log';

  // Scan
  static const String scan = '/scan';

  // Session detail
  static const String sessionDetail = '/session/:id';

  // Session Management CRUD
  static const String sessionManagement = '/session-management';
  static const String sessionCreate = '/session-management/create';
  static const String sessionEdit = '/session-management/edit/:id';

  // Category detail
  static const String categoryDetail = '/category/:categoryName';

  // Explain (Test My Understanding)
  static const String explain = '/explain';

  // Legal
  static const String terms = '/legal/terms';
  static const String privacy = '/legal/privacy';

  // Creator public profile
  static const String creatorProfile = '/creator/:userId';
}

// Navigation keys
final rootNavigatorKey = GlobalKey<NavigatorState>();
final shellNavigatorHomeKey =
    GlobalKey<NavigatorState>(debugLabel: 'shellHome');
final shellNavigatorEventsKey =
    GlobalKey<NavigatorState>(debugLabel: 'shellEvents');
final shellNavigatorOrgsKey =
    GlobalKey<NavigatorState>(debugLabel: 'shellOrgs');
final shellNavigatorLeaderboardKey =
    GlobalKey<NavigatorState>(debugLabel: 'shellLeaderboard');
final shellNavigatorProfileKey =
    GlobalKey<NavigatorState>(debugLabel: 'shellProfile');
