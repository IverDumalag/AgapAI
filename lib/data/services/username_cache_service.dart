/// Service for caching usernames to avoid repeated API calls
/// and provide consistent username display across the app
class UsernameCacheService {
  static final UsernameCacheService _instance = UsernameCacheService._internal();
  factory UsernameCacheService() => _instance;
  UsernameCacheService._internal();

  final Map<String, String> _cache = {};
  final Map<String, Future<String>> _pendingRequests = {};

  /// Get username from cache or fetch from profile service
  Future<String> getUsername(String userId, Future<String> Function(String) fetchFunction) async {
    // Return from cache if available
    if (_cache.containsKey(userId)) {
      return _cache[userId]!;
    }

    // Return pending request if already fetching
    if (_pendingRequests.containsKey(userId)) {
      return _pendingRequests[userId]!;
    }

    // Start new fetch and cache the future
    final future = fetchFunction(userId);
    _pendingRequests[userId] = future;

    try {
      final username = await future;
      _cache[userId] = username;
      return username;
    } finally {
      _pendingRequests.remove(userId);
    }
  }

  /// Get username synchronously if cached, null otherwise
  String? getCachedUsername(String userId) {
    return _cache[userId];
  }

  /// Clear cache (useful for logout or cache invalidation)
  void clearCache() {
    _cache.clear();
    _pendingRequests.clear();
  }

  /// Pre-populate cache with known usernames
  void setUsername(String userId, String username) {
    _cache[userId] = username;
  }
}