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
  
  // Throttle configuration - separate for different update types
  static const _progressThrottleMs = 50; // More frequent for smooth slider
  static const _timeThrottleMs = 100; // Update time labels 10 times per second
  DateTime _lastProgressNotify = DateTime.fromMillisecondsSinceEpoch(0);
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
      _title = 'Study Topic #$sessionId';
      final idx = int.tryParse(sessionId) ?? 0;
      const subjects = ['Physics', 'Math', 'English', 'Chemistry', 'Biology', 'History'];
      _category = subjects[idx % subjects.length];
      
      // Long sample text for testing scrolling
      _content = '''This comprehensive study session covers fundamental concepts in $_category that are essential for academic success. The material has been carefully curated to provide a thorough understanding of key principles and their practical applications.

Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur.

Key Learning Objectives:
• Understanding core theoretical frameworks and their historical development
• Analyzing complex problems using systematic approaches
• Developing critical thinking skills through practical exercises
• Mastering essential terminology and conceptual vocabulary
• Building connections between abstract concepts and real-world applications

The session begins with an exploration of foundational theories that have shaped our understanding of $_category. These principles serve as building blocks for more advanced concepts introduced later in the curriculum. Students will engage with interactive examples that demonstrate how theoretical knowledge translates into practical problem-solving skills.

Sed ut perspiciatis unde omnis iste natus error sit voluptatem accusantium doloremque laudantium, totam rem aperiam, eaque ipsa quae ab illo inventore veritatis et quasi architecto beatae vitae dicta sunt explicabo. Nemo enim ipsam voluptatem quia voluptas sit aspernatur aut odit aut fugit, sed quia consequuntur magni dolores eos qui ratione voluptatem sequi nesciunt.

Throughout this session, emphasis is placed on developing a deep, intuitive understanding rather than mere memorization. Each concept is presented with multiple examples and visual aids to accommodate different learning styles. Regular checkpoint questions help reinforce key ideas and identify areas that may require additional review.

Advanced Topics Covered:
• Quantum mechanical principles and their applications in modern technology
• Statistical analysis methods for research and data interpretation
• Interdisciplinary connections with related fields of study
• Current research trends and emerging developments
• Practical laboratory techniques and experimental design

Neque porro quisquam est, qui dolorem ipsum quia dolor sit amet, consectetur, adipisci velit, sed quia non numquam eius modi tempora incidunt ut labore et dolore magnam aliquam quaerat voluptatem. Ut enim ad minima veniam, quis nostrum exercitationem ullam corporis suscipit laboriosam, nisi ut aliquid ex ea commodi consequatur?

The material presented here represents years of pedagogical refinement, incorporating feedback from thousands of students and educators. Each section has been optimized for clarity and comprehension, with complex ideas broken down into manageable components that build upon one another logically.

Important Formulas and Equations:
• E = mc² (Energy-mass equivalence)
• F = ma (Newton's second law)
• PV = nRT (Ideal gas law)
• ∆G = ∆H - T∆S (Gibbs free energy)

At vero eos et accusamus et iusto odio dignissimos ducimus qui blanditiis praesentium voluptatum deleniti atque corrupti quos dolores et quas molestias excepturi sint occaecati cupiditate non provident, similique sunt in culpa qui officia deserunt mollitia animi, id est laborum et dolorum fuga.

This session concludes with a comprehensive review section that synthesizes all covered material, highlighting interconnections between topics and providing strategies for long-term retention. Students are encouraged to actively engage with the content through practice problems and self-assessment exercises.

Remember: True mastery comes from consistent practice and application. Use this session as a foundation for continued learning and exploration in $_category.''';

      // Derive a stable pseudo rating from id for now (deterministic)
      _rating = ((idx % 11) + 2) / 12; // yields variety between ~0.16 and ~1.0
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
      const sampleUrl = 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3';
      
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
          final newProgress = _audioPosition.inMilliseconds / _audioDuration.inMilliseconds;
          _audioProgress = newProgress.clamp(0.0, 1.0);
          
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
          _immediateNotify();
        } else {
          _audioPlaying = state.playing && !_audioBuffering;
        }
        
        // Notify if state changed
        if (wasPlaying != _audioPlaying || wasBuffering != _audioBuffering) {
          _immediateNotify();
        }
      });

      // Load the audio
      final dur = await _player.setUrl(sampleUrl);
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
      _tts.speak(_content);
    }
  }

  void toggleAudio() async {
    if (!_audioPrepared) return;
    
    try {
      if (_audioPlaying) {
        await _player.pause();
      } else {
        // If at the end, restart from beginning
        if (_audioProgress >= 0.99) {
          await _player.seek(Duration.zero);
          _audioProgress = 0;
          _audioPosition = Duration.zero;
        }
        await _player.play();
      }
      // State will be updated by the playerStateStream listener
    } catch (e) {
      print('Error toggling audio: $e');
    }
  }

  void seekAudio(double value) async {
    if (!_audioPrepared || _audioDuration == Duration.zero) return;
    
    _audioProgress = value.clamp(0.0, 1.0);
    final target = Duration(milliseconds: (_audioDuration.inMilliseconds * _audioProgress).round());
    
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

  // Original throttled notification for compatibility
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
    _updateTimer?.cancel();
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
      if (hasListeners) {
        notifyListeners();
      }
    });
  }
}