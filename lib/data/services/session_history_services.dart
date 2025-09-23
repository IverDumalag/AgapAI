import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:agapai/domain/models/sessions_history_model.dart';

class SessionHistoryService {
  final SupabaseClient _client = Supabase.instance.client;

  /// Get all session history for a specific session
  Future<List<SessionHistoryModel>> getSessionHistory(int sessionId) async {
    try {
      final response = await _client
          .from('session_history')
          .select('*')
          .eq('session_id', sessionId)
          .order('session_history_id', ascending: false);

      return response
          .map<SessionHistoryModel>(
              (json) => SessionHistoryModel.fromJson(json))
          .toList();
    } on PostgrestException catch (e) {
      print(
          'SessionHistoryService: Error fetching session history: ${e.message}');
      return [];
    } catch (e) {
      print(
          'SessionHistoryService: General error fetching session history: $e');
      return [];
    }
  }

  /// Get all session history for the current user
  Future<List<SessionHistoryModel>> getUserSessionHistory() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        throw Exception('No authenticated user found');
      }

      final response = await _client
          .from('session_history')
          .select('*')
          .eq('user_id', user.id)
          .order('session_history_id', ascending: false);

      return response
          .map<SessionHistoryModel>(
              (json) => SessionHistoryModel.fromJson(json))
          .toList();
    } on PostgrestException catch (e) {
      print(
          'SessionHistoryService: Error fetching user session history: ${e.message}');
      return [];
    } catch (e) {
      print(
          'SessionHistoryService: General error fetching user session history: $e');
      return [];
    }
  }

  /// Create a new session history entry
  Future<SessionHistoryModel?> createSessionHistory({
    required int sessionId,
    required Duration sessionLength,
    Duration? sessionPosition,
    String? note,
  }) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        throw Exception('No authenticated user found');
      }

      final historyData = {
        'user_id': user.id,
        'session_id': sessionId,
        'session_length': _formatDuration(sessionLength),
        'session_position':
            sessionPosition != null ? _formatDuration(sessionPosition) : null,
        'note': note,
      };

      final response = await _client
          .from('session_history')
          .insert(historyData)
          .select('*')
          .single();

      return SessionHistoryModel.fromJson(response);
    } on PostgrestException catch (e) {
      print(
          'SessionHistoryService: Error creating session history: ${e.message}');
      rethrow;
    } catch (e) {
      print(
          'SessionHistoryService: General error creating session history: $e');
      rethrow;
    }
  }

  /// Update session history
  Future<SessionHistoryModel?> updateSessionHistory(
    int sessionHistoryId, {
    Duration? sessionLength,
    Duration? sessionPosition,
    String? note,
  }) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        throw Exception('No authenticated user found');
      }

      final updateData = <String, dynamic>{};
      if (sessionLength != null)
        updateData['session_length'] = _formatDuration(sessionLength);
      if (sessionPosition != null)
        updateData['session_position'] = _formatDuration(sessionPosition);
      if (note != null) updateData['note'] = note;

      final response = await _client
          .from('session_history')
          .update(updateData)
          .eq('session_history_id', sessionHistoryId)
          .eq('user_id', user.id)
          .select('*')
          .single();

      return SessionHistoryModel.fromJson(response);
    } on PostgrestException catch (e) {
      print(
          'SessionHistoryService: Error updating session history: ${e.message}');
      rethrow;
    } catch (e) {
      print(
          'SessionHistoryService: General error updating session history: $e');
      rethrow;
    }
  }

  /// Delete session history
  Future<bool> deleteSessionHistory(int sessionHistoryId) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        throw Exception('No authenticated user found');
      }

      await _client
          .from('session_history')
          .delete()
          .eq('session_history_id', sessionHistoryId)
          .eq('user_id', user.id);

      return true;
    } on PostgrestException catch (e) {
      print(
          'SessionHistoryService: Error deleting session history: ${e.message}');
      return false;
    } catch (e) {
      print(
          'SessionHistoryService: General error deleting session history: $e');
      return false;
    }
  }

  /// Get session statistics for a user
  Future<Map<String, dynamic>> getUserSessionStats() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        throw Exception('No authenticated user found');
      }

      // Get total sessions count
      final totalSessionsResponse = await _client
          .from('session_history')
          .select('session_id')
          .eq('user_id', user.id);

      final uniqueSessionIds = <int>{};
      for (final item in totalSessionsResponse) {
        uniqueSessionIds.add(item['session_id'] as int);
      }

      // Get total plays count
      final totalPlaysResponse = await _client
          .from('session_history')
          .select('*')
          .eq('user_id', user.id);

      // Get recent sessions (last 30 days)
      final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
      final recentSessionsResponse = await _client
          .from('session_history')
          .select('session_id')
          .eq('user_id', user.id)
          .gte('date_created', thirtyDaysAgo.toIso8601String());

      final recentUniqueSessionIds = <int>{};
      for (final item in recentSessionsResponse) {
        recentUniqueSessionIds.add(item['session_id'] as int);
      }

      return {
        'totalSessions': uniqueSessionIds.length,
        'totalPlays': totalPlaysResponse.length,
        'recentSessions': recentUniqueSessionIds.length,
      };
    } catch (e) {
      print('SessionHistoryService: Error getting user stats: $e');
      return {
        'totalSessions': 0,
        'totalPlays': 0,
        'recentSessions': 0,
      };
    }
  }

  /// Format Duration to PostgreSQL time format
  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;
    final microseconds = duration.inMicroseconds % 1000000;

    return '${hours.toString().padLeft(2, '0')}:'
        '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}.'
        '${microseconds.toString().padLeft(6, '0')}';
  }
}
