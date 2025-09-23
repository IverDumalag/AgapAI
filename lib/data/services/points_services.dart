import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/models/points_model.dart';

class PointsService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Add points for a user activity
  Future<PointsModel?> addPoints({
    required String userId,
    required String activityName,
    required int points,
    int? historyId,
  }) async {
    try {
      final response = await _supabase
          .from('points')
          .insert({
            'user_id': userId,
            'activity_name': activityName,
            'points': points,
            'date_awarded': DateTime.now().toIso8601String(),
            'history_id': historyId,
          })
          .select()
          .single();

      return PointsModel.fromJson(response);
    } catch (e) {
      print('Error adding points: $e');
      return null;
    }
  }

  // Get user's total points from profile
  Future<int> getUserTotalPoints(String userId) async {
    try {
      final response = await _supabase
          .from('profiles')
          .select('total_points')
          .eq('user_id', userId)
          .single();

      return (response['total_points'] as num?)?.toInt() ?? 0;
    } catch (e) {
      print('Error getting user total points: $e');
      return 0;
    }
  }

  // Get user's points history
  Future<List<PointsModel>> getUserPointsHistory(String userId) async {
    try {
      final response = await _supabase
          .from('points')
          .select('*')
          .eq('user_id', userId)
          .order('date_awarded', ascending: false);

      return (response as List)
          .map((item) => PointsModel.fromJson(item))
          .toList();
    } catch (e) {
      print('Error getting user points history: $e');
      return [];
    }
  }

  // Get all-time leaderboard (from profiles table, but handle RLS restrictions)
  Future<List<Map<String, dynamic>>> getAllTimeLeaderboard() async {
    try {
      // First try to get profiles (this might be limited by RLS)
      final profilesResponse = await _supabase
          .from('profiles')
          .select('user_id, username, avatar_url, total_points')
          .not('total_points', 'is', null)
          .gt('total_points', 0);

      print('All-time leaderboard profiles: $profilesResponse');

      // If we have profiles, use them
      if (profilesResponse.isNotEmpty) {
        final List<Map<String, dynamic>> result = [];

        for (final profile in profilesResponse as List) {
          result.add({
            'user_id': profile['user_id'],
            'username': profile['username'] ??
                'User ${profile['user_id'].toString().substring(0, 8)}...',
            'avatar_url': profile['avatar_url'],
            'total_points': (profile['total_points'] as num?)?.toInt() ?? 0,
            'rank': 0, // Will be calculated in the view model
          });
        }

        // Sort by total_points descending
        result.sort((a, b) =>
            (b['total_points'] as int).compareTo(a['total_points'] as int));

        print('All-time leaderboard final result: $result');
        return result.take(100).toList();
      }

      // If profiles query returns empty due to RLS, fall back to points-based calculation
      print(
          'No profiles accessible, falling back to points calculation for all-time leaderboard');

      // Get all points and calculate totals (same as before RLS fix)
      final pointsResponse =
          await _supabase.from('points').select('user_id, points');

      if (pointsResponse.isEmpty) {
        print('No points found for all-time leaderboard');
        return [];
      }

      // Group by user and sum points
      final Map<String, int> userPoints = {};
      for (final item in pointsResponse as List) {
        final userId = item['user_id'] as String;
        final points = (item['points'] as num).toInt();
        userPoints[userId] = (userPoints[userId] ?? 0) + points;
      }

      return _buildLeaderboardWithUserData(userPoints);
    } catch (e) {
      print('Error getting all-time leaderboard: $e');
      return [];
    }
  }

  // Helper method to build leaderboard data with user information
  Future<List<Map<String, dynamic>>> _buildLeaderboardWithUserData(
      Map<String, int> userPoints) async {
    // Try to get user data from auth.users table using raw user metadata or email
    final userIds = userPoints.keys.toList();
    final Map<String, Map<String, dynamic>> userDataMap = {};

    // First try to get accessible profiles
    try {
      final accessibleProfiles = await _supabase
          .from('profiles')
          .select('user_id, username, avatar_url')
          .inFilter('user_id', userIds);

      for (final profile in accessibleProfiles as List) {
        userDataMap[profile['user_id']] = {
          'username': profile['username'],
          'avatar_url': profile['avatar_url'],
        };
      }
      print('Found ${accessibleProfiles.length} accessible profiles');
    } catch (e) {
      print('Could not access profiles: $e');
    }

    // For users without accessible profiles, try to get data from auth metadata
    final usersWithoutProfiles =
        userIds.where((id) => !userDataMap.containsKey(id)).toList();

    if (usersWithoutProfiles.isNotEmpty) {
      try {
        // Try a different approach to get user info
        // This might work if auth.users is accessible
        final authResponse = await _supabase.rpc('get_leaderboard_users',
            params: {'user_ids': usersWithoutProfiles});

        // If the RPC doesn't exist, this will throw an error and we'll fall back
        for (final userData in authResponse as List) {
          userDataMap[userData['id']] = {
            'username': userData['username'] ??
                userData['email']?.split('@')[0] ??
                'User',
            'avatar_url': null,
          };
        }
      } catch (e) {
        print('Could not fetch user data from auth: $e');
        // Create fallback usernames for remaining users
        for (final userId in usersWithoutProfiles) {
          userDataMap[userId] = {
            'username': 'User ${userId.substring(0, 8)}',
            'avatar_url': null,
          };
        }
      }
    }

    // Build the final result
    final List<Map<String, dynamic>> result = [];
    for (final entry in userPoints.entries) {
      final userId = entry.key;
      final points = entry.value;
      final userData = userDataMap[userId] ??
          {
            'username': 'User ${userId.substring(0, 8)}',
            'avatar_url': null,
          };

      result.add({
        'user_id': userId,
        'username': userData['username'],
        'avatar_url': userData['avatar_url'],
        'total_points': points,
        'rank': 0, // Will be calculated in the view model
      });
    }

    // Sort by points descending
    result.sort((a, b) =>
        (b['total_points'] as int).compareTo(a['total_points'] as int));

    print('Leaderboard final result: $result');
    return result.take(100).toList();
  }

  // Get monthly leaderboard (from points table)
  Future<List<Map<String, dynamic>>> getMonthlyLeaderboard() async {
    try {
      final now = DateTime.now();
      final startOfMonth = DateTime(now.year, now.month, 1);
      final endOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59, 999);

      // First get all points for this month
      final pointsResponse = await _supabase
          .from('points')
          .select('user_id, points')
          .gte('date_awarded', startOfMonth.toIso8601String())
          .lte('date_awarded', endOfMonth.toIso8601String());

      print('Monthly leaderboard raw points: $pointsResponse');

      if (pointsResponse.isEmpty) {
        print('No points found for this month');
        return [];
      }

      // Group by user and sum points
      final Map<String, int> userPoints = {};

      for (final item in pointsResponse as List) {
        final userId = item['user_id'] as String;
        final points = (item['points'] as num).toInt();
        userPoints[userId] = (userPoints[userId] ?? 0) + points;
      }

      // Use the helper method to build leaderboard with user data
      return _buildLeaderboardWithUserData(userPoints);
    } catch (e) {
      print('Error getting monthly leaderboard: $e');
      return [];
    }
  }

  // Get weekly leaderboard (from points table)
  Future<List<Map<String, dynamic>>> getWeeklyLeaderboard() async {
    try {
      final now = DateTime.now();
      final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
      final startOfWeekDate =
          DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
      final endOfWeekDate = startOfWeekDate
          .add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 59));

      // First get all points for this week
      final pointsResponse = await _supabase
          .from('points')
          .select('user_id, points')
          .gte('date_awarded', startOfWeekDate.toIso8601String())
          .lte('date_awarded', endOfWeekDate.toIso8601String());

      print('Weekly leaderboard raw points: $pointsResponse');

      if (pointsResponse.isEmpty) {
        print('No points found for this week');
        return [];
      }

      // Group by user and sum points
      final Map<String, int> userPoints = {};

      for (final item in pointsResponse as List) {
        final userId = item['user_id'] as String;
        final points = (item['points'] as num).toInt();
        userPoints[userId] = (userPoints[userId] ?? 0) + points;
      }

      // Use the helper method to get leaderboard with user data
      final result = await _buildLeaderboardWithUserData(userPoints);

      // Sort by points descending
      result.sort((a, b) =>
          (b['total_points'] as int).compareTo(a['total_points'] as int));

      print('Weekly leaderboard final result: $result');
      return result.take(100).toList();
    } catch (e) {
      print('Error getting weekly leaderboard: $e');
      return [];
    }
  }

  // Get user's rank in a specific leaderboard
  Future<int> getUserRank(String userId, String period) async {
    try {
      List<Map<String, dynamic>> leaderboard;

      switch (period.toLowerCase()) {
        case 'weekly':
          leaderboard = await getWeeklyLeaderboard();
          break;
        case 'monthly':
          leaderboard = await getMonthlyLeaderboard();
          break;
        case 'all-time':
        default:
          leaderboard = await getAllTimeLeaderboard();
          break;
      }

      for (int i = 0; i < leaderboard.length; i++) {
        if (leaderboard[i]['user_id'] == userId) {
          return i + 1; // Rank is 1-based
        }
      }

      return -1; // User not found in leaderboard
    } catch (e) {
      print('Error getting user rank: $e');
      return -1;
    }
  }

  // Get points by activity type for analytics
  Future<Map<String, int>> getPointsByActivity(String userId) async {
    try {
      final response = await _supabase
          .from('points')
          .select('activity_name, points')
          .eq('user_id', userId);

      final Map<String, int> activityPoints = {};

      for (final item in response as List) {
        final activity = item['activity_name'] as String;
        final points = (item['points'] as num).toInt();

        activityPoints[activity] = (activityPoints[activity] ?? 0) + points;
      }

      return activityPoints;
    } catch (e) {
      print('Error getting points by activity: $e');
      return {};
    }
  }

  // Delete points record (admin function)
  Future<bool> deletePoints(int pointId) async {
    try {
      await _supabase.from('points').delete().eq('point_id', pointId);

      return true;
    } catch (e) {
      print('Error deleting points: $e');
      return false;
    }
  }
}
