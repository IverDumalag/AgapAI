import 'package:flutter/material.dart';
import 'package:app_links/app_links.dart';
import 'package:go_router/go_router.dart';
import 'dart:async';
import 'package:agapai/services/share_link_service.dart';

/// Handles incoming deep links for the AgapAI app.
/// 
/// Supports two types of deep links:
/// 1. Custom URL scheme: agapai://session/{encryptedSessionId}
/// 2. HTTPS app links: https://your-worker-url.workers.dev?id={encryptedSessionId}
/// 
/// Session IDs are encrypted for security/privacy. The handler decrypts them
/// before navigating to the session.
/// 
/// Usage:
/// ```dart
/// final handler = DeepLinkHandler();
/// handler.initialize(context);
/// ```
class DeepLinkHandler {
  final AppLinks _appLinks = AppLinks();
  final ShareLinkService _shareLinkService = ShareLinkService();
  StreamSubscription<Uri>? _linkSubscription;

  /// Initialize the deep link handler.
  /// Call this in your app's main.dart after the first frame is rendered.
  void initialize(BuildContext context) {
    // Handle links that opened the app (cold start)
    _handleInitialLink(context);

    // Handle links while app is running (warm start)
    _linkSubscription = _appLinks.uriLinkStream.listen(
      (Uri uri) => _handleDeepLink(context, uri),
      onError: (err) {
        debugPrint('Deep link error: $err');
      },
    );
  }

  /// Handle the initial link that opened the app
  Future<void> _handleInitialLink(BuildContext context) async {
    try {
      final uri = await _appLinks.getInitialLink();
      if (uri != null) {
        debugPrint('Initial deep link found: $uri');
        // Add a delay to ensure the app is fully initialized and router is ready
        await Future.delayed(const Duration(milliseconds: 800));
        if (context.mounted) {
          _handleDeepLink(context, uri);
        }
      }
    } catch (e) {
      debugPrint('Failed to get initial link: $e');
    }
  }

  /// Handle a deep link URI and navigate to the appropriate screen
  void _handleDeepLink(BuildContext context, Uri uri) {
    debugPrint('Deep link received: $uri');
    debugPrint('Scheme: ${uri.scheme}, Host: ${uri.host}, Path: ${uri.path}');
    debugPrint('Path segments: ${uri.pathSegments}');
    debugPrint('Query parameters: ${uri.queryParameters}');

    String? encryptedSessionId;

    // Handle custom scheme: agapai://session/{encryptedSessionId}
    if (uri.scheme == 'agapai') {
      // For agapai://session/abc123, the host is "session" and path segments contain ["abc123"]
      if (uri.host == 'session' && uri.pathSegments.isNotEmpty) {
        encryptedSessionId = uri.pathSegments.first;
        debugPrint('[DeepLinkHandler] Parsed encrypted sessionId from custom scheme: $encryptedSessionId');
      } 
      // For agapai://session (no slash), the sessionId might be in the host
      else if (uri.host.isNotEmpty && uri.pathSegments.isEmpty) {
        // This shouldn't happen with our format, but handle it anyway
        encryptedSessionId = uri.host.replaceAll('session', '').replaceAll('/', '');
        if (encryptedSessionId.isEmpty) encryptedSessionId = null;
        debugPrint('[DeepLinkHandler] Parsed encrypted sessionId from custom scheme (host): $encryptedSessionId');
      }
    }
    // Handle HTTPS app links: https://your-worker-url.workers.dev?id={encryptedSessionId}
    else if (uri.scheme == 'https' || uri.scheme == 'http') {
      encryptedSessionId = uri.queryParameters['id'];
      debugPrint('[DeepLinkHandler] Parsed encrypted sessionId from HTTPS: $encryptedSessionId');
    }

    if (encryptedSessionId != null && encryptedSessionId.isNotEmpty) {
      // Decrypt the session ID
      final sessionId = _shareLinkService.decryptSessionId(encryptedSessionId);
      
      if (sessionId == null) {
        // Decryption failed - invalid or tampered link
        debugPrint('[DeepLinkHandler] Failed to decrypt session ID: $encryptedSessionId');
        debugPrint('[DeepLinkHandler] Link may be invalid or tampered with');
        
        // Show error to user
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Invalid session link. Please check the link and try again.'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 4),
            ),
          );
        }
        return;
      }
      
      // Navigate to the session screen using the decrypted numeric ID
      debugPrint('[DeepLinkHandler] Decryption successful! Navigating to session: $sessionId');
      final route = '/session/$sessionId';
      debugPrint('[DeepLinkHandler] Final route: $route');
      
      // Use a post-frame callback to ensure navigation happens after current frame
      if (context.mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) {
            try {
              // Use go() for clean navigation that replaces the current route stack
              context.go(route);
              debugPrint('[DeepLinkHandler] Navigation successful');
            } catch (e) {
              debugPrint('[DeepLinkHandler] Navigation error: $e');
            }
          }
        });
      }
    } else {
      debugPrint('[DeepLinkHandler] Invalid deep link: no session ID found');
    }
  }

  /// Clean up the subscription when no longer needed
  void dispose() {
    _linkSubscription?.cancel();
  }
}
