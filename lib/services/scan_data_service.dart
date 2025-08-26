
class ScanDataService {
  static final ScanDataService _instance = ScanDataService._internal();
  factory ScanDataService() => _instance;
  ScanDataService._internal() {
    print('[ScanDataService] Singleton instance created');
  }

  String _currentSummary = '';
  
  String get currentSummary {
    print('[ScanDataService] Getting summary: "$_currentSummary" (length: ${_currentSummary.length})');
    return _currentSummary;
  }
  
  void setSummary(String summary) {
    print('[ScanDataService] Setting summary: "$summary" (length: ${summary.length})');
    _currentSummary = summary;
    print('[ScanDataService] Summary stored successfully');
  }
  
  void clearSummary() {
    print('[ScanDataService] Clearing summary');
    _currentSummary = '';
  }
}