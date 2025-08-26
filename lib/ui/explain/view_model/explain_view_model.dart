import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:just_audio/just_audio.dart';

class ExplainViewModel extends ChangeNotifier {
  final RecorderController recorderController = RecorderController();
  final AudioPlayer _audioPlayer = AudioPlayer();

  bool isRecording = false;
  bool isPaused = false;
  bool isPlaying = false;
  String? filePath;
  Duration elapsed = Duration.zero;

  Future<void> start() async {
    final hasPermission = await recorderController.checkPermission();
    if (!hasPermission) return;
    await recorderController.record();
    isRecording = true;
    isPaused = false;
    elapsed = Duration.zero;
    notifyListeners();
    _startTimer();
  }

  Future<void> pause() async {
    await recorderController.pause();
    isPaused = true;
    notifyListeners();
    _stopTimer();
  }

  Future<void> resume() async {
    await recorderController.record();
    isPaused = false;
    notifyListeners();
    _startTimer();
  }

  Future<void> stop() async {
    filePath = await recorderController.stop();
    isRecording = false;
    isPaused = false;
    notifyListeners();
    _stopTimer();
  }

  void reset() {
    isRecording = false;
    isPaused = false;
    filePath = null;
    elapsed = Duration.zero;
    recorderController.reset();
    _audioPlayer.stop();
    isPlaying = false;
    notifyListeners();
  }

  // Timer for elapsed time
  Duration _elapsedInternal = Duration.zero;
  Ticker? _timer;
  void _startTimer() {
    _elapsedInternal = elapsed;
    _timer?.dispose();
    _timer = Ticker(_onTick)..start();
  }

  void _stopTimer() {
    _timer?.dispose();
    _timer = null;
  }

  void _onTick(Duration d) {
    elapsed = _elapsedInternal + d;
    notifyListeners();
  }

  // Playback logic
  Future<void> playPlayback() async {
    if (filePath == null) return;
    await _audioPlayer.setFilePath(filePath!);
    await _audioPlayer.play();
    isPlaying = true;
    notifyListeners();
    _audioPlayer.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        isPlaying = false;
        notifyListeners();
      }
    });
  }

  Future<void> pausePlayback() async {
    await _audioPlayer.pause();
    isPlaying = false;
    notifyListeners();
  }

  Future<void> replayRecording() async {
    if (filePath == null) return;
    await _audioPlayer.stop();
    await _audioPlayer.setFilePath(filePath!);
    await _audioPlayer.seek(Duration.zero);
    await _audioPlayer.play();
    isPlaying = true;
    notifyListeners();
    _audioPlayer.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        isPlaying = false;
        notifyListeners();
      }
    });
  }

  // Simulate AI analysis
  Future<FeedbackModel> analyzeRecording() async {
    await Future.delayed(const Duration(seconds: 2));
    return FeedbackModel(
      score: 87,
      feedback: "Great job! You explained the main concepts clearly and gave relevant examples. Next time, try to elaborate a bit more on the relationships between ideas.",
    );
  }

  @override
  void dispose() {
    _timer?.dispose();
    recorderController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }
}

class FeedbackModel {
  final int score;
  final String feedback;
  FeedbackModel({required this.score, required this.feedback});
}