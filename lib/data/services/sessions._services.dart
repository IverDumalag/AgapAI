import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:agapai/domain/models/sessions_model.dart';
import 'package:agapai/domain/models/sessions_history_model.dart';
import 'package:agapai/domain/models/sessions_history_scores_model.dart';

class SessionsService {
  final SupabaseClient _client = Supabase.instance.client;

  /// Get all sessions for the current user
  Future<List<SessionModel>> getUserSessions() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        throw Exception('No authenticated user found');
      }

      print('SessionsService: Fetching sessions for user: ${user.id}');

      final response = await _client
          .from('sessions')
          .select('*')
          .eq('user_id', user.id)
          .order('date_created', ascending: false);

      print('SessionsService: Fetched ${response.length} sessions');

      return response
          .map<SessionModel>((json) => SessionModel.fromJson(json))
          .toList();
    } on PostgrestException catch (e) {
      print('SessionsService: Postgres error fetching sessions: ${e.message}');
      print('SessionsService: Error details: ${e.details}');
      return [];
    } catch (e) {
      print('SessionsService: General error fetching sessions: $e');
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

      print('SessionsService: Creating session: $sessionData');

      final response = await _client
          .from('sessions')
          .insert(sessionData)
          .select('*')
          .single();

      print('SessionsService: Session created successfully');
      return SessionModel.fromJson(response);
    } on PostgrestException catch (e) {
      print('SessionsService: Error creating session: ${e.message}');
      print('SessionsService: Error details: ${e.details}');
      rethrow;
    } catch (e) {
      print('SessionsService: General error creating session: $e');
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
  }) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        throw Exception('No authenticated user found');
      }

      final updateData = <String, dynamic>{};
      if (sessionName != null) updateData['session_name'] = sessionName;
      if (summaryText != null) updateData['summary_text'] = summaryText;
      if (sessionImageUrl != null)
        updateData['session_image_url'] = sessionImageUrl;
      if (isPublic != null) updateData['public'] = isPublic;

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

  /// Delete session
  Future<bool> deleteSession(int sessionId) async {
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

      return true;
    } on PostgrestException catch (e) {
      print('SessionsService: Error deleting session: ${e.message}');
      return false;
    } catch (e) {
      print('SessionsService: General error deleting session: $e');
      return false;
    }
  }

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
