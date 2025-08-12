import 'package:flutter/material.dart';

// Route paths
class AppRoutes {
	static const String login = '/';
	static const String register = '/register';
	static const String home = '/home';
	static const String verifyEmail = '/verify-email';
	static const String checkMail = '/check-mail';

	// Bottom navigation branches (roots of each tab)
	static const String homeTab = '/home/tab';
	static const String sessionsTab = '/sessions/tab';
	static const String exploreTab = '/explore/tab';
	static const String profileTab = '/profile/tab';
}

// Navigation keys
final rootNavigatorKey = GlobalKey<NavigatorState>();
final shellNavigatorHomeKey = GlobalKey<NavigatorState>(debugLabel: 'shellHome');
final shellNavigatorEventsKey = GlobalKey<NavigatorState>(debugLabel: 'shellEvents');
final shellNavigatorOrgsKey = GlobalKey<NavigatorState>(debugLabel: 'shellOrgs');
final shellNavigatorProfileKey = GlobalKey<NavigatorState>(debugLabel: 'shellProfile');

