import 'package:shared_preferences/shared_preferences.dart';

/// Service for storing and retrieving pending deep link destinations.
/// 
/// When a user opens a deep link but is not authenticated, we store the
/// intended destination and redirect them to login. After successful login,
/// we redirect them to the stored destination.
/// 
/// Usage:
/// ```dart
/// // When user is not authenticated but tries to access a deep link
/// await PendingDeepLinkService.savePendingDeepLink('/session/51');
/// 
/// // After successful login
/// final pendingLink = await PendingDeepLinkService.getPendingDeepLink();
/// if (pendingLink != null) {
///   context.go(pendingLink);
///   await PendingDeepLinkService.clearPendingDeepLink();
/// }
/// ```
class PendingDeepLinkService {
  static const String _keyPendingDeepLink = 'pending_deep_link';

  /// Save a pending deep link route for post-login redirect.
  /// 
  /// Example: '/session/51'
  static Future<void> savePendingDeepLink(String route) async {
    try {
      print('[PendingDeepLinkService] Saving pending deep link: $route');
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyPendingDeepLink, route);
      print('[PendingDeepLinkService] Pending deep link saved successfully');
    } catch (e) {
      print('[PendingDeepLinkService] Error saving pending deep link: $e');
    }
  }

  /// Retrieve the stored pending deep link route.
  /// 
  /// Returns null if no pending link is stored.
  static Future<String?> getPendingDeepLink() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final route = prefs.getString(_keyPendingDeepLink);
      if (route != null) {
        print('[PendingDeepLinkService] Retrieved pending deep link: $route');
      } else {
        print('[PendingDeepLinkService] No pending deep link found');
      }
      return route;
    } catch (e) {
      print('[PendingDeepLinkService] Error retrieving pending deep link: $e');
      return null;
    }
  }

  /// Clear the stored pending deep link after it has been used.
  static Future<void> clearPendingDeepLink() async {
    try {
      print('[PendingDeepLinkService] Clearing pending deep link');
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyPendingDeepLink);
      print('[PendingDeepLinkService] Pending deep link cleared successfully');
    } catch (e) {
      print('[PendingDeepLinkService] Error clearing pending deep link: $e');
    }
  }

  /// Check if there is a pending deep link stored.
  static Future<bool> hasPendingDeepLink() async {
    final link = await getPendingDeepLink();
    return link != null && link.isNotEmpty;
  }
}
