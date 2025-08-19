import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

/// Simple OCR pipeline placeholder.
/// Responsibilities:
///  - Pick image (camera/gallery)
///  - Maintain loading / error / extracted text states
///  - Stub method to perform OCR (to be replaced with real integration)
class ScanViewModel extends ChangeNotifier {
  final ImagePicker _picker = ImagePicker();

  bool _isBusy = false;
  String? _error;
  String? _extractedText;
  File? _imageFile;

  bool get isBusy => _isBusy;
  String? get error => _error;
  String? get extractedText => _extractedText;
  File? get imageFile => _imageFile;

  void _setBusy(bool v) { if (_isBusy != v) { _isBusy = v; notifyListeners(); } }
  void _setError(String? e) { _error = e; notifyListeners(); }
  void _setImage(File? f) { _imageFile = f; notifyListeners(); }
  void _setText(String? t) { _extractedText = t; notifyListeners(); }

  Future<void> pickImage(ImageSource source) async {
    _setError(null);
    try {
      final picked = await _picker.pickImage(source: source);
      if (picked == null) return; // user canceled
      _setImage(File(picked.path));
      await performOcr();
    } catch (e) {
      _setError('Failed to pick image');
    }
  }

  Future<void> performOcr() async {
    final img = _imageFile;
    if (img == null) { _setError('No image selected'); return; }
    _setBusy(true);
    _setError(null);
    _setText(null);
    try {
      // Simulate OCR latency
      await Future.delayed(const Duration(seconds: 1));
      // Placeholder extracted text
      _setText('Sample extracted text from OCR for file: ${img.path.split('/').last}');
    } catch (e) {
      _setError('OCR failed');
    } finally {
      _setBusy(false);
    }
  }

  void clear() {
    _setImage(null);
    _setText(null);
    _setError(null);
  }
}
