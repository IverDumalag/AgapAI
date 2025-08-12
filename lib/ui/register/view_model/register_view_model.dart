import 'package:flutter/foundation.dart';

class RegisterViewModel extends ChangeNotifier {
  String _email = '';
  String _password = '';
  String _username = '';
  String _confirmPassword = '';
  bool _isBusy = false;

  bool get isBusy => _isBusy;
  String get email => _email;
  String get username => _username;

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
    notifyListeners();
    await Future.delayed(const Duration(seconds: 1));
    _isBusy = false;
    notifyListeners();
    // TODO: hook up real registration
    final valid = _email.isNotEmpty &&
        _password.isNotEmpty &&
        _username.isNotEmpty &&
        _confirmPassword == _password;
    return valid;
  }
}
