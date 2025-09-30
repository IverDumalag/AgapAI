import 'package:flutter/material.dart';

/// Global audio state provider that tracks the currently playing session across the app.
/// This allows the now playing bar to show the current session and control playback.
class GlobalAudioProvider extends ChangeNotifier {
  static final GlobalAudioProvider _instance = GlobalAudioProvider._internal();
  factory GlobalAudioProvider() => _instance;
  GlobalAudioProvider._internal();

  // Current playing session data
  String? _currentSessionId;
  String? _currentSessionTitle;
  bool _isPlaying = false;
  bool _isBuffering = false;
  double _progress = 0.0;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;

  // Getters
  String? get currentSessionId => _currentSessionId;
  String? get currentSessionTitle => _currentSessionTitle;
  bool get isPlaying => _isPlaying;
  bool get isBuffering => _isBuffering;
  double get progress => _progress;
  Duration get position => _position;
  Duration get duration => _duration;

  // Check if there's a session currently playing
  bool get hasCurrentSession => _currentSessionId != null && _currentSessionTitle != null;

  /// Update the current playing session
  void setCurrentSession({
    required String sessionId,
    required String sessionTitle,
  }) {
    _currentSessionId = sessionId;
    _currentSessionTitle = sessionTitle;
    notifyListeners();
  }

  /// Update playing state
  void setPlayingState(bool playing) {
    _isPlaying = playing;
    notifyListeners();
  }

  /// Update buffering state
  void setBufferingState(bool buffering) {
    _isBuffering = buffering;
    notifyListeners();
  }

  /// Update progress and position
  void updateProgress({
    required double progress,
    required Duration position,
    required Duration duration,
  }) {
    _progress = progress;
    _position = position;
    _duration = duration;
    notifyListeners();
  }

  /// Clear current session (when playback stops)
  void clearCurrentSession() {
    _currentSessionId = null;
    _currentSessionTitle = null;
    _isPlaying = false;
    _isBuffering = false;
    _progress = 0.0;
    _position = Duration.zero;
    _duration = Duration.zero;
    notifyListeners();
  }

  /// Toggle play/pause for current session
  void togglePlayback() {
    if (hasCurrentSession) {
      _isPlaying = !_isPlaying;
      notifyListeners();
    }
  }
}