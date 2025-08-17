import 'package:flutter/foundation.dart';
import 'package:agapai/data/services/auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class VerifyViewModel extends ChangeNotifier {
  final AuthService _auth;
  final String email;
  
  VerifyViewModel({required this.email, required AuthService auth}) : _auth = auth;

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
    // Must be exactly 6 digits
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      _error = 'Please enter a valid 6-digit code';
      setError(true);
      return false;
    }

    setError(false);
    _setBusy(true);
    _error = null;
    
    try {
      print('Verifying OTP for email: $email with code: $code');
      final response = await _auth.verifyOTP(email, code);
      
      print('OTP Response - User: ${response.user?.id}');
      print('OTP Response - Session: ${response.session != null}');
      print('OTP Response - UserMetadata: ${response.user?.userMetadata}');
      
      if (response.user != null && response.session != null) {

        final username = response.user!.userMetadata?['username'] as String?;
        print('Username from metadata: $username');
        
        if (username != null) {
          print('Creating profile for user: ${response.user!.id} with username: $username');
          try {
            await _auth.createUserProfile(
              response.user!.id,
              response.user!.email!,
              username,
            );
            print('Profile created successfully!');
          } catch (profileError) {
            print('Profile creation failed: $profileError');
            // Don't fail the verification if profile creation fails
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
