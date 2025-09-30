import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:just_audio/just_audio.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import '../../core/themes/colors.dart';
import 'package:agapai/data/services/sessions_services.dart';
import 'package:agapai/data/services/session_history_services.dart';
import 'package:agapai/data/services/session_history_score_services.dart';
import 'package:agapai/data/services/categories_services.dart';
import 'package:agapai/data/services/points_services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:agapai/data/services/auth_service.dart';
import 'package:agapai/domain/models/sessions_model.dart';
import 'package:agapai/domain/models/sessions_history_model.dart';
import 'package:agapai/domain/models/sessions_history_scores_model.dart';
import 'package:agapai/domain/models/category_model.dart';
import 'package:agapai/services/global_audio_provider.dart';

/// ViewModel for a selected session detail.
/// Handles: loading the session data from Supabase, text-to-speech, and audio player state.
class SelectedSessionViewModel extends ChangeNotifier {
  final String sessionId;
  final SessionsService _sessionsService = SessionsService();
  final SessionHistoryService _historyService = SessionHistoryService();
  final SessionHistoryScoreService _scoresService =
      SessionHistoryScoreService();
  final CategoriesService _categoriesService = CategoriesService();
  final AuthService _authService = AuthService();
  final PointsService _pointsService = PointsService();

  SelectedSessionViewModel(this.sessionId) {
    // Defer heavy loading (TTS/audio) until after first frame to avoid semantics rebuild timing issues.
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  // Session data
  SessionModel? _session;
  CategoryModel? _category;
  List<SessionHistoryModel> _sessionHistory = [];
  List<SessionHistoryScoreModel> _sessionScores = [];

  bool _loading = true;
  bool get isLoading => _loading;

  String? _error;
  String? get error => _error;

  // Session getters
  SessionModel? get session => _session;
  String get title => _session?.sessionName ?? 'Loading...';
  String get category => _category?.categoryName ?? 'Loading...';
  String get content => _session?.summaryText ?? '';
  bool get isPublic => _session?.isPublic ?? false;
  int get numOfListens => _session?.numOfListens ?? 0;
  DateTime? get dateCreated => _session?.dateCreated;
  String? get sessionImageUrl => _session?.sessionImageUrl;

  // History and scores getters
  List<SessionHistoryModel> get sessionHistory => _sessionHistory;
  List<SessionHistoryScoreModel> get sessionScores => _sessionScores;

  // Latest attempt data
  SessionHistoryModel? get latestHistory =>
      _sessionHistory.isNotEmpty ? _sessionHistory.first : null;
  SessionHistoryScoreModel? get latestScores =>
      _sessionScores.isNotEmpty ? _sessionScores.first : null;

  // Session rating (from latest scores or default)
  double get rating => latestScores?.overallScore ?? 0.0;

  // Check if current user owns this session
  bool get isOwner {
    final currentUser = _authService.getCurrentUser();
    return currentUser != null &&
        _session != null &&
        _session!.userId == currentUser.id;
  }

  // Audio URL getter
  String? get currentAudioUrl =>
      _sessionHistory.isNotEmpty ? _sessionHistory.first.audioUrl : null;

  // Text to speech state (placeholder only)
  final FlutterTts _tts = FlutterTts();
  bool _ttsPlaying = false; // reflect speaking state
  bool get ttsPlaying => _ttsPlaying;

  // Audio player (local/remote placeholder)
  final AudioPlayer _player = AudioPlayer();
  bool _audioPrepared = false;
  bool _audioPlaying = false;
  bool _audioBuffering = false;
  bool get audioPlaying => _audioPlaying;
  bool get audioBuffering => _audioBuffering;
  double _audioProgress = 0; // 0..1
  double get audioProgress => _audioProgress;
  Duration _audioPosition = Duration.zero;
  Duration get audioPosition => _audioPosition;
  Duration _audioDuration = Duration.zero;
  Duration get audioDuration => _audioDuration;
  String get audioPositionText => _formatDuration(_audioPosition);
  String get audioDurationText => _audioDuration == Duration.zero
      ? '--:--'
      : _formatDuration(_audioDuration);

  // Throttle configuration - separate for different update types
  static const _timeThrottleMs = 100; // Update time labels 10 times per second
  DateTime _lastTimeNotify = DateTime.fromMillisecondsSinceEpoch(0);
  StreamSubscription<Duration>? _posSub;
  StreamSubscription<Duration?>? _durSub;
  StreamSubscription<PlayerState>? _stateSub;
  bool _disposed = false;
  bool _pendingDeferredNotify = false;
  Timer? _updateTimer;

  void _load() async {
    try {
      await Future.delayed(const Duration(milliseconds: 400));

      // Convert sessionId to int
      final sessionIdInt = int.tryParse(sessionId);
      if (sessionIdInt == null) {
        _error = 'Invalid session ID';
        return;
      }

      // Load session data from Supabase
      _session = await _sessionsService.getSessionById(sessionIdInt);

      if (_session == null) {
        _error = 'Session not found';
        return;
      }

      // Load category data
      _category =
          await _categoriesService.getCategoryById(_session!.categoryId);

      // Load session history
      _sessionHistory = await _historyService.getSessionHistory(sessionIdInt);

      // Load session scores for all history entries
      _sessionScores = [];
      for (final history in _sessionHistory) {
        final scores =
            await _scoresService.getScoresForSessionHistory(history.historyId);
        _sessionScores.addAll(scores);
      }

      await _initTts();
      await _prepareAudio();
    } catch (e) {
      _error = 'Failed to load session: $e';
    } finally {
      _loading = false;
      _safeNotify();
    }
  }

  void copyShareLink(BuildContext context) {
    final shareLink = "https://agapai.app/session/$sessionId";
    Clipboard.setData(ClipboardData(text: shareLink));
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.check_circle,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            const Text("Share link copied!"),
          ],
        ),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  Future<void> _initTts() async {
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.48);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
    _tts.setStartHandler(() {
      _ttsPlaying = true;
      _safeNotify();
    });
    _tts.setCompletionHandler(() {
      _ttsPlaying = false;
      _safeNotify();
    });
    _tts.setCancelHandler(() {
      _ttsPlaying = false;
      _safeNotify();
    });
  }

  Future<void> _prepareAudio() async {
    try {
      // Get the latest session history audio URL
      String? audioUrl;
      if (_sessionHistory.isNotEmpty) {
        // Use the most recent audio recording (first in list as they're ordered by history_id desc)
        audioUrl = _sessionHistory.first.audioUrl;
      }

      // Fallback to sample URL if no audio URL found
      final urlToLoad = audioUrl?.isNotEmpty == true
          ? audioUrl!
          : 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3';

      print('SelectedSessionViewModel: Loading audio from: $urlToLoad');

      // Set up listeners before loading the audio
      _durSub = _player.durationStream.listen((d) {
        if (d != null && d != _audioDuration) {
          _audioDuration = d;
          _immediateNotify(); // Immediate update for duration
        }
      });

      // Position stream for real-time updates
      _posSub = _player.positionStream.listen((pos) {
        final prevPosition = _audioPosition;
        _audioPosition = pos;

        if (_audioDuration.inMilliseconds > 0) {
          final newProgress =
              _audioPosition.inMilliseconds / _audioDuration.inMilliseconds;
          _audioProgress = newProgress.clamp(0.0, 1.0);

          // Notify global provider of progress update
          GlobalAudioProvider().updateProgress(
            progress: _audioProgress,
            position: _audioPosition,
            duration: _audioDuration,
          );

          // Check if position changed significantly (for time display)
          if ((pos.inSeconds - prevPosition.inSeconds).abs() >= 1) {
            // Time changed by at least 1 second, update immediately
            _immediateNotify();
          } else {
            // Small change, use throttled update
            _throttledTimeNotify();
          }
        }
      });

      _stateSub = _player.playerStateStream.listen((state) {
        final wasPlaying = _audioPlaying;
        final wasBuffering = _audioBuffering;

        _audioBuffering = state.processingState == ProcessingState.loading ||
            state.processingState == ProcessingState.buffering;

        if (state.processingState == ProcessingState.completed) {
          _audioPlaying = false;
          _audioProgress = 1.0;
          _audioPosition = _audioDuration;
          // Notify global provider
          GlobalAudioProvider().setPlayingState(false);
          GlobalAudioProvider().updateProgress(
            progress: _audioProgress,
            position: _audioPosition,
            duration: _audioDuration,
          );
          _immediateNotify();
        } else {
          _audioPlaying = state.playing && !_audioBuffering;
          // Notify global provider of playing state change
          if (wasPlaying != _audioPlaying) {
            GlobalAudioProvider().setPlayingState(_audioPlaying);
          }
          // Notify global provider of buffering state change
          if (wasBuffering != _audioBuffering) {
            GlobalAudioProvider().setBufferingState(_audioBuffering);
          }
        }

        // Notify if state changed
        if (wasPlaying != _audioPlaying || wasBuffering != _audioBuffering) {
          _immediateNotify();
        }
      });

      // Load the audio
      final dur = await _player.setUrl(urlToLoad);
      _audioDuration = dur ?? Duration.zero;
      _audioPrepared = true;
      _immediateNotify();
    } catch (e) {
      print('Error preparing audio: $e');
      _audioPrepared = false;
    }
  }

  void toggleTts() {
    if (_ttsPlaying) {
      _tts.stop();
    } else {
      _tts.speak(content);
    }
  }

  void toggleAudio() async {
    if (!_audioPrepared) return;

    try {
      if (_audioPlaying) {
        await _player.pause();
        // Notify global provider
        GlobalAudioProvider().setPlayingState(false);
      } else {
        // Set current session in global provider when starting playback
        if (_session != null) {
          GlobalAudioProvider().setCurrentSession(
            sessionId: sessionId,
            sessionTitle: _session!.sessionName,
          );
          // Set callbacks so the global now playing bar can control this session
          GlobalAudioProvider().setSessionCallbacks(
            onTogglePlayback: toggleAudio,
            onSkipNext: () {
              // For skip next, we'll just stop the current session for now
              if (_audioPlaying) {
                _player.pause();
              }
            },
            onSeek: seekAudio,
          );
        }
        // If at the end, restart from beginning
        if (_audioProgress >= 0.99) {
          await _player.seek(Duration.zero);
          _audioProgress = 0;
          _audioPosition = Duration.zero;
        }
        await _player.play();
        
        // Record listen for points if this is not the user's own session
        if (_session != null) {
          final currentUserId = Supabase.instance.client.auth.currentUser?.id;
          if (currentUserId != null && _session!.userId != currentUserId) {
            try {
              await _pointsService.recordListen(_session!.sessionId);
            } catch (e) {
              print('Error recording listen: $e');
            }
          }
        }
        
        // State will be updated by the playerStateStream listener
      }
      // State will be updated by the playerStateStream listener
    } catch (e) {
      print('Error toggling audio: $e');
    }
  }

  void seekAudio(double value) async {
    if (!_audioPrepared || _audioDuration == Duration.zero) return;

    _audioProgress = value.clamp(0.0, 1.0);
    final target = Duration(
        milliseconds: (_audioDuration.inMilliseconds * _audioProgress).round());

    try {
      await _player.seek(target);
      _audioPosition = target;
      _immediateNotify(); // Immediate feedback when seeking
    } catch (e) {
      print('Error seeking: $e');
    }
  }

  // Immediate notification for important changes
  void _immediateNotify() {
    if (!_disposed && hasListeners) {
      notifyListeners();
    }
  }

  // Throttled notification for time updates
  void _throttledTimeNotify() {
    final now = DateTime.now();
    if (now.difference(_lastTimeNotify).inMilliseconds >= _timeThrottleMs) {
      _lastTimeNotify = now;
      _immediateNotify();
    }
  }

  void setPublic(bool value) {
    if (isPublic != value && _session != null) {
      // Update the session's isPublic property
      _session = _session!.copyWith(isPublic: value);
      // TODO: Update in database
      notifyListeners();
    }
  }

  void togglePublic() {
    setPublic(!isPublic);
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.toString().padLeft(1, '0');
    final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    _tts.stop();
    _posSub?.cancel();
    _durSub?.cancel();
    _stateSub?.cancel();
    _player.dispose();
    // Clear current session from global provider when this session is disposed
    if (_session != null) {
      GlobalAudioProvider().clearCurrentSession();
    }
    _disposed = true;
    super.dispose();
  }

  // Defer actual notifyListeners to next frame to avoid triggering semantic tree during build/layout.
  void _safeNotify() {
    if (_disposed) return;
    if (_pendingDeferredNotify) return;
    _pendingDeferredNotify = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_disposed) return;
      _pendingDeferredNotify = false;
      if (hasListeners) {
        notifyListeners();
      }
    });
  }
}
