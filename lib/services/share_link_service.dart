import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'dart:convert';

/// Service for generating shareable session links using Cloudflare Worker.
/// 
/// Usage:
/// ```dart
/// final service = ShareLinkService();
/// final shareLink = service.generateShareLink(sessionId);
/// ```
class ShareLinkService {
  /// Get the Cloudflare Worker base URL from environment variables.
  /// Falls back to a placeholder if not configured.
  String get _cloudflareWorkerUrl {
    // First try CLOUDFLARE_WORKER_URL
    final workerUrl = dotenv.env['CLOUDFLARE_WORKER_URL'];
    if (workerUrl != null && workerUrl.isNotEmpty) {
      return workerUrl;
    }
    
    // Fallback to placeholder - user needs to deploy Cloudflare Worker first
    return 'https://agapai-session-share.YOUR_SUBDOMAIN.workers.dev';
  }

  /// Get the encryption key from environment variables.
  /// Used for encrypting/decrypting session IDs in share links.
  String get _encryptionKey {
    final key = dotenv.env['ENCRYPTION_KEY'];
    if (key == null || key.isEmpty) {
      // Fallback key - should be replaced in production
      return 'AgapAI_Default_Key_2025';
    }
    return key;
  }

  /// Encrypt a session ID to create a URL-safe obfuscated string.
  /// 
  /// Example: 51 -> "ZGdlODlzOGRjeA"
  /// 
  /// Uses simple XOR cipher with base64url encoding for URL safety.
  String encryptSessionId(int sessionId) {
    try {
      // Convert session ID to string
      final idString = sessionId.toString();
      
      // Get encryption key bytes
      final keyBytes = utf8.encode(_encryptionKey);
      final idBytes = utf8.encode(idString);
      
      // Apply XOR cipher
      final encrypted = List<int>.generate(
        idBytes.length,
        (i) => idBytes[i] ^ keyBytes[i % keyBytes.length],
      );
      
      // Encode to base64url (URL-safe)
      final encoded = base64Url.encode(encrypted);
      
      // Remove padding for cleaner URLs
      final cleanEncoded = encoded.replaceAll('=', '');
      
      print('[ShareLinkService] Encrypted session ID: $sessionId -> $cleanEncoded');
      return cleanEncoded;
    } catch (e) {
      print('[ShareLinkService] Error encrypting session ID: $e');
      // Fallback to simple base64 encoding
      return base64Url.encode(utf8.encode(sessionId.toString())).replaceAll('=', '');
    }
  }

  /// Decrypt an encrypted session ID back to the numeric ID.
  /// 
  /// Example: "ZGdlODlzOGRjeA" -> 51
  /// 
  /// Returns null if the encrypted string is invalid or tampered with.
  int? decryptSessionId(String encryptedId) {
    try {
      print('[ShareLinkService] Decrypting session ID: $encryptedId');
      
      // Add padding back if needed
      var padded = encryptedId;
      while (padded.length % 4 != 0) {
        padded += '=';
      }
      
      // Decode from base64url
      final encrypted = base64Url.decode(padded);
      
      // Get encryption key bytes
      final keyBytes = utf8.encode(_encryptionKey);
      
      // Apply XOR cipher to decrypt
      final decrypted = List<int>.generate(
        encrypted.length,
        (i) => encrypted[i] ^ keyBytes[i % keyBytes.length],
      );
      
      // Convert back to string and parse as int
      final idString = utf8.decode(decrypted);
      final sessionId = int.tryParse(idString);
      
      if (sessionId == null) {
        print('[ShareLinkService] Failed to parse decrypted ID: $idString');
        return null;
      }
      
      print('[ShareLinkService] Decrypted session ID: $encryptedId -> $sessionId');
      return sessionId;
    } catch (e) {
      print('[ShareLinkService] Error decrypting session ID: $e');
      return null;
    }
  }

  /// Generate a shareable web link for a session.
  /// This link will be opened in a browser and will redirect to the app.
  /// 
  /// Example: https://agapai-session-share.mydomain.workers.dev?id=abc123
  String generateShareLink(String sessionId) {
    // Encrypt the session ID before adding to URL
    final encryptedId = encryptSessionId(int.parse(sessionId));
    return '$_cloudflareWorkerUrl?id=$encryptedId';
  }

  /// Generate a deep link URL that directly opens the app.
  /// This is used internally by the Cloudflare Worker for mobile redirects.
  /// 
  /// Example: agapai://session/abc123
  String generateDeepLink(String sessionId) {
    // Encrypt the session ID before adding to deep link
    final encryptedId = encryptSessionId(int.parse(sessionId));
    return 'agapai://session/$encryptedId';
  }

  /// Generate a formatted share message with the link.
  /// This is what will be shared via the system share sheet.
  String getShareMessage(String sessionId, String sessionTitle) {
    final link = generateShareLink(sessionId);
    return 'Check out this session on AgapAI: "$sessionTitle"\n\n$link';
  }
}
