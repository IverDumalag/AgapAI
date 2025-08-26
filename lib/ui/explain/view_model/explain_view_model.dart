import 'package:flutter/foundation.dart';
import 'package:agapai/services/ai_analyzer_service.dart';
import 'package:flutter/scheduler.dart';
import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:path/path.dart' as path;

class ExplainViewModel extends ChangeNotifier {
  final RecorderController recorderController = RecorderController();
  final AudioPlayer _audioPlayer = AudioPlayer();

  bool isRecording = false;
  bool isPaused = false;
  bool isPlaying = false;
  String? filePath;
  Duration elapsed = Duration.zero;

  ExplainViewModel() {
    _initializeRecorder();
  }

  Future<void> _initializeRecorder() async {
    try {
      // Set up the recorder with proper settings
      await recorderController.checkPermission();
      
      // Configure recorder settings
      recorderController
        ..androidEncoder = AndroidEncoder.aac
        ..androidOutputFormat = AndroidOutputFormat.mpeg4
        ..iosEncoder = IosEncoder.kAudioFormatMPEG4AAC
        ..sampleRate = 44100
        ..bitRate = 128000;
        
      print('[ExplainViewModel] Recorder initialized');
    } catch (e) {
      print('[ExplainViewModel] Error initializing recorder: $e');
    }
  }

  Future<void> start() async {
    try {
      final hasPermission = await recorderController.checkPermission();
      if (!hasPermission) {
        print('[ExplainViewModel] No recording permission');
        return;
      }
      
      // Get proper directory for audio files
      final directory = await getApplicationDocumentsDirectory();
      final audioDirectory = Directory('${directory.path}/audio');
      if (!await audioDirectory.exists()) {
        await audioDirectory.create(recursive: true);
      }
      
      // Generate unique filename
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'recording_$timestamp.m4a';
      final fullPath = path.join(audioDirectory.path, fileName);
      
      // Start recording with specific path
      await recorderController.record(path: fullPath);
      
      isRecording = true;
      isPaused = false;
      elapsed = Duration.zero;
      filePath = null; // Reset until recording is stopped
      
      print('[ExplainViewModel] Started recording to: $fullPath');
      
      notifyListeners();
      _startTimer();
    } catch (e) {
      print('[ExplainViewModel] Error starting recording: $e');
      isRecording = false;
      notifyListeners();
    }
  }

  Future<void> pause() async {
    try {
      await recorderController.pause();
      isPaused = true;
      notifyListeners();
      _stopTimer();
      print('[ExplainViewModel] Recording paused');
    } catch (e) {
      print('[ExplainViewModel] Error pausing recording: $e');
    }
  }

  Future<void> resume() async {
    try {
      await recorderController.record();
      isPaused = false;
      notifyListeners();
      _startTimer();
      print('[ExplainViewModel] Recording resumed');
    } catch (e) {
      print('[ExplainViewModel] Error resuming recording: $e');
    }
  }

  Future<void> stop() async {
    try {
      final recordedPath = await recorderController.stop();
      if (recordedPath != null) {
        filePath = recordedPath;
        print('[ExplainViewModel] Recording stopped. File saved at: $filePath');
        
        // Verify file exists
        final file = File(filePath!);
        if (await file.exists()) {
          final fileSize = await file.length();
          print('[ExplainViewModel] File exists. Size: $fileSize bytes');
        } else {
          print('[ExplainViewModel] Warning: File does not exist at path: $filePath');
        }
      } else {
        print('[ExplainViewModel] Warning: No file path returned from recorder');
      }
      
      isRecording = false;
      isPaused = false;
      notifyListeners();
      _stopTimer();
    } catch (e) {
      print('[ExplainViewModel] Error stopping recording: $e');
      isRecording = false;
      isPaused = false;
      notifyListeners();
      _stopTimer();
    }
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
    print('[ExplainViewModel] Reset completed');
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
    if (filePath == null) {
      print('[ExplainViewModel] No file to play');
      return;
    }
    
    try {
      final file = File(filePath!);
      if (!await file.exists()) {
        print('[ExplainViewModel] File does not exist: $filePath');
        return;
      }
      
      await _audioPlayer.setFilePath(filePath!);
      await _audioPlayer.play();
      isPlaying = true;
      notifyListeners();
      
      print('[ExplainViewModel] Started playback of: $filePath');
      
      _audioPlayer.playerStateStream.listen((state) {
        if (state.processingState == ProcessingState.completed) {
          isPlaying = false;
          notifyListeners();
          print('[ExplainViewModel] Playback completed');
        }
      });
    } catch (e) {
      print('[ExplainViewModel] Error playing audio: $e');
      isPlaying = false;
      notifyListeners();
    }
  }

  Future<void> pausePlayback() async {
    try {
      await _audioPlayer.pause();
      isPlaying = false;
      notifyListeners();
      print('[ExplainViewModel] Playback paused');
    } catch (e) {
      print('[ExplainViewModel] Error pausing playback: $e');
    }
  }

  Future<void> replayRecording() async {
    if (filePath == null) {
      print('[ExplainViewModel] No file to replay');
      return;
    }
    
    try {
      await _audioPlayer.stop();
      await _audioPlayer.setFilePath(filePath!);
      await _audioPlayer.seek(Duration.zero);
      await _audioPlayer.play();
      isPlaying = true;
      notifyListeners();
      
      print('[ExplainViewModel] Replaying: $filePath');
      
      _audioPlayer.playerStateStream.listen((state) {
        if (state.processingState == ProcessingState.completed) {
          isPlaying = false;
          notifyListeners();
        }
      });
    } catch (e) {
      print('[ExplainViewModel] Error replaying: $e');
      isPlaying = false;
      notifyListeners();
    }
  }

  // AI analysis
  Future<Map<String, dynamic>> analyzeRecordingWithApi({required String summaryText}) async {
    print('[ExplainViewModel] analyzeRecordingWithApi called');
    print('[ExplainViewModel] Summary text: $summaryText');
    print('[ExplainViewModel] Audio file path: $filePath');
    
    if (filePath == null) {
      print('[ExplainViewModel] No audio file path');
      return {'status': 'error', 'message': 'No audio file recorded'};
    }
    
    if (summaryText.isEmpty) {
      print('[ExplainViewModel] Empty summary text');
      return {'status': 'error', 'message': 'No summary text provided'};
    }
    
    try {
      // Verify file exists before sending
      final file = File(filePath!);
      if (!await file.exists()) {
        print('[ExplainViewModel] Audio file does not exist at: $filePath');
        return {'status': 'error', 'message': 'Audio file not found'};
      }
      
      final fileSize = await file.length();
      print('[ExplainViewModel] Audio file size: $fileSize bytes');
      
      if (fileSize == 0) {
        print('[ExplainViewModel] Audio file is empty');
        return {'status': 'error', 'message': 'Audio file is empty'};
      }
      
      final service = AiAnalyzerService();
      final result = await service.sendToaiService(
        audioFilePath: filePath!,
        summaryText: summaryText,
      );
      
      print('[ExplainViewModel] API call completed. Result: $result');
      return result;
    } catch (e, stackTrace) {
      print('[ExplainViewModel] Error in analyzeRecordingWithApi: $e');
      print('[ExplainViewModel] Stack trace: $stackTrace');
      return {
        'status': 'error', 
        'message': 'Failed to analyze recording: $e'
      };
    }
  }

  @override
  void dispose() {
    _timer?.dispose();
    recorderController.dispose();
    _audioPlayer.dispose();
    super.dispose();
    print('[ExplainViewModel] Disposed');
  }
}

class FeedbackModel {
  final int score;
  final String feedback;
  FeedbackModel({required this.score, required this.feedback});
}