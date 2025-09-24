import 'dart:async';
import 'package:agapai/data/services/sessions_services.dart';

class AutoDeletionTimerService {
  static AutoDeletionTimerService? _instance;
  Timer? _timer;
  final SessionsService _sessionsService = SessionsService();

  // Singleton pattern
  static AutoDeletionTimerService get instance {
    _instance ??= AutoDeletionTimerService._();
    return _instance!;
  }

  AutoDeletionTimerService._();

  /// Start the auto-deletion timer (checks every minute)
  void startTimer() {
    if (_timer != null) {
      print('AutoDeletionTimerService: Timer already running');
      return;
    }

    print('AutoDeletionTimerService: Starting auto-deletion timer');
    _timer = Timer.periodic(const Duration(minutes: 1), (timer) async {
      await _checkAndDeleteExpiredSessions();
    });
  }

  /// Stop the auto-deletion timer
  void stopTimer() {
    _timer?.cancel();
    _timer = null;
    print('AutoDeletionTimerService: Timer stopped');
  }

  /// Check and delete expired sessions
  Future<void> _checkAndDeleteExpiredSessions() async {
    try {
      final deletedCount =
          await _sessionsService.deleteExpiredPendingSessions();
      if (deletedCount > 0) {
        print(
            'AutoDeletionTimerService: Auto-deleted $deletedCount expired sessions');
        // Optionally notify listeners here if needed
        _onSessionsAutoDeleted?.call(deletedCount);
      }
    } catch (e) {
      print('AutoDeletionTimerService: Error checking expired sessions: $e');
    }
  }

  /// Force check for expired sessions (can be called manually)
  Future<int> checkExpiredSessionsNow() async {
    return await _sessionsService.deleteExpiredPendingSessions();
  }

  /// Callback for when sessions are auto-deleted
  void Function(int deletedCount)? _onSessionsAutoDeleted;

  /// Set callback for when sessions are auto-deleted
  void setOnSessionsAutoDeletedCallback(
      void Function(int deletedCount) callback) {
    _onSessionsAutoDeleted = callback;
  }

  /// Check if timer is running
  bool get isRunning => _timer != null && _timer!.isActive;

  /// Dispose the service
  void dispose() {
    stopTimer();
    _instance = null;
  }
}
