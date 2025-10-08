import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:agapai/data/services/auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class VerifyViewModel extends ChangeNotifier {
  final AuthService _auth;
  final String email;

  VerifyViewModel({required this.email, required AuthService auth})
      : _auth = auth {
    _startResendTimer();
  }

  bool _isBusy = false;
  bool _hasError = false;
  String? _error;
  Timer? _resendTimer;
  int _resendCountdown = 120;
  bool _canResend = false;
  bool _resendSuccess = false;

  bool get isBusy => _isBusy;
  bool get hasError => _hasError;
  String? get error => _error;
  int get resendCountdown => _resendCountdown;
  bool get canResend => _canResend;
  bool get resendSuccess => _resendSuccess;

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
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      _error = 'Please enter a valid 6-digit code';
      setError(true);
      return false;
    }

    setError(false);
    _setBusy(true);
    _error = null;

    try {
      final response = await _auth.verifyOTP(email, code);
      if (response.user != null && response.session != null) {
        final metadata = response.user!.userMetadata;
        final username = metadata?['username'] as String?;
        final firstName = metadata?['first_name'] as String?;
        final lastName = metadata?['last_name'] as String?;

        if (username != null) {
          try {
            await _auth.createUserProfile(
              response.user!.id,
              response.user!.email!,
              username,
              firstName: firstName,
              lastName: lastName,
            );
            print('Profile created successfully during verification');
          } catch (profileError) {
            print('Profile creation failed: $profileError');
            // Don't fail the verification if profile creation fails,
            // but log it for debugging
          }
        } else {
          print('No username found in metadata');
        }

        // Sign out the user to prevent automatic login after verification
        // User should go to login screen to manually log in
        try {
          await _auth.logOut();
          print('User signed out after successful verification');
        } catch (signOutError) {
          print('Sign out after verification failed: $signOutError');
          // Don't fail the verification if sign out fails
        }

        return true;
      } else {
        _error = 'Verification failed';
        setError(true);
        return false;
      }
    } on AuthException catch (e) {
      print('AuthException during verification: ${e.message}');
      _error = e.message;
      setError(true);
      return false;
    } catch (e) {
      print('General error during verification: $e');
      _error = 'Unexpected error occurred';
      setError(true);
      return false;
    } finally {
      _setBusy(false);
      notifyListeners();
    }
  }

  Future<void> resendCode() async {
    if (!_canResend) return;

    try {
      _setBusy(true);
      setError(false); // Clear any existing errors
      _resendSuccess = false;
      await _auth.resendOTP(email);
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
      _error = 'Failed to resend code';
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
