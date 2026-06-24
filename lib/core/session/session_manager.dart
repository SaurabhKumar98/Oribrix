import 'dart:async';

class SessionManager {
  final StreamController<void>
      _sessionExpiredController =
      StreamController<void>.broadcast();

  Stream<void> get sessionExpiredStream =>
      _sessionExpiredController.stream;

  Future<void> notifySessionExpired() async {
    if (!_sessionExpiredController.isClosed) {
      _sessionExpiredController.add(null);
    }
  }
  void dispose() {
    _sessionExpiredController.close();
  }
}