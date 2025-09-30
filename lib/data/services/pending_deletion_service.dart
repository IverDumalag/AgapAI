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
}
