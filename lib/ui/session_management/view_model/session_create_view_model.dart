import 'package:flutter/foundation.dart';
import 'package:agapai/data/services/sessions_services.dart';
import 'package:agapai/data/services/session_history_services.dart';
import 'package:agapai/data/services/session_history_score_services.dart';
import 'package:agapai/data/services/categories_services.dart';
import 'package:agapai/domain/models/category_model.dart';
import 'package:agapai/domain/models/sessions_history_scores_model.dart';

class SessionCreateViewModel extends ChangeNotifier {
  final SessionsService _sessionsService = SessionsService();
  final SessionHistoryService _historyService = SessionHistoryService();
  final SessionHistoryScoreService _scoreService = SessionHistoryScoreService();
  final CategoriesService _categoriesService = CategoriesService();

  // Step tracking
  int _currentStep = 0;
  bool _isLoading = false;
  String? _error;

  // Session data
  String _sessionName = '';
  String _summaryText = '';
  int? _categoryId;
  String? _sessionImageUrl;
  bool _isPublic = false;

  // History data
  String _audioUrl = '';
  Duration _duration = Duration.zero;
  int _attemptNumber = 1;

  // Score data (1-100 scale)
  double _accuracy = 85.0;
  double _fluency = 85.0;
  double _coherence = 85.0;
  double _grammar = 85.0;
  double _vocab = 85.0;
  double _speakingRate = 85.0;
  String _feedbackText = '';

  // Categories
  List<CategoryModel> _categories = [];

  // Getters
  int get currentStep => _currentStep;
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<CategoryModel> get categories => _categories;

  // Session getters
  String get sessionName => _sessionName;
  String get summaryText => _summaryText;
  int? get categoryId => _categoryId;
  String? get sessionImageUrl => _sessionImageUrl;
  bool get isPublic => _isPublic;

  // History getters
  String get audioUrl => _audioUrl;
  Duration get duration => _duration;
  int get attemptNumber => _attemptNumber;

  // Score getters
  double get accuracy => _accuracy;
  double get fluency => _fluency;
  double get coherence => _coherence;
  double get grammar => _grammar;
  double get vocab => _vocab;
  double get speakingRate => _speakingRate;
  String get feedbackText => _feedbackText;

  double get overallScore => SessionHistoryScoreModel.calculateOverallScore(
        accuracy: accuracy,
        fluency: fluency,
        coherence: coherence,
        grammar: grammar,
        vocab: vocab,
      );

  /// Initialize - load categories
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      _categories = await _categoriesService.getAllCategories();
    } catch (e) {
      _error = 'Failed to load categories: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Session step setters
  void setSessionName(String value) {
    _sessionName = value;
    notifyListeners();
  }

  void setSummaryText(String value) {
    _summaryText = value;
    notifyListeners();
  }

  void setCategoryId(int? value) {
    _categoryId = value;
    notifyListeners();
  }

  void setSessionImageUrl(String? value) {
    _sessionImageUrl = value;
    notifyListeners();
  }

  void setIsPublic(bool value) {
    _isPublic = value;
    notifyListeners();
  }

  /// History step setters
  void setAudioUrl(String value) {
    _audioUrl = value;
    notifyListeners();
  }

  void setDuration(Duration value) {
    _duration = value;
    notifyListeners();
  }

  void setAttemptNumber(int value) {
    _attemptNumber = value;
    notifyListeners();
  }

  /// Score step setters
  void setAccuracy(double value) {
    _accuracy = value;
    notifyListeners();
  }

  void setFluency(double value) {
    _fluency = value;
    notifyListeners();
  }

  void setCoherence(double value) {
    _coherence = value;
    notifyListeners();
  }

  void setGrammar(double value) {
    _grammar = value;
    notifyListeners();
  }

  void setVocab(double value) {
    _vocab = value;
    notifyListeners();
  }

  void setSpeakingRate(double value) {
    _speakingRate = value;
    notifyListeners();
  }

  void setFeedbackText(String value) {
    _feedbackText = value;
    notifyListeners();
  }

  /// Navigation
  void nextStep() {
    if (_currentStep < 2) {
      _currentStep++;
      notifyListeners();
    }
  }

  void previousStep() {
    if (_currentStep > 0) {
      _currentStep--;
      notifyListeners();
    }
  }

  void goToStep(int step) {
    if (step >= 0 && step <= 2) {
      _currentStep = step;
      notifyListeners();
    }
  }

  /// Validation
  bool get canProceedFromStep0 =>
      _sessionName.trim().isNotEmpty &&
      _sessionName.length <= 50 &&
      _summaryText.trim().isNotEmpty &&
      _categoryId != null;

  bool get canProceedFromStep1 =>
      _audioUrl.trim().isNotEmpty && _duration.inSeconds > 0;

  bool get canCreateSession =>
      canProceedFromStep0 &&
      canProceedFromStep1 &&
      _accuracy >= 1 &&
      _accuracy <= 100 &&
      _fluency >= 1 &&
      _fluency <= 100 &&
      _coherence >= 1 &&
      _coherence <= 100 &&
      _grammar >= 1 &&
      _grammar <= 100 &&
      _vocab >= 1 &&
      _vocab <= 100;

  /// Create complete session with history and scores
  Future<bool> createCompleteSession() async {
    if (!canCreateSession) {
      _error = 'Please fill in all required fields';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // 1. Create session
      final session = await _sessionsService.createSession(
        sessionName: _sessionName,
        summaryText: _summaryText,
        categoryId: _categoryId!,
        sessionImageUrl: _sessionImageUrl,
        isPublic: _isPublic,
      );

      if (session == null) {
        throw Exception('Failed to create session');
      }

      // 2. Create session history
      final history = await _historyService.createSessionHistory(
        sessionId: session.sessionId,
        attemptNumber: _attemptNumber,
        audioUrl: _audioUrl,
        duration: _duration,
      );

      if (history == null) {
        throw Exception('Failed to create session history');
      }

      // 3. Create session scores
      final score = await _scoreService.createScore(
        historyId: history.historyId,
        accuracy: _accuracy,
        fluency: _fluency,
        coherence: _coherence,
        grammar: _grammar,
        vocab: _vocab,
        overallScore: overallScore,
        speakingRate: _speakingRate,
        feedbackText: _feedbackText,
      );

      if (score == null) {
        throw Exception('Failed to create session scores');
      }

      return true;
    } catch (e) {
      _error = 'Failed to create session: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Reset form
  void reset() {
    _currentStep = 0;
    _sessionName = '';
    _summaryText = '';
    _categoryId = null;
    _sessionImageUrl = null;
    _isPublic = false;
    _audioUrl = '';
    _duration = Duration.zero;
    _attemptNumber = 1;
    _accuracy = 0.0;
    _fluency = 0.0;
    _coherence = 0.0;
    _grammar = 0.0;
    _vocab = 0.0;
    _speakingRate = 0.0;
    _feedbackText = '';
    _error = null;
    notifyListeners();
  }
}
