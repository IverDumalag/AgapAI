import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:agapai/domain/models/sessions_model.dart';
import 'package:agapai/data/services/pending_deletion_service.dart';

class SessionsService {
  final SupabaseClient _client = Supabase.instance.client;
  final PendingDeletionService _pendingDeletionService =
      PendingDeletionService();

  /// Get all sessions for the current user (excluding those pending deletion)
  Future<List<SessionModel>> getUserSessions() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        throw Exception('No authenticated user found');
      }

      // Fetching sessions for user

      final response = await _client
          .from('sessions')
          .select('*')
          .eq('user_id', user.id)
          .order('date_created', ascending: false);

      // Fetched sessions

      final sessions = response
          .map<SessionModel>((json) => SessionModel.fromJson(json))
          .toList();

      // Filter out sessions that are pending deletion
      final pendingDeletions =
          await _pendingDeletionService.getPendingDeletions();
      final pendingSessionIds =
          pendingDeletions.map((pd) => pd.sessionId).toSet();

      final filteredSessions = sessions
          .where((session) => !pendingSessionIds.contains(session.sessionId))
          .toList();

      // Filtered sessions (excluding pending deletions)

      return filteredSessions;
    } catch (e) {
      // Error fetching sessions
      return [];
    }
  }

  /// Get session by ID
  Future<SessionModel?> getSessionById(int sessionId) async {
    try {
      final response = await _client
          .from('sessions')
          .select('*')
          .eq('session_id', sessionId)
          .single();

      return SessionModel.fromJson(response);
    } on PostgrestException catch (e) {
      print('SessionsService: Error fetching session $sessionId: ${e.message}');
      return null;
    } catch (e) {
      print('SessionsService: General error fetching session: $e');
      return null;
    }
  }

  /// Get public sessions (for explore/trending)
  Future<List<SessionModel>> getPublicSessions({int limit = 20}) async {
    try {
      final response = await _client
          .from('sessions')
          .select('*')
          .eq('public', true)
          .order('num_of_listens', ascending: false)
          .limit(limit);

      return response
          .map<SessionModel>((json) => SessionModel.fromJson(json))
          .toList();
    } on PostgrestException catch (e) {
      print('SessionsService: Error fetching public sessions: ${e.message}');
      return [];
    } catch (e) {
      print('SessionsService: General error fetching public sessions: $e');
      return [];
    }
  }

  /// Search public sessions by title or description
  Future<List<SessionModel>> searchPublicSessions(String query,
      {int limit = 20}) async {
    try {
      if (query.trim().isEmpty) {
        return [];
      }

      print('SessionsService: Searching for query: "$query"');

      // First try database-level search with correct column names
      try {
        final dbResponse = await _client
            .from('sessions')
            .select('*')
            .eq('public', true)
            .or('session_name.ilike.%$query%,summary_text.ilike.%$query%')
            .order('num_of_listens', ascending: false)
            .limit(limit);

        final dbResults = dbResponse
            .map<SessionModel>((json) => SessionModel.fromJson(json))
            .toList();

        print(
            'SessionsService: Database search returned ${dbResults.length} results');

        if (dbResults.isNotEmpty) {
          return dbResults;
        }
      } catch (e) {
        print(
            'SessionsService: Database search failed: $e, falling back to local search');
      }

      // Fallback: Use local filtering for more reliable search
      final response = await _client
          .from('sessions')
          .select('*')
          .eq('public', true)
          .order('num_of_listens', ascending: false);

      print(
          'SessionsService: Retrieved ${response.length} public sessions for local filtering');

      // Filter results locally for more reliable search
      final allSessions = response
          .map<SessionModel>((json) => SessionModel.fromJson(json))
          .toList();

      final filteredSessions = allSessions
          .where((session) {
            final queryLower = query.toLowerCase();
            final titleMatch =
                session.sessionName.toLowerCase().contains(queryLower);
            final descMatch =
                session.summaryText.toLowerCase().contains(queryLower);
            return titleMatch || descMatch;
          })
          .take(limit)
          .toList();

      print(
          'SessionsService: Local search returned ${filteredSessions.length} filtered results');
      return filteredSessions;
    } on PostgrestException catch (e) {
      print('SessionsService: Error searching public sessions: ${e.message}');
      return [];
    } catch (e) {
      print('SessionsService: General error searching public sessions: $e');
      return [];
    }
  }

  /// Get sessions by category
  Future<List<SessionModel>> getSessionsByCategory(int categoryId,
      {int limit = 50}) async {
    try {
      print('SessionsService: Fetching sessions for category ID: $categoryId');

      final response = await _client
          .from('sessions')
          .select('*')
          .eq('category_id', categoryId)
          .eq('public', true)
          .order('date_created', ascending: false)
          .limit(limit);

      print('SessionsService: Raw response: $response');
      print('SessionsService: Found ${response.length} sessions');

      final sessions = response
          .map<SessionModel>((json) => SessionModel.fromJson(json))
          .toList();

      print('SessionsService: Converted ${sessions.length} sessions to models');
      return sessions;
    } on PostgrestException catch (e) {
      print(
          'SessionsService: Error fetching sessions by category: ${e.message}');
      return [];
    } catch (e) {
      print('SessionsService: General error fetching sessions by category: $e');
      return [];
    }
  }

  /// Create a new session
  Future<SessionModel?> createSession({
    required String sessionName,
    required String summaryText,
    required int categoryId,
    String? sessionImageUrl,
    bool isPublic = false,
  }) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        throw Exception('No authenticated user found');
      }

      final sessionData = {
        'user_id': user.id,
        'session_name': sessionName,
        'summary_text': summaryText,
        'category_id': categoryId,
        'session_image_url': sessionImageUrl,
        'public': isPublic,
        'num_of_listens': 0,
      };

      // Creating session

      final response = await _client
          .from('sessions')
          .insert(sessionData)
          .select('*')
          .single();

      // Session created successfully
      return SessionModel.fromJson(response);
    } catch (e) {
      // Error creating session
      rethrow;
    }
  }

  /// Update session
  Future<SessionModel?> updateSession(
    int sessionId, {
    String? sessionName,
    String? summaryText,
    String? sessionImageUrl,
    bool? isPublic,
    int? categoryId,
  }) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        throw Exception('No authenticated user found');
      }

      final updateData = <String, dynamic>{};
      if (sessionName != null) updateData['session_name'] = sessionName;
      if (summaryText != null) updateData['summary_text'] = summaryText;
      if (sessionImageUrl != null) {
        updateData['session_image_url'] = sessionImageUrl;
      }
      if (isPublic != null) updateData['public'] = isPublic;
      if (categoryId != null) updateData['category_id'] = categoryId;

      final response = await _client
          .from('sessions')
          .update(updateData)
          .eq('session_id', sessionId)
          .eq('user_id', user.id)
          .select('*')
          .single();

      return SessionModel.fromJson(response);
    } on PostgrestException catch (e) {
      print('SessionsService: Error updating session: ${e.message}');
      rethrow;
    } catch (e) {
      print('SessionsService: General error updating session: $e');
      rethrow;
    }
  }

  /// Mark session for deletion (add to pending deletions)
  Future<bool> deleteSession(int sessionId) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        throw Exception('No authenticated user found');
      }

      // Get the session details before marking for deletion
      final session = await getSessionById(sessionId);
      if (session == null) {
        print('SessionsService: Session $sessionId not found');
        return false;
      }

      // Add to pending deletions
      await _pendingDeletionService.addToPendingDeletion(session);

      print('SessionsService: Session $sessionId marked for deletion');
      return true;
    } catch (e) {
      print('SessionsService: Error marking session for deletion: $e');
      return false;
    }
  }

  /// Restore a session from pending deletion
  Future<bool> restoreSession(int sessionId) async {
    try {
      await _pendingDeletionService.removeFromPendingDeletion(sessionId);
      print(
          'SessionsService: Session $sessionId restored from pending deletion');
      return true;
    } catch (e) {
      print('SessionsService: Error restoring session: $e');
      return false;
    }
  }

  /// Permanently delete a session (actual deletion from database)
  Future<bool> permanentlyDeleteSession(int sessionId) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        throw Exception('No authenticated user found');
      }

      await _client
          .from('sessions')
          .delete()
          .eq('session_id', sessionId)
          .eq('user_id', user.id);

      // Also remove from pending deletions if it exists
      await _pendingDeletionService.removeFromPendingDeletion(sessionId);

      print('SessionsService: Session $sessionId permanently deleted');
      return true;
    } on PostgrestException catch (e) {
      print(
          'SessionsService: Error permanently deleting session: ${e.message}');
      return false;
    } catch (e) {
      print('SessionsService: General error permanently deleting session: $e');
      return false;
    }
  }

  /// Permanently delete all sessions that are pending deletion
  Future<int> permanentlyDeleteAllPendingDeletions() async {
    try {
      final pendingDeletions =
          await _pendingDeletionService.getPendingDeletions();
      int deletedCount = 0;

      for (final pendingDeletion in pendingDeletions) {
        final success =
            await permanentlyDeleteSession(pendingDeletion.sessionId);
        if (success) {
          deletedCount++;
        }
      }

      // Clear all pending deletions
      await _pendingDeletionService.clearPendingDeletions();

      print('SessionsService: Permanently deleted $deletedCount sessions');
      return deletedCount;
    } catch (e) {
      print('SessionsService: Error permanently deleting pending sessions: $e');
      return 0;
    }
  }

  /// Get pending deletion service (for external access)
  PendingDeletionService get pendingDeletionService => _pendingDeletionService;

  /// Increment play count for a session
  Future<void> incrementPlayCount(int sessionId) async {
    try {
      await _client.rpc('increment_session_listens', params: {
        'session_id_param': sessionId,
      });
    } catch (e) {
      print('SessionsService: Error incrementing play count: $e');
      // Don't throw, as this is not critical
    }
  }
}
