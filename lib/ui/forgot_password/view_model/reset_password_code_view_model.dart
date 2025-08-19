import 'package:flutter/foundation.dart';
import 'package:agapai/data/services/auth_service.dart';

class ResetPasswordCodeViewModel extends ChangeNotifier {
  final AuthService _auth;
  final String email;
  ResetPasswordCodeViewModel({required AuthService auth, required this.email}) : _auth = auth;

  bool _isBusy = false;
  bool _hasError = false;
  String? _error;
  bool get isBusy => _isBusy;
  bool get hasError => _hasError;
  String? get error => _error;

  void _setBusy(bool v){ if(_isBusy!=v){ _isBusy=v; notifyListeners(); }}
  void setError(bool v){ if(_hasError!=v){ _hasError=v; notifyListeners(); }}

  Future<bool> verify(String code) async {
    // Accept exactly 6 digits
    if(!RegExp(r'^\d{6}$').hasMatch(code)) { _error='Enter 6-digit code'; setError(true); return false; }
    setError(false); _setBusy(true); _error=null;
    try {
      // Simulate backend verification (replace with real call)
      await Future.delayed(const Duration(milliseconds: 600));
      return true;
    } catch(e){
      _error='Failed to verify code'; setError(true); return false;
    } finally { _setBusy(false); }
  }

  Future<void> resend() async {
    try { await _auth.resendOTP(email); } catch(_) { /* ignore for simulation */ }
  }
}
