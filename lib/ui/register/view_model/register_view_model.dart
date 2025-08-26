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
  String _firstName = '';
  String _lastName = '';
  bool _isBusy = false;
  String? _error;

  bool get isBusy => _isBusy;
  String get email => _email;
  String get username => _username;
  String get firstName => _firstName;
  String get lastName => _lastName;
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

  void setFirstName(String value) {
  // Capitalize first letter, keep rest trimmed
  final v = value.trim();
  _firstName = v.isEmpty ? '' : v[0].toUpperCase() + v.substring(1);
  }

  void setLastName(String value) {
  final v = value.trim();
  _lastName = v.isEmpty ? '' : v[0].toUpperCase() + v.substring(1);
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

    if (_firstName.trim().isEmpty) {
      _error = 'First name is required';
      notifyListeners();
      return false;
    }

    if (_lastName.trim().isEmpty) {
      _error = 'Last name is required';
      notifyListeners();
      return false;
    }

    if (_firstName.length > 30) {
      _error = 'First name too long';
      notifyListeners();
      return false;
    }

    if (_lastName.length > 30) {
      _error = 'Last name too long';
      notifyListeners();
      return false;
    }

    _isBusy = true;
    _error = null;
    notifyListeners();
    
    try {
      final isAvailable = await _auth.isUsernameAvailable(_username);
      if (!isAvailable) {
        _error = 'Username is already taken';
        return false;
      }
  final response = await _auth.signUp(_email, _password, _username, firstName: _firstName, lastName: _lastName); 
     
      if (response.user != null) {
        // Optionally create profile row explicitly if not done via trigger
        try {
          await _auth.createUserProfile(response.user!.id, response.user!.email ?? _email, _username, firstName: _firstName, lastName: _lastName);
        } catch (e) {
          print('Profile creation error: $e');
        }
        return true;
      } else {
        _error = 'Failed to create account';
        return false;
      }
    } on AuthException catch (e) {
      _error = e.message;
      print(e.message);
      return false;
    } catch (e) {
      _error = 'Unexpected error occurred';
      print(e);
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }
}
