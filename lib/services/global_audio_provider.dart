import 'package:flutter/material.dart';
import 'dart:async';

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
  
  // Track if we should keep the bar visible after session ends
  bool _keepBarVisible = false;
  Timer? _barVisibilityTimer;
  
  // Callbacks for controlling the active session
  VoidCallback? _onTogglePlayback;
  VoidCallback? _onSkipNext;
  ValueChanged<double>? _onSeek;

  // Getters
  String? get currentSessionId => _currentSessionId;
  String? get currentSessionTitle => _currentSessionTitle;
  bool get isPlaying => _isPlaying;
  bool get isBuffering => _isBuffering;
  double get progress => _progress;
  Duration get position => _position;
  Duration get duration => _duration;

  // Check if there's a session currently playing or should keep bar visible
  bool get hasCurrentSession => _currentSessionId != null && _currentSessionTitle != null;
  bool get shouldShowBar => hasCurrentSession || _keepBarVisible;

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
    
    // Keep bar visible indefinitely after session ends
    _keepBarVisible = true;
    _barVisibilityTimer?.cancel();
    // Remove the timer that would hide the bar
    
    notifyListeners();
  }

  /// Set callbacks for controlling the active session
  void setSessionCallbacks({
    VoidCallback? onTogglePlayback,
    VoidCallback? onSkipNext,
    ValueChanged<double>? onSeek,
  }) {
    _onTogglePlayback = onTogglePlayback;
    _onSkipNext = onSkipNext;
    _onSeek = onSeek;
  }

  /// Seek to a position in the current session
  void seekTo(double progress) {
    if (_onSeek != null) {
      _onSeek!(progress);
    }
  }

  /// Toggle play/pause for current session
  void togglePlayback() {
    if (_onTogglePlayback != null) {
      _onTogglePlayback!();
    } else {
      // Fallback: just toggle the boolean if no callback is set
      _isPlaying = !_isPlaying;
      notifyListeners();
    }
  }

  /// Skip to next (for now, this stops the current session)
  void skipNext() {
    if (_onSkipNext != null) {
      _onSkipNext!();
    } else {
      // Fallback: just clear the current session
      clearCurrentSession();
    }
  }
}