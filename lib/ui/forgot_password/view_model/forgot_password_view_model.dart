import 'package:flutter/foundation.dart';

class ForgotPasswordViewModel extends ChangeNotifier {
  bool _isBusy = false;
  bool get isBusy => _isBusy;
  bool _sent = false;
  bool get sent => _sent;

  Future<void> sendReset(String email) async {
    if (_isBusy) return;
    _isBusy = true;
    notifyListeners();
    try {
      await Future.delayed(const Duration(milliseconds: 800));
      _sent = true;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  void reset() {
    _sent = false;
    notifyListeners();
  }
}
