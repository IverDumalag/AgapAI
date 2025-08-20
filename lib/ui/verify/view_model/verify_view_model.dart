import 'package:flutter/foundation.dart';
import 'package:agapai/data/services/auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class VerifyViewModel extends ChangeNotifier {
  final AuthService _auth;
  final String email;

  VerifyViewModel({required this.email, required AuthService auth})
      : _auth = auth;

  bool _isBusy = false;
  bool _hasError = false;
  String? _error;

  bool get isBusy => _isBusy;
  bool get hasError => _hasError;
  String? get error => _error;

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
    try {
      await _auth.resendOTP(email);
    } catch (e) {
      _error = 'Failed to resend code';
      setError(true);
      notifyListeners();
    }
  }
}
