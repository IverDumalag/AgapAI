import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:agapai/data/services/auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ResetPasswordCodeViewModel extends ChangeNotifier {
  final AuthService _auth;
  final String email;
  ResetPasswordCodeViewModel({required AuthService auth, required this.email})
      : _auth = auth {
    _startResendTimer();
  }

  bool _isBusy = false;
  bool _hasError = false;
  String? _error;
  Session? _session; // Store the session after successful verification
  Timer? _resendTimer;
  int _resendCountdown = 120;
  bool _canResend = false;
  bool _resendSuccess = false;

  bool get isBusy => _isBusy;
  bool get hasError => _hasError;
  String? get error => _error;
  Session? get session => _session;
  int get resendCountdown => _resendCountdown;
  bool get canResend => _canResend;
  bool get resendSuccess => _resendSuccess;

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
    if (!_canResend) return;

    try {
      _setBusy(true);
      setError(false); // Clear any existing errors
      _resendSuccess = false;
      await _auth.resendPasswordResetOTP(email);
      _resendSuccess = true;
      _startResendTimer(); // Restart the timer after successful resend

      // Auto-hide success message after 4 seconds
      Timer(const Duration(seconds: 4), () {
        if (_resendSuccess) {
          _resendSuccess = false;
          notifyListeners();
        }
      });

      notifyListeners();
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _resendSuccess = false;
      setError(true);
      notifyListeners();
    } finally {
      _setBusy(false);
    }
  }

  void _startResendTimer() {
    _canResend = false;
    _resendCountdown = 120;
    _resendSuccess = false;
    notifyListeners();

    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendCountdown > 0) {
        _resendCountdown--;
        notifyListeners();
      } else {
        _canResend = true;
        timer.cancel();
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    super.dispose();
  }
}
