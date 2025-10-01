import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:agapai/domain/models/session_archive_model.dart';

class SessionArchiveService {
  final SupabaseClient _client = Supabase.instance.client;

  /// Check if user is properly authenticated
  Future<bool> _ensureAuthenticated() async {
    final user = _client.auth.currentUser;
    if (user == null) {
      print('SessionArchiveService: No authenticated user found');
      return false;
    }

    // Additional check: try to access user profile to ensure session is valid
    try {
      await _client
          .from('profiles')
          .select('user_id')
          .eq('user_id', user.id)
          .limit(1);
      return true;
    } catch (e) {
      print('SessionArchiveService: Authentication validation failed: $e');
      return false;
    }
  }

  /// Archive a session (moves it from live tables to archive)
  /// This is the first step when "deleting" a session
  Future<bool> archiveSession(int sessionId,
      {String reason = 'user_delete'}) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        throw Exception('No authenticated user found');
      }

      print('SessionArchiveService: Archiving session $sessionId');

      // Call the archive function
      await _client.rpc('archive_session_flat', params: {
        'p_session_id': sessionId,
        'p_actor': user.id,
        'p_reason': reason,
      });

      print('SessionArchiveService: Successfully archived session $sessionId');
      return true;
    } on PostgrestException catch (e) {
      print(
          'SessionArchiveService: Error archiving session $sessionId: ${e.message}');
      return false;
    } catch (e) {
      print(
          'SessionArchiveService: General error archiving session $sessionId: $e');
      return false;
    }
  }

  /// Get all archived sessions for the current user (deduplicated by original_session_id)
  Future<List<SessionArchiveModel>> getArchivedSessions() async {
    try {
      // Ensure proper authentication before proceeding
      if (!await _ensureAuthenticated()) {
        print('SessionArchiveService: Authentication check failed');
        return [];
      }

      final user =
          _client.auth.currentUser!; // Safe to use ! here after auth check

      print(
          'SessionArchiveService: Fetching archived sessions for user ${user.id}');

      // Get the most recent archive entry for each original_session_id
      final response =
          await _client.rpc('get_latest_archived_sessions', params: {
        'p_user_id': user.id,
      });

      print(
          'SessionArchiveService: RPC response received, processing ${response.length} records');

      final archivedSessions = response
          .map<SessionArchiveModel>(
              (json) => SessionArchiveModel.fromJson(json))
          .toList();

      print(
          'SessionArchiveService: Successfully processed ${archivedSessions.length} archived sessions');
      return archivedSessions;
    } on PostgrestException catch (e) {
      print(
          'SessionArchiveService: PostgrestException fetching archived sessions: ${e.message}');
      print('SessionArchiveService: Error details: ${e.details}');
      print('SessionArchiveService: Error hint: ${e.hint}');
      print('SessionArchiveService: Attempting fallback method...');

      // Fallback to the old method if the RPC doesn't exist or fails
      return await _getArchivedSessionsFallback();
    } catch (e) {
      print(
          'SessionArchiveService: General error fetching archived sessions: $e');
      return [];
    }
  }

  /// Fallback method to get archived sessions (manual deduplication)
  Future<List<SessionArchiveModel>> _getArchivedSessionsFallback() async {
    try {
      // Ensure proper authentication before proceeding
      if (!await _ensureAuthenticated()) {
        print(
            'SessionArchiveService: Authentication check failed in fallback method');
        return [];
      }

      final user =
          _client.auth.currentUser!; // Safe to use ! here after auth check

      print('SessionArchiveService: Using fallback method for user ${user.id}');

      final response = await _client
          .from('session_archive_flat')
          .select('*')
          .eq('session_user_id', user.id)
          .order('archived_at', ascending: false);

      print(
          'SessionArchiveService: Fallback query returned ${response.length} total records');

      final allArchives = response
          .map<SessionArchiveModel>(
              (json) => SessionArchiveModel.fromJson(json))
          .toList();

      // Deduplicate by original_session_id, keeping the most recent
      final Map<int, SessionArchiveModel> uniqueArchives = {};
      for (final archive in allArchives) {
        final sessionId = archive.originalSessionId;
        if (!uniqueArchives.containsKey(sessionId) ||
            archive.archivedAt.isAfter(uniqueArchives[sessionId]!.archivedAt)) {
          uniqueArchives[sessionId] = archive;
        }
      }

      final deduplicatedList = uniqueArchives.values.toList();
      print(
          'SessionArchiveService: Fallback method returning ${deduplicatedList.length} unique archived sessions');
      return deduplicatedList;
    } catch (e) {
      print('SessionArchiveService: Error in fallback method: $e');
      return [];
    }
  }

  /// Get archived sessions for a specific original session ID
  Future<List<SessionArchiveModel>> getArchivedSessionsById(
      int originalSessionId) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        throw Exception('No authenticated user found');
      }

      final response = await _client
          .from('session_archive_flat')
          .select('*')
          .eq('session_user_id', user.id)
          .eq('original_session_id', originalSessionId)
          .order('archived_at', ascending: false);

      return response
          .map<SessionArchiveModel>(
              (json) => SessionArchiveModel.fromJson(json))
          .toList();
    } on PostgrestException catch (e) {
      print(
          'SessionArchiveService: Error fetching archived session $originalSessionId: ${e.message}');
      return [];
    } catch (e) {
      print(
          'SessionArchiveService: General error fetching archived session $originalSessionId: $e');
      return [];
    }
  }

  /// Restore an archived session back to live tables
  /// This brings the session back from the bin
  Future<bool> restoreArchivedSession(int originalSessionId,
      {bool consumeArchive = false}) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        throw Exception('No authenticated user found');
      }

      print(
          'SessionArchiveService: Restoring archived session $originalSessionId');

      // Call the restore function
      await _client.rpc('restore_session_from_archive', params: {
        'p_original_session_id': originalSessionId,
        'p_consume_archive': consumeArchive,
      });

      print(
          'SessionArchiveService: Successfully restored session $originalSessionId');
      return true;
    } on PostgrestException catch (e) {
      print(
          'SessionArchiveService: Error restoring session $originalSessionId: ${e.message}');
      return false;
    } catch (e) {
      print(
          'SessionArchiveService: General error restoring session $originalSessionId: $e');
      return false;
    }
  }

  /// Permanently delete an archived session
  /// This is the final step - cannot be undone
  Future<bool> permanentlyDeleteArchivedSession(int originalSessionId) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        throw Exception('No authenticated user found');
      }

      print(
          'SessionArchiveService: Permanently deleting archived session $originalSessionId');

      // Verify the session belongs to the current user before deletion
      final archivedSessions = await getArchivedSessionsById(originalSessionId);
      if (archivedSessions.isEmpty) {
        throw Exception(
            'Archived session not found or does not belong to current user');
      }

      // Call the delete function
      final result = await _client.rpc('delete_session_archive', params: {
        'p_original_session_id': originalSessionId,
      });

      final deletedCount = result as int? ?? 0;

      if (deletedCount > 0) {
        print(
            'SessionArchiveService: Successfully permanently deleted session $originalSessionId');
        return true;
      } else {
        print(
            'SessionArchiveService: No archived session found to delete for ID $originalSessionId');
        return false;
      }
    } on PostgrestException catch (e) {
      print(
          'SessionArchiveService: Error permanently deleting session $originalSessionId: ${e.message}');
      return false;
    } catch (e) {
      print(
          'SessionArchiveService: General error permanently deleting session $originalSessionId: $e');
      return false;
    }
  }

  /// Get count of archived sessions for the current user
  Future<int> getArchivedSessionsCount() async {
    try {
      // Ensure proper authentication before proceeding
      if (!await _ensureAuthenticated()) {
        print('SessionArchiveService: Authentication check failed for count');
        return 0;
      }

      final user =
          _client.auth.currentUser!; // Safe to use ! here after auth check

      print(
          'SessionArchiveService: Getting archived sessions count for user ${user.id}');

      // Use the same RPC function to get deduplicated count
      try {
        final response =
            await _client.rpc('get_latest_archived_sessions', params: {
          'p_user_id': user.id,
        });

        final count = response.length;
        print(
            'SessionArchiveService: Found $count unique archived sessions (deduplicated)');
        return count;
      } on PostgrestException catch (e) {
        print(
            'SessionArchiveService: RPC failed, using fallback count method: ${e.message}');
        // Fallback to manual deduplication
        final response = await _client
            .from('session_archive_flat')
            .select('original_session_id')
            .eq('session_user_id', user.id);

        // Deduplicate by original_session_id
        final uniqueSessionIds =
            response.map((row) => row['original_session_id'] as int).toSet();

        final count = uniqueSessionIds.length;
        print(
            'SessionArchiveService: Fallback count: $count unique archived sessions');
        return count;
      }
    } catch (e) {
      print('SessionArchiveService: Error getting archived sessions count: $e');
      return 0;
    }
  }

  /// Check if a session is archived
  Future<bool> isSessionArchived(int originalSessionId) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        return false;
      }

      final response = await _client
          .from('session_archive_flat')
          .select('archive_id')
          .eq('session_user_id', user.id)
          .eq('original_session_id', originalSessionId)
          .limit(1);

      return response.isNotEmpty;
    } catch (e) {
      print('SessionArchiveService: Error checking if session is archived: $e');
      return false;
    }
  }

  /// Get unique archived session IDs (for cases where a session has multiple archive entries)
  Future<List<int>> getUniqueArchivedSessionIds() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        return [];
      }

      final response = await _client
          .from('session_archive_flat')
          .select('original_session_id')
          .eq('session_user_id', user.id);

      final sessionIds = response
          .map<int>((item) => item['original_session_id'] as int)
          .toSet() // Remove duplicates
          .toList();

      sessionIds.sort((a, b) => b.compareTo(a)); // Sort descending
      return sessionIds;
    } catch (e) {
      print(
          'SessionArchiveService: Error getting unique archived session IDs: $e');
      return [];
    }
  }
}
