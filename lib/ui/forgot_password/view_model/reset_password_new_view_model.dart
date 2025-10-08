import 'package:flutter/foundation.dart';
import 'package:agapai/data/services/auth_service.dart';

class ResetPasswordNewViewModel extends ChangeNotifier {
  final AuthService _authService;

  ResetPasswordNewViewModel({required AuthService authService})
      : _authService = authService;

  bool _isBusy = false;
  String? _error;
  bool get isBusy => _isBusy;
  String? get error => _error;

  void _setBusy(bool v) {
    if (_isBusy != v) {
      _isBusy = v;
      notifyListeners();
    }
  }

  void _setError(String? v) {
    if (_error != v) {
      _error = v;
      notifyListeners();
    }
  }

  Future<bool> submit(String pass, String confirm) async {
    if (pass.isEmpty || pass.length < 6) {
      _setError('Password must be at least 6 characters');
      return false;
    }
    if (pass != confirm) {
      _setError('Passwords do not match');
      return false;
    }

    _setError(null);
    _setBusy(true);

    try {
      await _authService.updatePassword(pass);
      // Sign out the user after successful password update for security
      await _authService.logOut();
      return true;
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
      return false;
    } finally {
      _setBusy(false);
    }
  }
}
