import 'package:flutter/foundation.dart';

class CheckMailViewModel extends ChangeNotifier {
  CheckMailViewModel();

  bool _isBusy = false;
  bool get isBusy => _isBusy;

  void _setBusy(bool value) {
    if (_isBusy != value) {
      _isBusy = value;
      notifyListeners();
    }
  }

  Future<void> openEmailApp() async {
    // TODO: integrate url_launcher to open the default mail app
    _setBusy(true);
    await Future.delayed(const Duration(milliseconds: 400));
    _setBusy(false);
  }
}
