
import 'dart:io';

class ScanDataService {
  static final ScanDataService _instance = ScanDataService._internal();
  factory ScanDataService() => _instance;
  ScanDataService._internal() {
    print('[ScanDataService] Singleton instance created');
  }

  String _currentSummary = '';
  File? _currentImage;
  
  String get currentSummary {
    print('[ScanDataService] Getting summary: "$_currentSummary" (length: ${_currentSummary.length})');
    return _currentSummary;
  }
  
  File? get currentImage {
    print('[ScanDataService] Getting image: ${_currentImage?.path ?? "null"}');
    return _currentImage;
  }
  
  void setSummary(String summary) {
    print('[ScanDataService] Setting summary: "$summary" (length: ${summary.length})');
    _currentSummary = summary;
    print('[ScanDataService] Summary stored successfully');
  }
  
  void setImage(File? image) {
    print('[ScanDataService] Setting image: ${image?.path ?? "null"}');
    _currentImage = image;
    print('[ScanDataService] Image stored successfully');
  }
  
  void setData(String summary, File? image) {
    print('[ScanDataService] Setting both summary and image');
    setSummary(summary);
    setImage(image);
  }
  
  void clearSummary() {
    print('[ScanDataService] Clearing summary');
    _currentSummary = '';
  }
  
  void clearImage() {
    print('[ScanDataService] Clearing image');
    _currentImage = null;
  }
  
  void clearAll() {
    print('[ScanDataService] Clearing all data');
    clearSummary();
    clearImage();
  }
}