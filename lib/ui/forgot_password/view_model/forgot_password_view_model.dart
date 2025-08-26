import 'package:flutter/foundation.dart';
import 'package:agapai/data/services/auth_service.dart';

class ForgotPasswordViewModel extends ChangeNotifier {
  final AuthService _authService;

  ForgotPasswordViewModel({required AuthService authService})
      : _authService = authService;

  bool _isBusy = false;
  bool get isBusy => _isBusy;
  bool _sent = false;
  bool get sent => _sent;
  String? _error;
  String? get error => _error;

  void _setBusy(bool value) {
    if (_isBusy != value) {
      _isBusy = value;
      notifyListeners();
    }
  }

  void _setError(String? value) {
    if (_error != value) {
      _error = value;
      notifyListeners();
    }
  }

  Future<void> sendReset(String email) async {
    if (_isBusy) return;

    _setBusy(true);
    _setError(null);

    try {
      await _authService.sendPasswordResetEmail(email);
      _sent = true;
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
      _sent = false;
    } finally {
      _setBusy(false);
    }
  }

  void reset() {
    _sent = false;
    _setError(null);
    notifyListeners();
  }
}
