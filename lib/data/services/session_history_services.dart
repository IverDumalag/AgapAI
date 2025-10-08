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
          .order('history_id', ascending: false);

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

  /// Get all session history for the current user's sessions
  Future<List<SessionHistoryModel>> getUserSessionHistory() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        throw Exception('No authenticated user found');
      }

      // Join with sessions table to get history for user's sessions
      final response = await _client
          .from('session_history')
          .select('*, sessions!inner(user_id)')
          .eq('sessions.user_id', user.id)
          .order('history_id', ascending: false);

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
    required int attemptNumber,
    required String audioUrl,
    required Duration duration,
  }) async {
    try {
      final historyData = {
        'session_id': sessionId,
        'attempt_number': attemptNumber,
        'audio_url': audioUrl,
        'duration': _formatDuration(duration),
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
    int historyId, {
    int? attemptNumber,
    String? audioUrl,
    Duration? duration,
  }) async {
    try {
      final updateData = <String, dynamic>{};
      if (attemptNumber != null) updateData['attempt_number'] = attemptNumber;
      if (audioUrl != null) updateData['audio_url'] = audioUrl;
      if (duration != null) updateData['duration'] = _formatDuration(duration);

      final response = await _client
          .from('session_history')
          .update(updateData)
          .eq('history_id', historyId)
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
  Future<bool> deleteSessionHistory(int historyId) async {
    try {
      await _client
          .from('session_history')
          .delete()
          .eq('history_id', historyId);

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

  /// Get session statistics for a user (public version)
  Future<Map<String, dynamic>> getUserSessionStats({String? userId}) async {
    try {
      final targetUserId = userId ?? _client.auth.currentUser?.id;
      if (targetUserId == null) {
        throw Exception('No user ID available');
      }

      // Get all sessions owned by the user
      final userSessionsResponse = await _client
          .from('sessions')
          .select('session_id, num_of_listens, date_created')
          .eq('user_id', targetUserId);

      if (userSessionsResponse.isEmpty) {
        return {
          'totalSessions': 0,
          'totalPlays': 0,
          'recentSessions': 0,
        };
      }

      // Calculate total listens (sum of num_of_listens from all user sessions)
      final totalPlays = userSessionsResponse.fold<int>(0, (sum, session) {
        return sum + ((session['num_of_listens'] as int?) ?? 0);
      });

      // Get total sessions count
      final totalSessions = userSessionsResponse.length;

      // Get recent sessions (last 30 days)
      final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
      final recentSessions = userSessionsResponse.where((session) {
        final createdAt = DateTime.parse(session['date_created'] as String);
        return createdAt.isAfter(thirtyDaysAgo);
      }).length;

      return {
        'totalSessions': totalSessions,
        'totalPlays': totalPlays,
        'recentSessions': recentSessions,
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

  /// Get the next attempt number for a session
  Future<int> getNextAttemptNumber(int sessionId) async {
    try {
      final response = await _client
          .from('session_history')
          .select('attempt_number')
          .eq('session_id', sessionId)
          .order('attempt_number', ascending: false)
          .limit(1);

      if (response.isEmpty) {
        return 1; // First attempt
      }

      final lastAttempt = response.first['attempt_number'] as int;
      return lastAttempt + 1;
    } on PostgrestException catch (e) {
      print(
          'SessionHistoryService: Error getting next attempt number: ${e.message}');
      return 1; // Default to first attempt on error
    } catch (e) {
      print(
          'SessionHistoryService: General error getting next attempt number: $e');
      return 1;
    }
  }

  /// Get session history by ID
  Future<SessionHistoryModel?> getSessionHistoryById(int historyId) async {
    try {
      final response = await _client
          .from('session_history')
          .select('*')
          .eq('history_id', historyId)
          .single();

      return SessionHistoryModel.fromJson(response);
    } on PostgrestException catch (e) {
      print(
          'SessionHistoryService: Error fetching session history by ID: ${e.message}');
      return null;
    } catch (e) {
      print(
          'SessionHistoryService: General error fetching session history by ID: $e');
      return null;
    }
  }

  /// Get the count of sessions per category for a user
  Future<int> getCategorySessionCount({String? userId}) async {
    try {
      final targetUserId = userId ?? _client.auth.currentUser?.id;
      if (targetUserId == null) {
        throw Exception('No user ID available');
      }

      // Join with sessions and categories to count sessions per category
      final response = await _client
          .from('session_history')
          .select(
              'session_id, sessions!inner(user_id, category_id, categories!inner(category_name))')
          .eq('sessions.user_id', targetUserId);

      // Count unique sessions per category
      final categorySessionCount = <String, Set<int>>{};
      for (final item in response) {
        final sessions = item['sessions'];
        final categories = sessions['categories'];
        final categoryName = categories['category_name'] as String;
        final sessionId = item['session_id'] as int;

        categorySessionCount.putIfAbsent(categoryName, () => <int>{});
        categorySessionCount[categoryName]!.add(sessionId);
      }

      // Return the total number of unique sessions across all categories
      int totalUniqueSessions = 0;
      categorySessionCount.forEach((category, sessionIds) {
        totalUniqueSessions += sessionIds.length;
      });

      return totalUniqueSessions;
    } catch (e) {
      print('SessionHistoryService: Error getting category session count: $e');
      return 0;
    }
  }

  /// Get the most played session for a user
  Future<Map<String, dynamic>> getTopPlayedSession({String? userId}) async {
    try {
      final targetUserId = userId ?? _client.auth.currentUser?.id;
      if (targetUserId == null) {
        throw Exception('No user ID available');
      }

      // Join with sessions to get session names and count plays
      final response = await _client
          .from('session_history')
          .select('session_id, sessions!inner(user_id, session_name)')
          .eq('sessions.user_id', targetUserId);

      // Count plays per session
      final sessionPlayCount = <int, Map<String, dynamic>>{};
      for (final item in response) {
        final sessionId = item['session_id'] as int;
        final sessions = item['sessions'];
        final sessionName = sessions['session_name'] as String;

        if (sessionPlayCount.containsKey(sessionId)) {
          sessionPlayCount[sessionId]!['playCount'] =
              sessionPlayCount[sessionId]!['playCount'] + 1;
        } else {
          sessionPlayCount[sessionId] = {
            'sessionName': sessionName,
            'playCount': 1,
          };
        }
      }

      // Find the session with the most plays
      Map<String, dynamic> topSession = {'sessionName': '', 'playCount': 0};
      sessionPlayCount.forEach((sessionId, sessionData) {
        final playCount = sessionData['playCount'] as int;
        if (playCount > topSession['playCount']) {
          topSession = sessionData;
        }
      });

      return topSession;
    } catch (e) {
      print('SessionHistoryService: Error getting top played session: $e');
      return {'sessionName': '', 'playCount': 0};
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
