import 'package:flutter/foundation.dart';
import 'package:agapai/services/assessment_service.dart';
import 'package:agapai/services/audio_converter.dart';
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
      
      // Configure recorder settings for MP3 output
      recorderController
        ..androidEncoder = AndroidEncoder.aac  // AAC is widely supported, will convert to MP3 compatible
        ..androidOutputFormat = AndroidOutputFormat.mpeg4
        ..iosEncoder = IosEncoder.kAudioFormatMPEG4AAC
        ..sampleRate = 44100
        ..bitRate = 128000;
        
      debugPrint('[ExplainViewModel] Recorder configured for MP3-compatible output:');
      debugPrint('  - Android encoder: AAC');
      debugPrint('  - Android output format: MPEG4');
      debugPrint('  - iOS encoder: MPEG4AAC');
      debugPrint('  - Sample rate: 44100 Hz');
      debugPrint('  - Bit rate: 128000 bps');
        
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
      
      // Generate unique filename with MP3 extension
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'recording_$timestamp.mp3';
      final fullPath = path.join(audioDirectory.path, fileName);
      
      debugPrint('[ExplainViewModel] Recording file details:');
      debugPrint('  - Timestamp: $timestamp');
      debugPrint('  - Filename: $fileName');
      debugPrint('  - Full path: $fullPath');
      debugPrint('  - Audio directory exists: ${await audioDirectory.exists()}');
      
      // Start recording with specific path
      debugPrint('[ExplainViewModel] Starting recording...');
      await recorderController.record(path: fullPath);
      debugPrint('[ExplainViewModel] Recording started successfully');
      
      isRecording = true;
      isPaused = false;
      elapsed = Duration.zero;
      filePath = null; // Reset until recording is stopped
      
      debugPrint('[ExplainViewModel] ✅ Recording started to: $fullPath');
      debugPrint('[ExplainViewModel] State updated: isRecording=$isRecording, isPaused=$isPaused');
      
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
      debugPrint('[ExplainViewModel] Stopping recording...');
      final recordedPath = await recorderController.stop();
      debugPrint('[ExplainViewModel] Recorder stop() returned: $recordedPath');
      
      if (recordedPath != null) {
        filePath = recordedPath;
        debugPrint('[ExplainViewModel] ✅ Recording stopped successfully');
        debugPrint('[ExplainViewModel] File saved at: $filePath');
        
        // Verify file exists and get details
        final file = File(filePath!);
        final fileExists = await file.exists();
        debugPrint('[ExplainViewModel] File exists check: $fileExists');
        
        if (fileExists) {
          final fileSize = await file.length();
          final fileName = file.path.split('/').last;
          debugPrint('[ExplainViewModel] ✅ File verified successfully:');
          debugPrint('  - File name: $fileName');
          debugPrint('  - File size: $fileSize bytes (${(fileSize / 1024).toStringAsFixed(2)} KB)');
          debugPrint('  - File extension: ${fileName.split('.').last.toUpperCase()}');
          debugPrint('  - Full path: ${file.path}');
          
          // Convert to MP3 if needed
          debugPrint('[ExplainViewModel] Converting audio to MP3 format...');
          final convertedFile = await AudioConverter.convertToMp3(file);
          if (convertedFile != null) {
            filePath = convertedFile.path;
            debugPrint('[ExplainViewModel] ✅ Audio converted to MP3: $filePath');
          } else {
            debugPrint('[ExplainViewModel] ⚠️ Audio conversion failed, using original file');
          }
        } else {
          debugPrint('[ExplainViewModel] ❌ WARNING: File does not exist at path: $filePath');
        }
      } else {
        debugPrint('[ExplainViewModel] ❌ WARNING: No file path returned from recorder.stop()');
      }
      
      isRecording = false;
      isPaused = false;
      debugPrint('[ExplainViewModel] Recording state updated: isRecording=$isRecording, isPaused=$isPaused');
      notifyListeners();
      _stopTimer();
    } catch (e, stackTrace) {
      debugPrint('[ExplainViewModel] ❌ Error stopping recording:');
      debugPrint('[ExplainViewModel] Error type: ${e.runtimeType}');
      debugPrint('[ExplainViewModel] Error message: $e');
      debugPrint('[ExplainViewModel] Stack trace: $stackTrace');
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

  // Assessment analysis using new API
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
      
      // Use the new assessment service
      final assessmentService = AssessmentService();
      final result = await assessmentService.assessAudio(
        audioFile: file,
        summary: summaryText,
      );
      
      if (result != null) {
        print('[ExplainViewModel] Assessment completed successfully');
        return {
          'status': 'success',
          'assessmentResult': result,
          'audioFile': file,
          'summary': summaryText,
        };
      } else {
        print('[ExplainViewModel] Assessment failed - null result');
        return {'status': 'error', 'message': 'Assessment analysis failed'};
      }
    } catch (e, stackTrace) {
      print('[ExplainViewModel] Error in analyzeRecordingWithApi: $e');
      print('[ExplainViewModel] Stack trace: $stackTrace');
      return {
        'status': 'error', 
        'message': 'Failed to analyze recording: $e'
      };
    }
  }

  // Get the audio file for external use
  File? getAudioFile() {
    if (filePath == null) return null;
    final file = File(filePath!);
    return file.existsSync() ? file : null;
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