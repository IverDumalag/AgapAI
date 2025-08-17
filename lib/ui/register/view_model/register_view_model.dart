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
    _isBusy = true;
    _error = null;
    notifyListeners();
    try{
      // final isAvailable = await _auth.isUsernameAvailable(_username);
      // if (!isAvailable) {
      //   _error = 'Username is already taken';
      //   return false;
      // }
      final response = await _auth.signUp(_email, _password, _username);
      final ok = response.user != null;
      return ok;
    } on AuthException catch (e){
      _error = e.message;
      return false;
    } catch (e){
      _error = e.toString();
      print(_error);
      return false;
    } finally{
      _isBusy = false;
      notifyListeners();
    }
  }
}
