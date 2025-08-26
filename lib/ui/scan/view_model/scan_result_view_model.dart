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

  ScanResultViewModel(this.image) {
    _process();
  }

  Future<void> _process() async {
    try {
      final result = await _recognizer.processImage(image);
  _rawText = result.text;
  // Try remote NLP summary first; fallback to local
  final remote = await _nlp.summarize(_rawText);
  _summary = remote ?? _summarize(_rawText);
      await _initTts();
    } catch (e) {
      _error = 'OCR failed';
    } finally {
      _loading = false;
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
      _ttsInitialized = true;
    } catch (_) {
      // ignore init errors
    }
  }

  Future<void> toggleTts() async {
    if (!_ttsInitialized || _summary.isEmpty) return;
    if (_ttsPlaying) {
      await _tts.stop();
    } else {
      await _tts.speak(_summary);
    }
  }

  String _summarize(String text) {
    if (text.isEmpty) return '';
    // Basic extractive summarization:
    // 1. Split into sentences
    final sentences = text
        .replaceAll('\n', ' ')
        .split(RegExp(r'(?<=[.!?])\s+'))
        .where((s) => s.trim().split(' ').length > 3)
        .toList();
    if (sentences.isEmpty) return '';

    // 2. Build word frequency ignoring common stopwords
    final stop = <String>{
      'the','is','a','an','of','to','and','in','it','for','on','with','as','that','this','at','by','from','be','or','are','was','were','can','if','we','you','your','our','their','they','them','but','about','into','over','after','than'
    };
    final freq = <String,int>{};
    final words = text.toLowerCase().split(RegExp(r'[^a-z0-9]+'));
    for (final w in words) {
      if (w.isEmpty || stop.contains(w)) continue;
      freq[w] = (freq[w] ?? 0) + 1;
    }
    if (freq.isEmpty) return sentences.take(2).join(' ');

    // 3. Score sentences
    double scoreSentence(String s) {
      final ws = s.toLowerCase().split(RegExp(r'[^a-z0-9]+'));
      if (ws.isEmpty) return 0;
      var score = 0.0;
      for (final w in ws) {
        final f = freq[w];
        if (f != null) score += f;
      }
      return score / ws.length; // normalize
    }
    final scored = [for (final s in sentences) MapEntry(s.trim(), scoreSentence(s))];
    scored.sort((a,b) => b.value.compareTo(a.value));
    final topSentences = scored.take(3).map((e) => e.key).toList();
    // Preserve original order for readability
    topSentences.sort((a,b) => sentences.indexOf(a).compareTo(sentences.indexOf(b)));

    final wc = words.where((w) => w.isNotEmpty).length;
    return topSentences.join(' ') + '\n\n(${sentences.length} sentences, ~$wc words)';
  }

  @override
  void dispose() {
    _recognizer.close();
  _tts.stop();
    super.dispose();
  }
}
