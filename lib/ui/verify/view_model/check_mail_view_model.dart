import 'package:flutter/foundation.dart';

class CheckMailViewModel extends ChangeNotifier {
	bool _isBusy = false;
	bool get isBusy => _isBusy;

	Future<void> openEmailApp() async {
		if (_isBusy) return;
		_isBusy = true;
		notifyListeners();
		try {
			await Future.delayed(const Duration(milliseconds: 400));
		} finally {
			_isBusy = false;
			notifyListeners();
		}
	}
}
