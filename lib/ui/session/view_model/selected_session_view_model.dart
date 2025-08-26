import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:just_audio/just_audio.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import '../../core/themes/colors.dart';

/// ViewModel for a selected session detail.
/// Handles: loading the content, text-to-speech (placeholder), simple audio player state.
class SelectedSessionViewModel extends ChangeNotifier {
  final String sessionId;
  SelectedSessionViewModel(this.sessionId) {
    // Defer heavy loading (TTS/audio) until after first frame to avoid semantics rebuild timing issues.
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  bool _loading = true;
  bool get isLoading => _loading;

  String? _error;
  String? get error => _error;

  String _title = '';
  String get title => _title;

  String _category = '';
  String get category => _category;

  String _content = '';
  String get content => _content;

  // Session rating (placeholder progress metric 0..1)
  double _rating = 0.0;
  double get rating => _rating;

  // Public / Private session state
  bool _isPublic = false;
  bool get isPublic => _isPublic;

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
  String get audioDurationText => _audioDuration == Duration.zero ? '--:--' : _formatDuration(_audioDuration);
  // Throttle configuration
  static const _progressThrottleMs = 250; // emit UI updates at most 4/s
  DateTime _lastProgressNotify = DateTime.fromMillisecondsSinceEpoch(0);
  StreamSubscription<Duration>? _posSub; // position stream emits non-null durations
  StreamSubscription<Duration?>? _durSub; // durationStream emits nullable durations
  StreamSubscription<PlayerState>? _stateSub;
  bool _disposed = false;
  bool _pendingDeferredNotify = false;

  void _load() async {
    try {
      await Future.delayed(const Duration(milliseconds: 400));
      _title = 'Study Topic #$sessionId';
      final idx = int.tryParse(sessionId) ?? 0;
      const subjects = ['Physics', 'Math', 'English', 'Chemistry', 'Biology', 'History'];
      _category = subjects[idx % subjects.length];
      _content = 'This is the detailed content for session $sessionId.\n\nLorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor.';
  // Derive a stable pseudo rating from id for now (deterministic)
  _rating = ((idx % 11) + 2) / 12; // yields variety between ~0.16 and ~1.0
      await _initTts();
      await _prepareAudio();
    } catch (e) {
      _error = 'Failed to load session';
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
      const sampleUrl = 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3';
      final dur = await _player.setUrl(sampleUrl);
      _audioDuration = dur ?? Duration.zero;
      _audioPrepared = true;
  _durSub = _player.durationStream.listen((d) {
        if (d != null) {
          _audioDuration = d;
          _maybeNotify(force: true);
        }
      });
      _posSub = _player.positionStream.listen((pos) {
        _audioPosition = pos;
        if (_audioDuration.inMilliseconds > 0) {
          _audioProgress = _audioPosition.inMilliseconds / _audioDuration.inMilliseconds;
          if (_audioProgress >= 1.0) {
            _audioProgress = 1.0;
            _audioPlaying = false;
          }
        }
        _maybeNotify();
      });
      _stateSub = _player.playerStateStream.listen((state) {
        _audioBuffering = state.processingState == ProcessingState.loading || state.processingState == ProcessingState.buffering;
        if (state.processingState == ProcessingState.completed) {
          _audioPlaying = false;
          _audioProgress = 1.0;
          _audioPosition = _audioDuration;
          _maybeNotify(force: true);
        } else {
          // Reflect play/pause status based on state
          final playingNow = state.playing && !_audioBuffering;
          if (playingNow != _audioPlaying) {
            _audioPlaying = playingNow;
            _maybeNotify();
          } else {
            _maybeNotify();
          }
        }
      });
    } catch (_) {
      // ignore errors in placeholder
    }
  }

  void toggleTts() {
    if (_ttsPlaying) {
      _tts.stop();
    } else {
      _tts.speak(_content);
    }
  }

  void toggleAudio() {
    if (!_audioPrepared) return;
    if (_audioPlaying) {
      _player.pause();
      _audioPlaying = false;
    } else {
      _player.play();
      _audioPlaying = true;
    }
  _safeNotify();
  }

  void seekAudio(double value) {
    if (!_audioPrepared) return;
    _audioProgress = value.clamp(0, 1);
    _seekByProgress();
  }

  Future<void> _seekByProgress() async {
    if (_audioDuration != Duration.zero) {
      final target = Duration(milliseconds: (_audioDuration.inMilliseconds * _audioProgress).round());
  _player.seek(target);
      _audioPosition = target;
      _maybeNotify(force: true);
    }
  }

  void _maybeNotify({bool force = false}) {
    final now = DateTime.now();
    if (force || now.difference(_lastProgressNotify).inMilliseconds >= _progressThrottleMs) {
      _lastProgressNotify = now;
  if (hasListeners) _safeNotify();
    }
  }

  void setPublic(bool value) {
    if (_isPublic != value) {
      _isPublic = value;
      notifyListeners();
    }
  }

  void togglePublic() {
    setPublic(!_isPublic);
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.toString().padLeft(1, '0');
    final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  void dispose() {
    _tts.stop();
  _posSub?.cancel();
  _durSub?.cancel();
  _stateSub?.cancel();
    _player.dispose();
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
      super.notifyListeners();
    });
  }
}
