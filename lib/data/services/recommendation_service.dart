import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:agapai/domain/models/sessions_model.dart';
import 'package:agapai/domain/models/sessions_history_scores_model.dart';
import 'package:agapai/data/services/sessions_services.dart';
import 'package:agapai/data/services/session_history_score_services.dart';
import 'package:agapai/data/services/categories_services.dart';

/// Recommendation criteria weights
class RecommendationWeights {
  static const double weakAreaImprovement = 0.4; // Sessions that help improve weak areas
  static const double categoryPreference = 0.3; // User's preferred categories
  static const double recentTrends = 0.2; // User's recent assessment trends
  static const double popularityBoost = 0.1; // General popularity of sessions
}

/// User's learning profile data
class UserLearningProfile {
  final List<String> weakAreas; // Areas with low scores (accuracy, fluency, etc.)
  final List<int> preferredCategories; // Categories user practices most
  final Map<String, double> recentScoreTrends; // Recent improvement/decline trends
  final double averageAccuracy;
  final double averageFluency;
  final double averageCoherence;
  final double averageGrammar;
  final double averageVocab;

  UserLearningProfile({
    required this.weakAreas,
    required this.preferredCategories,
    required this.recentScoreTrends,
    required this.averageAccuracy,
    required this.averageFluency,
    required this.averageCoherence,
    required this.averageGrammar,
    required this.averageVocab,
  });
}

/// Intelligent recommendation service that analyzes user data
class RecommendationService {
  final SupabaseClient _client = Supabase.instance.client;
  final SessionsService _sessionsService = SessionsService();
  final SessionHistoryScoreService _scoreService = SessionHistoryScoreService();
  final CategoriesService _categoriesService = CategoriesService();

  /// Get personalized session recommendations for the current user
  Future<List<SessionModel>> getRecommendedSessions({int limit = 8}) async {
    try {
      print('🤖 [RecommendationService] ===== STARTING RECOMMENDATION GENERATION =====');
      print('🤖 [RecommendationService] Requested limit: $limit');
      
      // Check if user is authenticated
      final user = _client.auth.currentUser;
      if (user == null) {
        print('🤖 [RecommendationService] ❌ No authenticated user, using popular sessions fallback');
        return await _getPopularSessionsFallback(limit);
      }

      print('🤖 [RecommendationService] ✅ User authenticated: ${user.id}');

      // Build user learning profile
      final profile = await _buildUserLearningProfile();
      print('🤖 [RecommendationService] 📊 User Learning Profile:');
      print('   - Weak areas: ${profile.weakAreas}');
      print('   - Preferred categories: ${profile.preferredCategories}');
      print('   - Average accuracy: ${profile.averageAccuracy.toStringAsFixed(1)}%');
      print('   - Average fluency: ${profile.averageFluency.toStringAsFixed(1)}%');
      print('   - Recent trends: ${profile.recentScoreTrends}');

      // Get candidate sessions (public sessions)
      final candidateSessions = await _sessionsService.getPublicSessions(limit: 50);
      print('🤖 [RecommendationService] 📚 Found ${candidateSessions.length} candidate sessions');

      if (candidateSessions.isEmpty) {
        print('🤖 [RecommendationService] ❌ No candidate sessions found');
        return [];
      }

      // Score each session based on recommendation algorithm
      final scoredSessions = await _scoreSessionsForUser(candidateSessions, profile);
      
      // Sort by recommendation score and return top results
      scoredSessions.sort((a, b) => b['score'].compareTo(a['score']));
      
      // Log top recommendations for debugging
      print('🤖 [RecommendationService] 🏆 Top Recommendations:');
      for (int i = 0; i < scoredSessions.take(5).length; i++) {
        final item = scoredSessions[i];
        final session = item['session'] as SessionModel;
        final score = item['score'] as double;
        print('   ${i + 1}. "${session.sessionName}" (Score: ${score.toStringAsFixed(3)}, Category: ${session.categoryId}, Listens: ${session.numOfListens})');
      }
      
      final recommendedSessions = scoredSessions
          .take(limit)
          .map<SessionModel>((item) => item['session'] as SessionModel)
          .toList();
      
      print('🤖 [RecommendationService] ✅ Returning ${recommendedSessions.length} recommended sessions');
      print('🤖 [RecommendationService] ===== RECOMMENDATION GENERATION COMPLETE =====');
      return recommendedSessions;
      
    } catch (e, stackTrace) {
      print('🤖 [RecommendationService] ❌ ERROR generating recommendations: $e');
      print('🤖 [RecommendationService] Stack trace: $stackTrace');
      // Fallback to popular sessions
      return await _getPopularSessionsFallback(limit);
    }
  }

  /// Build user's learning profile from assessment history
  Future<UserLearningProfile> _buildUserLearningProfile() async {
    try {
      print('[RecommendationService] Building user learning profile...');
      
      // Get user's assessment scores
      final userScores = await _scoreService.getUserScores();
      print('[RecommendationService] Found ${userScores.length} user scores');

      if (userScores.isEmpty) {
        print('[RecommendationService] No user scores found, returning default profile');
        return _getDefaultProfile();
      }

      // Calculate averages
      final avgAccuracy = userScores.map((s) => s.accuracy).reduce((a, b) => a + b) / userScores.length;
      final avgFluency = userScores.map((s) => s.fluency).reduce((a, b) => a + b) / userScores.length;
      final avgCoherence = userScores.map((s) => s.coherence).reduce((a, b) => a + b) / userScores.length;
      final avgGrammar = userScores.map((s) => s.grammar).reduce((a, b) => a + b) / userScores.length;
      final avgVocab = userScores.map((s) => s.vocab).reduce((a, b) => a + b) / userScores.length;

      // Identify weak areas (below 70% average)
      final weakAreas = <String>[];
      if (avgAccuracy < 70.0) weakAreas.add('accuracy');
      if (avgFluency < 70.0) weakAreas.add('fluency');
      if (avgCoherence < 70.0) weakAreas.add('coherence');
      if (avgGrammar < 70.0) weakAreas.add('grammar');
      if (avgVocab < 70.0) weakAreas.add('vocabulary');

      print('[RecommendationService] Identified weak areas: $weakAreas');

      // Get preferred categories (categories user practices most)
      final preferredCategories = await _getPreferredCategories();
      print('[RecommendationService] Preferred categories: $preferredCategories');

      // Calculate recent trends (last 5 scores vs overall average)
      final recentTrends = await _calculateRecentTrends(userScores);
      print('[RecommendationService] Recent trends calculated');

      return UserLearningProfile(
        weakAreas: weakAreas,
        preferredCategories: preferredCategories,
        recentScoreTrends: recentTrends,
        averageAccuracy: avgAccuracy,
        averageFluency: avgFluency,
        averageCoherence: avgCoherence,
        averageGrammar: avgGrammar,
        averageVocab: avgVocab,
      );
      
    } catch (e) {
      print('[RecommendationService] Error building user profile: $e');
      return _getDefaultProfile();
    }
  }

  /// Get categories user practices most frequently
  Future<List<int>> _getPreferredCategories() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) return [];

      // Get user's sessions and count by category
      final userSessions = await _sessionsService.getUserSessions();
      final categoryCount = <int, int>{};

      for (final session in userSessions) {
        categoryCount[session.categoryId] = (categoryCount[session.categoryId] ?? 0) + 1;
      }

      // Sort by frequency and return top 3 categories
      final sortedCategories = categoryCount.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      return sortedCategories.take(3).map((e) => e.key).toList();
      
    } catch (e) {
      print('[RecommendationService] Error getting preferred categories: $e');
      return [];
    }
  }

  /// Calculate recent score trends
  Future<Map<String, double>> _calculateRecentTrends(List<SessionHistoryScoreModel> allScores) async {
    try {
      if (allScores.length < 3) return {}; // Need at least 3 scores for trend

      // Get recent scores (last 5)
      final recentScores = allScores.take(5).toList();
      final olderScores = allScores.skip(5).take(10).toList();

      if (olderScores.isEmpty) return {}; // Need historical data for comparison

      // Calculate recent vs historical averages
      final recentAvgAccuracy = recentScores.map((s) => s.accuracy).reduce((a, b) => a + b) / recentScores.length;
      final historicalAvgAccuracy = olderScores.map((s) => s.accuracy).reduce((a, b) => a + b) / olderScores.length;

      final recentAvgFluency = recentScores.map((s) => s.fluency).reduce((a, b) => a + b) / recentScores.length;
      final historicalAvgFluency = olderScores.map((s) => s.fluency).reduce((a, b) => a + b) / olderScores.length;

      return {
        'accuracy_trend': recentAvgAccuracy - historicalAvgAccuracy,
        'fluency_trend': recentAvgFluency - historicalAvgFluency,
      };
      
    } catch (e) {
      print('[RecommendationService] Error calculating trends: $e');
      return {};
    }
  }

  /// Score sessions based on user profile and recommendation algorithm
  Future<List<Map<String, dynamic>>> _scoreSessionsForUser(
    List<SessionModel> sessions, 
    UserLearningProfile profile
  ) async {
    print('[RecommendationService] Scoring ${sessions.length} sessions for user...');
    
    final scoredSessions = <Map<String, dynamic>>[];

    for (final session in sessions) {
      double score = 0.0;

      // Weight 1: Category preference (30%)
      if (profile.preferredCategories.contains(session.categoryId)) {
        score += RecommendationWeights.categoryPreference;
        print('[RecommendationService] Session ${session.sessionName} matches preferred category');
      }

      // Weight 2: Popularity boost (10%)
      final popularityScore = (session.numOfListens / 100.0).clamp(0.0, 1.0);
      score += popularityScore * RecommendationWeights.popularityBoost;

      // Weight 3: Weak area improvement (40%)
      // Sessions in categories that help improve weak areas get higher scores
      if (profile.weakAreas.isNotEmpty) {
        final weakAreaBoost = await _getWeakAreaBoost(session, profile.weakAreas);
        score += weakAreaBoost * RecommendationWeights.weakAreaImprovement;
        if (weakAreaBoost > 0) {
          print('[RecommendationService] Session ${session.sessionName} helps with weak areas');
        }
      }

      // Weight 4: Recent trends consideration (20%)
      // If user is declining in certain areas, recommend sessions that help
      final trendBoost = _getTrendBoost(session, profile.recentScoreTrends);
      score += trendBoost * RecommendationWeights.recentTrends;

      // Ensure score is between 0 and 1
      score = score.clamp(0.0, 1.0);

      scoredSessions.add({
        'session': session,
        'score': score,
      });
    }

    print('[RecommendationService] Scored all sessions');
    return scoredSessions;
  }

  /// Calculate boost for sessions that help with weak areas
  Future<double> _getWeakAreaBoost(SessionModel session, List<String> weakAreas) async {
    // This is simplified - in a real system, you'd have metadata about what skills each session improves
    // For now, we'll use category-based heuristics
    
    double boost = 0.0;
    
    // Get category name
    try {
      final categories = await _categoriesService.getAllCategories();
      final category = categories.firstWhere((c) => c.categoryId == session.categoryId);
      final categoryName = category.categoryName.toLowerCase();

      // Map categories to skills they typically improve
      if (weakAreas.contains('grammar') && categoryName.contains('english')) {
        boost += 0.5;
      }
      if (weakAreas.contains('vocabulary') && (categoryName.contains('english') || categoryName.contains('literature'))) {
        boost += 0.5;
      }
      if (weakAreas.contains('fluency') && categoryName.contains('english')) {
        boost += 0.3;
      }
      if (weakAreas.contains('accuracy') && categoryName.contains('mathematics')) {
        boost += 0.4;
      }
      if (weakAreas.contains('coherence') && (categoryName.contains('english') || categoryName.contains('literature'))) {
        boost += 0.4;
      }
      
    } catch (e) {
      print('[RecommendationService] Error getting weak area boost: $e');
    }

    return boost.clamp(0.0, 1.0);
  }

  /// Calculate boost based on recent score trends
  double _getTrendBoost(SessionModel session, Map<String, double> trends) {
    // If user is declining in certain areas, recommend relevant sessions
    double boost = 0.0;
    
    // Simple heuristic: if accuracy is declining, boost all sessions slightly
    final accuracyTrend = trends['accuracy_trend'] ?? 0.0;
    final fluencyTrend = trends['fluency_trend'] ?? 0.0;
    
    if (accuracyTrend < -5.0) { // If accuracy dropped by more than 5%
      boost += 0.3;
    }
    if (fluencyTrend < -5.0) { // If fluency dropped by more than 5%
      boost += 0.3;
    }
    
    return boost.clamp(0.0, 1.0);
  }

  /// Default profile for users with no assessment history
  UserLearningProfile _getDefaultProfile() {
    return UserLearningProfile(
      weakAreas: ['accuracy', 'fluency'], // Default areas to improve
      preferredCategories: [1, 2, 3], // Default to first few categories
      recentScoreTrends: {},
      averageAccuracy: 0.0,
      averageFluency: 0.0,
      averageCoherence: 0.0,
      averageGrammar: 0.0,
      averageVocab: 0.0,
    );
  }

  /// Fallback to popular sessions when recommendation fails
  Future<List<SessionModel>> _getPopularSessionsFallback(int limit) async {
    try {
      print('[RecommendationService] Using popular sessions fallback');
      return await _sessionsService.getPublicSessions(limit: limit);
    } catch (e) {
      print('[RecommendationService] Error in fallback: $e');
      return [];
    }
  }
}