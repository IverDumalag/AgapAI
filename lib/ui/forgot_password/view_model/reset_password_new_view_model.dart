import 'package:flutter/foundation.dart';

class ResetPasswordNewViewModel extends ChangeNotifier {
  bool _isBusy = false;
  String? _error;
  bool get isBusy => _isBusy;
  String? get error => _error;

  void _setBusy(bool v){ if(_isBusy!=v){ _isBusy=v; notifyListeners(); }}

  Future<bool> submit(String pass, String confirm) async {
    if(pass.isEmpty || pass.length < 6){ _error='Password too short'; notifyListeners(); return false; }
    if(pass != confirm){ _error='Passwords do not match'; notifyListeners(); return false; }
    _error=null; _setBusy(true);
    try {
      await Future.delayed(const Duration(milliseconds: 700));
      return true; // Simulate success
    } catch(e){
      _error='Failed to reset password'; return false; }
    finally { _setBusy(false); }
  }
}
