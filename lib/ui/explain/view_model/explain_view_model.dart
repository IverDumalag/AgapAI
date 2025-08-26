import 'dart:async';
import 'package:flutter/foundation.dart';
import 'dart:io';
import 'package:record/record.dart';
import 'package:audio_waveforms/audio_waveforms.dart';

class ExplainViewModel extends ChangeNotifier {
  final AudioRecorder _recorder = AudioRecorder();
  final PlayerController _playerController = PlayerController();
  PlayerController get playerController => _playerController;
  bool _isRecording = false;
  bool get isRecording => _isRecording;
  bool _isPaused = false; bool get isPaused => _isPaused;
  String? _filePath; String? get filePath => _filePath;
  Duration _elapsed = Duration.zero; Duration get elapsed => _elapsed;
  Timer? _ticker;

  Future<void> start() async {
    if (_isRecording) return;
  final hasPerm = await _recorder.hasPermission();
    if (!hasPerm) return; // TODO: expose error message if needed
    final tempPath = '${Directory.systemTemp.path}/explanation_${DateTime.now().millisecondsSinceEpoch}.m4a';
    await _recorder.start(
      const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 128000, sampleRate: 44100),
      path: tempPath,
    );
    _filePath = tempPath; // optimistic; will confirm on stop
    _isRecording = true;
    _isPaused = false;
    _elapsed = Duration.zero;
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      _elapsed += const Duration(seconds: 1);
      notifyListeners();
    });
    notifyListeners();
  }

  Future<void> pause() async {
    if (!_isRecording || _isPaused) return;
    await _recorder.pause();
    _isPaused = true;
    _ticker?.cancel();
    notifyListeners();
  }

  Future<void> resume() async {
    if (!_isRecording || !_isPaused) return;
    await _recorder.resume();
    _isPaused = false;
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      _elapsed += const Duration(seconds: 1);
      notifyListeners();
    });
    notifyListeners();
  }

  Future<void> stop() async {
    if (!_isRecording) return;
  final path = await _recorder.stop();
    _isRecording = false;
    _isPaused = false;
    _ticker?.cancel();
    _ticker = null;
    if (path != null) {
      _filePath = path;
      await _playerController.preparePlayer(path: path);
    }
    notifyListeners();
  }

  Future<void> playBack() async {
    if (_filePath == null) return;
    if (_playerController.playerState.isPlaying) {
      await _playerController.pausePlayer();
    } else {
  await _playerController.startPlayer();
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker?.cancel();
  _recorder.dispose();
    _playerController.dispose();
    super.dispose();
  }
}
