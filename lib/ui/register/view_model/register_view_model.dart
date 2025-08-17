import 'package:flutter/foundation.dart';
import 'package:agapai/data/services/auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RegisterViewModel extends ChangeNotifier {
  final AuthService _auth;
  RegisterViewModel(AuthService auth): _auth = auth;
  String _email = '';
  String _password = '';
  String _username = '';
  String _confirmPassword = '';
  bool _isBusy = false;
  String? _error;

  bool get isBusy => _isBusy;
  String get email => _email;
  String get username => _username;
  String? get error => _error;

  void setEmail(String value) {
    _email = value;
  }

  void setPassword(String value) {
    _password = value;
  }

  void setUsername(String value) {
    _username = value;
  }

  void setConfirmPassword(String value) {
    _confirmPassword = value;
  }

  Future<bool> register() async {
    if (_password != _confirmPassword) {
      _error = 'Passwords do not match';
      notifyListeners();
      return false;
    }

    if (_username.length < 3) {
      _error = 'Username must be at least 3 characters';
      notifyListeners();
      return false;
    }

    _isBusy = true;
    _error = null;
    notifyListeners();
    
    try {
      // Check if username is available first
      final isAvailable = await _auth.isUsernameAvailable(_username);
      if (!isAvailable) {
        _error = 'Username is already taken';
        return false;
      }

      // Sign up with email confirmation required
      final response = await _auth.signUp(_email, _password, _username);
      
      // For email confirmation flow, user is created but session might be null
      if (response.user != null) {
        return true; // Success - user created, needs to verify email
      } else {
        _error = 'Failed to create account';
        return false;
      }
    } on AuthException catch (e) {
      _error = e.message;
      return false;
    } catch (e) {
      _error = 'Unexpected error occurred';
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }
}
