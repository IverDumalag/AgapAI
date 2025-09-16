import 'package:flutter/foundation.dart';

class SessionDataService extends ChangeNotifier {
  Map<String, dynamic>? _sessionData;

  void setSessionData(Map<String, dynamic> data) {
    _sessionData = data;
    notifyListeners();
  }

  Map<String, dynamic>? get sessionData => _sessionData;
  double get overallLearningScore => _sessionData?['overall_learning_score'] ?? 0.0;
}
