import 'package:flutter/foundation.dart';

class LoginViewModel extends ChangeNotifier {
  String _email = '';
  String _password = '';
  bool _isBusy = false;

  bool get isBusy => _isBusy;

  void setEmail(String value) {
    _email = value;
  }

  void setPassword(String value) {
    _password = value;
  }

  Future<bool> login() async {
    _isBusy = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 800));
    _isBusy = false;
    notifyListeners();
    // TODO: hook up real auth
    return _email.isNotEmpty && _password.isNotEmpty;
  }
}
