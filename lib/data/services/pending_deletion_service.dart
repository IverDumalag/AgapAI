import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:agapai/domain/models/pending_deletion_model.dart';
import 'package:agapai/domain/models/sessions_model.dart';

class PendingDeletionService {
  static const String _keyPrefix = 'pending_deletions_';

  /// Get the storage key for the current user
  Future<String> _getStorageKey() async {
    // For now, we'll use a generic key. In a real app, you'd get the user ID
    return '${_keyPrefix}current_user';
  }

  /// Add a session to pending deletions
  Future<void> addToPendingDeletion(SessionModel session) async {
    final prefs = await SharedPreferences.getInstance();
    final key = await _getStorageKey();

    final pendingDeletions = await getPendingDeletions();
    final pendingDeletion = PendingDeletionModel.fromSession(session);

    // Remove if already exists (to avoid duplicates)
    pendingDeletions.removeWhere((item) => item.sessionId == session.sessionId);

    // Add the new pending deletion
    pendingDeletions.add(pendingDeletion);

    // Save to storage
    final jsonList = pendingDeletions.map((item) => item.toJson()).toList();
    await prefs.setString(key, jsonEncode(jsonList));
  }

  /// Remove a session from pending deletions (restore it)
  Future<void> removeFromPendingDeletion(int sessionId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = await _getStorageKey();

    final pendingDeletions = await getPendingDeletions();
    pendingDeletions.removeWhere((item) => item.sessionId == sessionId);

    // Save to storage
    final jsonList = pendingDeletions.map((item) => item.toJson()).toList();
    await prefs.setString(key, jsonEncode(jsonList));
  }

  /// Get all pending deletions
  Future<List<PendingDeletionModel>> getPendingDeletions() async {
    final prefs = await SharedPreferences.getInstance();
    final key = await _getStorageKey();

    final jsonString = prefs.getString(key);
    if (jsonString == null) return [];

    try {
      final jsonList = jsonDecode(jsonString) as List;
      return jsonList
          .map((json) => PendingDeletionModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error parsing pending deletions: $e');
      return [];
    }
  }

  /// Check if a session is pending deletion
  Future<bool> isPendingDeletion(int sessionId) async {
    final pendingDeletions = await getPendingDeletions();
    return pendingDeletions.any((item) => item.sessionId == sessionId);
  }

  /// Clear all pending deletions (used after permanent deletion confirmation)
  Future<void> clearPendingDeletions() async {
    final prefs = await SharedPreferences.getInstance();
    final key = await _getStorageKey();
    await prefs.remove(key);
  }

  /// Get the count of pending deletions
  Future<int> getPendingDeletionCount() async {
    final pendingDeletions = await getPendingDeletions();
    return pendingDeletions.length;
  }

  /// Get sessions that have expired (10 minutes default)
  Future<List<PendingDeletionModel>> getExpiredPendingDeletions({
    Duration expiry = const Duration(minutes: 10),
  }) async {
    final pendingDeletions = await getPendingDeletions();

    return pendingDeletions.where((item) => item.isExpired).toList();
  }

  /// Remove expired pending deletions and return their IDs
  Future<List<int>> removeExpiredPendingDeletions() async {
    final expiredItems = await getExpiredPendingDeletions();
    final expiredSessionIds =
        expiredItems.map((item) => item.sessionId).toList();

    if (expiredItems.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      final key = await _getStorageKey();

      // Get all pending deletions and remove expired ones
      final allPendingDeletions = await getPendingDeletions();
      final filteredDeletions =
          allPendingDeletions.where((item) => !item.isExpired).toList();

      // Save the filtered list back to storage
      final jsonList = filteredDeletions.map((item) => item.toJson()).toList();
      await prefs.setString(key, jsonEncode(jsonList));

      print(
          'PendingDeletionService: Removed ${expiredItems.length} expired pending deletions');
    }

    return expiredSessionIds;
  }

  /// Check if there are any expired pending deletions
  Future<bool> hasExpiredPendingDeletions() async {
    final expired = await getExpiredPendingDeletions();
    return expired.isNotEmpty;
  }
}
