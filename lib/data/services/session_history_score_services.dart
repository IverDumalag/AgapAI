import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:agapai/domain/models/sessions_history_scores_model.dart';

class SessionHistoryScoreService {
  final SupabaseClient _client = Supabase.instance.client;

  /// Get all scores for a specific session history
  Future<List<SessionHistoryScoreModel>> getScoresForSessionHistory(
      int historyId) async {
    try {
      final response = await _client
          .from('session_history_scores')
          .select('*')
          .eq('history_id', historyId);

      return response
          .map<SessionHistoryScoreModel>(
              (json) => SessionHistoryScoreModel.fromJson(json))
          .toList();
    } on PostgrestException catch (e) {
      print('SessionHistoryScoreService: Error fetching scores: ${e.message}');
      return [];
    } catch (e) {
      print('SessionHistoryScoreService: General error fetching scores: $e');
      return [];
    }
  }

  /// Get all scores for the current user's sessions
  Future<List<SessionHistoryScoreModel>> getUserScores() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        throw Exception('No authenticated user found');
      }

      // Join through session_history and sessions to get user's scores
      final response = await _client
          .from('session_history_scores')
          .select(
              '*, session_history!inner(session_id, sessions!inner(user_id))')
          .eq('session_history.sessions.user_id', user.id)
          .order('score_id', ascending: false);

      return response
          .map<SessionHistoryScoreModel>(
              (json) => SessionHistoryScoreModel.fromJson(json))
          .toList();
    } on PostgrestException catch (e) {
      print(
          'SessionHistoryScoreService: Error fetching user scores: ${e.message}');
      return [];
    } catch (e) {
      print(
          'SessionHistoryScoreService: General error fetching user scores: $e');
      return [];
    }
  }

  /// Create a new score entry
  Future<SessionHistoryScoreModel?> createScore({
    required int historyId,
    required double accuracy,
    required double fluency,
    required double coherence,
    required double grammar,
    required double vocab,
    required double overallScore,
    required double speakingRate,
    required String feedbackText,
  }) async {
    try {
      final scoreData = {
        'history_id': historyId,
        'accuracy': accuracy,
        'fluency': fluency,
        'coherence': coherence,
        'grammar': grammar,
        'vocab': vocab,
        'overall_score': overallScore,
        'speaking_rate': speakingRate,
        'feedback_text': feedbackText,
      };

      final response = await _client
          .from('session_history_scores')
          .insert(scoreData)
          .select('*')
          .single();

      return SessionHistoryScoreModel.fromJson(response);
    } on PostgrestException catch (e) {
      print('SessionHistoryScoreService: Error creating score: ${e.message}');
      rethrow;
    } catch (e) {
      print('SessionHistoryScoreService: General error creating score: $e');
      rethrow;
    }
  }

  /// Update score entry
  Future<SessionHistoryScoreModel?> updateScore(
    int scoreId, {
    double? accuracy,
    double? fluency,
    double? coherence,
    double? grammar,
    double? vocab,
    double? overallScore,
    double? speakingRate,
    String? feedbackText,
  }) async {
    try {
      final updateData = <String, dynamic>{};
      if (accuracy != null) updateData['accuracy'] = accuracy;
      if (fluency != null) updateData['fluency'] = fluency;
      if (coherence != null) updateData['coherence'] = coherence;
      if (grammar != null) updateData['grammar'] = grammar;
      if (vocab != null) updateData['vocab'] = vocab;
      if (overallScore != null) updateData['overall_score'] = overallScore;
      if (speakingRate != null) updateData['speaking_rate'] = speakingRate;
      if (feedbackText != null) updateData['feedback_text'] = feedbackText;

      final response = await _client
          .from('session_history_scores')
          .update(updateData)
          .eq('score_id', scoreId)
          .select('*')
          .single();

      return SessionHistoryScoreModel.fromJson(response);
    } on PostgrestException catch (e) {
      print('SessionHistoryScoreService: Error updating score: ${e.message}');
      rethrow;
    } catch (e) {
      print('SessionHistoryScoreService: General error updating score: $e');
      rethrow;
    }
  }

  /// Delete score entry
  Future<bool> deleteScore(int scoreId) async {
    try {
      await _client
          .from('session_history_scores')
          .delete()
          .eq('score_id', scoreId);

      return true;
    } on PostgrestException catch (e) {
      print('SessionHistoryScoreService: Error deleting score: ${e.message}');
      return false;
    } catch (e) {
      print('SessionHistoryScoreService: General error deleting score: $e');
      return false;
    }
  }

  /// Get user's average scores and best scores
  Future<Map<String, dynamic>> getUserScoreStats({String? userId}) async {
    try {
      final targetUserId = userId ?? _client.auth.currentUser?.id;
      if (targetUserId == null) {
        throw Exception('No user ID available');
      }

      // Join through session_history and sessions to get user's scores
      final response = await _client
          .from('session_history_scores')
          .select(
              '*, session_history!inner(session_id, sessions!inner(user_id))')
          .eq('session_history.sessions.user_id', targetUserId);

      if (response.isEmpty) {
        return {
          'avgAccuracy': 0.0,
          'bestAccuracyScore': 0.0,
          'avgOverallScore': 0.0,
          'bestOverallScore': 0.0,
          'totalScoreEntries': 0,
        };
      }

      final scores = response
          .map<SessionHistoryScoreModel>(
              (json) => SessionHistoryScoreModel.fromJson(json))
          .toList();

      // Calculate averages and best scores
      double totalAccuracy = 0.0;
      double totalOverall = 0.0;
      double bestAccuracy = 0.0;
      double bestOverall = 0.0;

      for (final score in scores) {
        // Use accuracy from model (which combines accuracy, grammar, vocab)
        final accuracy = (score.accuracy + score.grammar + score.vocab) / 3;
        totalAccuracy += accuracy;
        if (accuracy > bestAccuracy) bestAccuracy = accuracy;

        // Calculate overall score
        totalOverall += score.overallScore;
        if (score.overallScore > bestOverall) bestOverall = score.overallScore;
      }

      return {
        'avgAccuracy': scores.isNotEmpty ? totalAccuracy / scores.length : 0.0,
        'bestAccuracyScore': bestAccuracy,
        'avgOverallScore':
            scores.isNotEmpty ? totalOverall / scores.length : 0.0,
        'bestOverallScore': bestOverall,
        'totalScoreEntries': scores.length,
      };
    } catch (e) {
      print('SessionHistoryScoreService: Error getting user score stats: $e');
      return {
        'avgAccuracy': 0.0,
        'bestAccuracyScore': 0.0,
        'avgOverallScore': 0.0,
        'bestOverallScore': 0.0,
        'totalScoreEntries': 0,
      };
    }
  }

  /// Get the most active category based on session scores
  Future<String> getMostActiveCategory({String? userId}) async {
    try {
      final targetUserId = userId ?? _client.auth.currentUser?.id;
      if (targetUserId == null) {
        throw Exception('No user ID available');
      }

      // Join with session_history and sessions to get category information
      final response = await _client.from('session_history_scores').select('''
            *,
            session_history!inner(
              session_id,
              sessions!inner(
                category_id,
                categories!inner(
                  category_name
                )
              )
            )
          ''').eq('user_id', targetUserId);

      if (response.isEmpty) {
        return 'No Category';
      }

      // Count categories
      final categoryCount = <String, int>{};
      for (final item in response) {
        final sessionHistory = item['session_history'];
        final sessions = sessionHistory['sessions'];
        final categories = sessions['categories'];
        final categoryName = categories['category_name'] as String;

        categoryCount[categoryName] = (categoryCount[categoryName] ?? 0) + 1;
      }

      // Find most frequent category
      String mostActiveCategory = 'No Category';
      int maxCount = 0;
      categoryCount.forEach((category, count) {
        if (count > maxCount) {
          maxCount = count;
          mostActiveCategory = category;
        }
      });

      return mostActiveCategory;
    } catch (e) {
      print(
          'SessionHistoryScoreService: Error getting most active category: $e');
      return 'No Category';
    }
  }

  /// Get accuracy trend data comparing recent vs historical performance
  Future<Map<String, dynamic>> getAccuracyTrend() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        throw Exception('No authenticated user found');
      }

      // Get all scores ordered by date
      final response = await _client
          .from('session_history_scores')
          .select('*, session_history!inner(session_history_id)')
          .eq('user_id', user.id)
          .order('evaluated_at', ascending: false);

      if (response.isEmpty) {
        return {
          'recentAvgAccuracy': 0.0,
          'historicalAvgAccuracy': 0.0,
          'trendPercentage': 0,
          'hasEnoughData': false,
        };
      }

      final scores = response
          .map<SessionHistoryScoreModel>(
              (json) => SessionHistoryScoreModel.fromJson(json))
          .toList();

      // Define recent period (last 30 days)
      final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));

      // Separate recent vs historical scores
      final recentScores = scores
          .where((score) => score.evaluatedAt.isAfter(thirtyDaysAgo))
          .toList();
      final historicalScores = scores
          .where((score) => score.evaluatedAt.isBefore(thirtyDaysAgo))
          .toList();

      if (recentScores.isEmpty) {
        return {
          'recentAvgAccuracy': 0.0,
          'historicalAvgAccuracy': historicalScores.isNotEmpty
              ? historicalScores
                      .map((s) => (s.accuracy + s.grammar + s.vocab) / 3)
                      .reduce((a, b) => a + b) /
                  historicalScores.length
              : 0.0,
          'trendPercentage': 0,
          'hasEnoughData': false,
        };
      }

      // Calculate averages
      final recentAvg = recentScores
              .map((s) => (s.accuracy + s.grammar + s.vocab) / 3)
              .reduce((a, b) => a + b) /
          recentScores.length;
      final historicalAvg = historicalScores.isNotEmpty
          ? historicalScores
                  .map((s) => (s.accuracy + s.grammar + s.vocab) / 3)
                  .reduce((a, b) => a + b) /
              historicalScores.length
          : recentAvg; // If no historical data, use recent as baseline

      // Calculate trend percentage
      int trendPercentage = 0;
      if (historicalAvg > 0) {
        final percentageChange =
            ((recentAvg - historicalAvg) / historicalAvg) * 100;
        trendPercentage = percentageChange.round();
      }

      return {
        'recentAvgAccuracy': recentAvg,
        'historicalAvgAccuracy': historicalAvg,
        'trendPercentage': trendPercentage,
        'hasEnoughData': recentScores.length >=
            3, // Need at least 3 recent scores for reliable trend
      };
    } catch (e) {
      print('SessionHistoryScoreService: Error getting accuracy trend: $e');
      return {
        'recentAvgAccuracy': 0.0,
        'historicalAvgAccuracy': 0.0,
        'trendPercentage': 0,
        'hasEnoughData': false,
      };
    }
  }

  /// Get the latest score for a specific session history
  Future<SessionHistoryScoreModel?> getLatestScoreForSessionHistory(
      int historyId) async {
    try {
      final response = await _client
          .from('session_history_scores')
          .select('*')
          .eq('history_id', historyId)
          .order('evaluated_at', ascending: false)
          .limit(1);

      if (response.isEmpty) {
        return null;
      }

      return SessionHistoryScoreModel.fromJson(response.first);
    } on PostgrestException catch (e) {
      print(
          'SessionHistoryScoreService: Error fetching latest score: ${e.message}');
      return null;
    } catch (e) {
      print(
          'SessionHistoryScoreService: General error fetching latest score: $e');
      return null;
    }
  }

  /// Get the subject (category) with the best average accuracy for a user
  Future<String> getBestAccuracySubject({String? userId}) async {
    try {
      final targetUserId = userId ?? _client.auth.currentUser?.id;
      if (targetUserId == null) {
        throw Exception('No user ID available');
      }

      // Join with session_history and sessions to get category information and scores
      final response = await _client.from('session_history_scores').select('''
            accuracy, grammar, vocab,
            session_history!inner(
              session_id,
              sessions!inner(
                category_id,
                categories!inner(
                  category_name
                )
              )
            )
          ''').eq('user_id', targetUserId);

      if (response.isEmpty) {
        return 'No Subject';
      }

      // Calculate average accuracy per category
      final categoryAccuracy = <String, List<double>>{};
      for (final item in response) {
        final sessionHistory = item['session_history'];
        final sessions = sessionHistory['sessions'];
        final categories = sessions['categories'];
        final categoryName = categories['category_name'] as String;

        final accuracy = item['accuracy'] as double;
        final grammar = item['grammar'] as double;
        final vocab = item['vocab'] as double;
        final avgAccuracy = (accuracy + grammar + vocab) / 3;

        categoryAccuracy.putIfAbsent(categoryName, () => []);
        categoryAccuracy[categoryName]!.add(avgAccuracy);
      }

      // Find category with highest average accuracy
      String bestSubject = 'No Subject';
      double bestAvgAccuracy = 0.0;
      categoryAccuracy.forEach((category, accuracies) {
        final avg = accuracies.reduce((a, b) => a + b) / accuracies.length;
        if (avg > bestAvgAccuracy) {
          bestAvgAccuracy = avg;
          bestSubject = category;
        }
      });

      return bestSubject;
    } catch (e) {
      print('SessionHistoryScoreService: Error getting best accuracy subject: $e');
      return 'No Subject';
    }
  }

  /// Get score by ID
  Future<SessionHistoryScoreModel?> getScoreById(int scoreId) async {
    try {
      final response = await _client
          .from('session_history_scores')
          .select('*')
          .eq('score_id', scoreId)
          .single();

      return SessionHistoryScoreModel.fromJson(response);
    } on PostgrestException catch (e) {
      print(
          'SessionHistoryScoreService: Error fetching score by ID: ${e.message}');
      return null;
    } catch (e) {
      print(
          'SessionHistoryScoreService: General error fetching score by ID: $e');
      return null;
    }
  }
}
