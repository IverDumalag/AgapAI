import 'package:flutter/foundation.dart';
import 'package:agapai/data/services/auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LoginViewModel extends ChangeNotifier {
  final AuthService _auth;
  LoginViewModel(AuthService auth) : _auth = auth;

  String _email = '';
  String _password = '';
  bool _isBusy = false;
  String? _error;


  bool get isBusy => _isBusy;
  String? get error => _error;

  void setEmail(String value) {
    _email = value;
  }

  void setPassword(String value) {
    _password = value;
  }

  Future<bool> logIn() async {
    _isBusy = true;
    _error = null;
    notifyListeners();
    try {
      final response = await _auth.logIn(_email, _password);
      final ok = response.session != null;
      return ok;
    } on AuthException catch (e) {
      _error = e.message;
      return false;
    } catch (e) {
      _error = 'Unexpected error. Please try again';
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }
}
