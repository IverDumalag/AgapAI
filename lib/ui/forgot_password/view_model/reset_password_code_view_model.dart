import 'package:flutter/foundation.dart';
import 'package:agapai/data/services/auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ResetPasswordCodeViewModel extends ChangeNotifier {
  final AuthService _auth;
  final String email;
  ResetPasswordCodeViewModel({required AuthService auth, required this.email})
      : _auth = auth;

  bool _isBusy = false;
  bool _hasError = false;
  String? _error;
  Session? _session; // Store the session after successful verification

  bool get isBusy => _isBusy;
  bool get hasError => _hasError;
  String? get error => _error;
  Session? get session => _session;

  void _setBusy(bool v) {
    if (_isBusy != v) {
      _isBusy = v;
      notifyListeners();
    }
  }

  void setError(bool v) {
    if (_hasError != v) {
      _hasError = v;
      notifyListeners();
    }
  }

  Future<bool> verify(String code) async {
    // Accept exactly 6 digits
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      _error = 'Enter 6-digit code';
      setError(true);
      return false;
    }

    setError(false);
    _setBusy(true);
    _error = null;

    try {
      final response = await _auth.verifyPasswordResetOTP(email, code);
      if (response.session != null) {
        _session = response.session;
        return true;
      } else {
        _error = 'Invalid verification code';
        setError(true);
        return false;
      }
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      setError(true);
      return false;
    } finally {
      _setBusy(false);
    }
  }

  Future<void> resend() async {
    try {
      await _auth.resendPasswordResetOTP(email);
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      setError(true);
    }
  }
}
