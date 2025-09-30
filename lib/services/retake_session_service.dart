class RetakeSessionService {
  static final RetakeSessionService _instance =
      RetakeSessionService._internal();
  factory RetakeSessionService() => _instance;
  RetakeSessionService._internal();

  String? _sessionId;
  String? _sessionTitle;
  String? _sessionContent;

  void setRetakeSession({
    required String sessionId,
    required String sessionTitle,
    required String sessionContent,
  }) {
    _sessionId = sessionId;
    _sessionTitle = sessionTitle;
    _sessionContent = sessionContent;
    print(
        'RetakeSessionService: Stored retake session - ID: $sessionId, Title: $sessionTitle');
  }

  String? get sessionId => _sessionId;
  String? get sessionTitle => _sessionTitle;
  String? get sessionContent => _sessionContent;

  bool get hasRetakeSession => _sessionId != null && _sessionContent != null;

  void clearRetakeSession() {
    _sessionId = null;
    _sessionTitle = null;
    _sessionContent = null;
    print('RetakeSessionService: Cleared retake session');
  }
}
