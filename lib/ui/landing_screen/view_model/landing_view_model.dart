import 'package:flutter/foundation.dart';

class LandingViewModel extends ChangeNotifier {
  bool _isAnimating = false;
  bool get isAnimating => _isAnimating;

  void startAnimation() {
    if (_isAnimating) return;
    _isAnimating = true;
    notifyListeners();
  }
}
