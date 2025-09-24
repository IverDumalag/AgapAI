import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:agapai/services/nlp_summary_service.dart';

class ScanResultViewModel extends ChangeNotifier {
  final InputImage image;
  final TextRecognizer _recognizer = TextRecognizer();
  final NlpSummaryService _nlp = const NlpSummaryService();

  bool _loading = true;
  bool get isLoading => _loading;

  String? _error;
  String? get error => _error;

  String _rawText = '';
  String get rawText => _rawText;

  String _summary = '';
  String get summary => _summary;

  // TTS for summary
  final FlutterTts _tts = FlutterTts();
  bool _ttsInitialized = false;
  bool _ttsPlaying = false;
  bool get ttsPlaying => _ttsPlaying;

  // Keep track of whether this instance should be preserved
  bool _shouldPreserve = false;
  bool get shouldPreserve => _shouldPreserve;

  ScanResultViewModel(this.image) {
    print('[ScanResultViewModel] Constructor called');
    _process();
  }

Future<void> _process() async {
  try {
    print('[ScanResultViewModel] Starting OCR processing...');
    
    // Process image with proper error handling
    final result = await _recognizer.processImage(image).timeout(
      const Duration(seconds: 30),
      onTimeout: () => throw Exception('OCR processing timed out'),
    );
    
    _rawText = result.text;
    print('[ScanResultViewModel] OCR completed. Raw text: "$_rawText"');
    print('[ScanResultViewModel] Raw text length: ${_rawText.length}');

    if (_rawText.isEmpty) {
      _error = 'No text detected in image';
      _summary = '';
      print('[ScanResultViewModel] ERROR: No text detected');
    } else {
      // Try remote NLP summary first; fallback to local
      print('[ScanResultViewModel] Generating summary...');
      try {
        final remote = await _nlp.summarize(_rawText).timeout(
          const Duration(seconds: 15),
          onTimeout: () => null,
        );
        _summary = remote ?? _summarize(_rawText);
      } catch (e) {
        print('[ScanResultViewModel] NLP summary failed, using local: $e');
        _summary = _summarize(_rawText);
      }
      
      print('[ScanResultViewModel] Summary generated: "$_summary"');
      print('[ScanResultViewModel] Summary length: ${_summary.length}');
      print('[ScanResultViewModel] Summary first 100 chars: ${_summary.substring(0, _summary.length > 100 ? 100 : _summary.length)}');
    }
    
    await _initTts();
  } catch (e) {
    print('[ScanResultViewModel] Error during processing: $e');
    _error = 'Failed to process image: ${e.toString()}';
    _summary = '';
  } finally {
    _loading = false;
    print('[ScanResultViewModel] Final state - Loading: $_loading, Error: $_error, Summary: "$_summary"');
    notifyListeners();
  }
}

  Future<void> _initTts() async {
    try {
      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(0.48);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
      
      _tts.setStartHandler(() {
        _ttsPlaying = true;
        notifyListeners();
      });
      
      _tts.setCompletionHandler(() {
        _ttsPlaying = false;
        notifyListeners();
      });
      
      _tts.setCancelHandler(() {
        _ttsPlaying = false;
        notifyListeners();
      });
      
      _tts.setErrorHandler((msg) {
        print('[ScanResultViewModel] TTS Error: $msg');
        _ttsPlaying = false;
        notifyListeners();
      });
      
      _ttsInitialized = true;
      print('[ScanResultViewModel] TTS initialized successfully');
    } catch (e) {
      print('[ScanResultViewModel] TTS initialization error: $e');
      _ttsInitialized = false;
    }
  }

  Future<void> toggleTts() async {
    if (!_ttsInitialized || _summary.isEmpty) {
      print('[ScanResultViewModel] Cannot toggle TTS: initialized=$_ttsInitialized, summary empty=${_summary.isEmpty}');
      return;
    }
    
    try {
      if (_ttsPlaying) {
        await _tts.stop();
        print('[ScanResultViewModel] TTS stopped');
      } else {
        await _tts.speak(_summary);
        print('[ScanResultViewModel] TTS started');
      }
    } catch (e) {
      print('[ScanResultViewModel] TTS toggle error: $e');
      _ttsPlaying = false;
      notifyListeners();
    }
  }

  String _summarize(String text) {
    if (text.isEmpty) return '';
    print('[ScanResultViewModel] Performing local summarization...');
    // Basic extractive summarization:
    final sentences = text
        .replaceAll('\n', ' ')
        .split(RegExp(r'(?<=[.!?])\s+'))
        .where((s) => s.trim().split(' ').length > 3)
        .toList();
    if (sentences.isEmpty) {
      print('[ScanResultViewModel] No valid sentences found for summarization');
      return text.length > 200 ? text.substring(0, 200) + '...' : text;
    }
    final stop = <String>{
      'the','is','a','an','of','to','and','in','it','for','on','with','as','that','this',
      'at','by','from','be','or','are','was','were','can','if','we','you','your','our',
      'their','they','them','but','about','into','over','after','than','has','have','had',
      'been','being','do','does','did','will','would','could','should','may','might'
    };
    final freq = <String,int>{};
    final words = text.toLowerCase().split(RegExp(r'[^a-z0-9]+'));
    for (final w in words) {
      if (w.isEmpty || w.length < 3 || stop.contains(w)) continue;
      freq[w] = (freq[w] ?? 0) + 1;
    }
    if (freq.isEmpty) {
      print('[ScanResultViewModel] No significant words found, using first sentences');
      return sentences.take(2).join(' ');
    }
    double scoreSentence(String s) {
      final ws = s.toLowerCase().split(RegExp(r'[^a-z0-9]+'));
      if (ws.isEmpty) return 0;
      var score = 0.0;
      var count = 0;
      for (final w in ws) {
        if (w.length < 3 || stop.contains(w)) continue;
        final f = freq[w];
        if (f != null) {
          score += f;
          count++;
        }
      }
      return count > 0 ? score / count : 0;
    }
    final scored = [
      for (final s in sentences)
        MapEntry(s.trim(), scoreSentence(s))
    ].where((e) => e.value > 0).toList();
    if (scored.isEmpty) {
      print('[ScanResultViewModel] No sentences scored, using first sentences');
      return sentences.take(2).join(' ');
    }
    scored.sort((a,b) => b.value.compareTo(a.value));
    final numSentences = text.length > 1000 ? 5 : 3;
    final topSentences = scored.take(numSentences).map((e) => e.key).toList();
    topSentences.sort((a,b) => sentences.indexOf(a).compareTo(sentences.indexOf(b)));
    final wc = words.where((w) => w.isNotEmpty && w.length > 2).length;
    final summary = topSentences.join(' ');
    print('[ScanResultViewModel] Local summary created: ${summary.length} chars from ${text.length} chars');
    return summary + '\n\n(${sentences.length} sentences, ~$wc words)';
  }

  // Method to prepare for navigation (prevents disposal during navigation)
  void prepareForNavigation() {
    _shouldPreserve = true;
    // Stop TTS if playing
    if (_ttsPlaying) {
      _tts.stop();
    }
  }

  // Method to resume after returning from navigation
  void resumeAfterNavigation() {
    _shouldPreserve = false;
  }

  // Get data for passing to explain screen
  Map<String, dynamic> getDataForExplain() {
    return {
      'summary': _summary,
      'scanResultViewModel': this,
    };
  }

  @override
  void dispose() {
    print('[ScanResultViewModel] Disposing... shouldPreserve=$_shouldPreserve');
    
    if (!_shouldPreserve) {
      // Properly dispose of resources
      try {
        _recognizer.close();
        print('[ScanResultViewModel] TextRecognizer closed');
      } catch (e) {
        print('[ScanResultViewModel] Error closing TextRecognizer: $e');
      }
      
      try {
        _tts.stop();
        print('[ScanResultViewModel] TTS stopped');
      } catch (e) {
        print('[ScanResultViewModel] Error stopping TTS: $e');
      }
      
      print('[ScanResultViewModel] Resources cleaned up');
    } else {
      print('[ScanResultViewModel] Preserving resources for navigation');
    }
    
    super.dispose();
  }
}