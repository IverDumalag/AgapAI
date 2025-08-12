import 'package:flutter/foundation.dart';

class VerifyViewModel extends ChangeNotifier {
  VerifyViewModel({required this.email});

  final String email;
  bool _isBusy = false;
  bool _hasError = false;

  bool get isBusy => _isBusy;
  bool get hasError => _hasError;

  void _setBusy(bool value) {
    if (_isBusy != value) {
      _isBusy = value;
      notifyListeners();
    }
  }

  void setError(bool value) {
    if (_hasError != value) {
      _hasError = value;
      notifyListeners();
    }
  }

  Future<bool> verify(String code) async {
    // Must be exactly 6 digits
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      setError(true);
      return false;
    }

    setError(false);
    _setBusy(true);
    await Future.delayed(const Duration(milliseconds: 800));
    _setBusy(false);

    // Simulate success
    return true;
  }
}
