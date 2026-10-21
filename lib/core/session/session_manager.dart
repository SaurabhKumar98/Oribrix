import 'dart:async';

class SessionManager {
  final StreamController<void> _controller = StreamController<void>.broadcast();
  bool _isHandling = false;

  Stream<void> get sessionExpiredStream => _controller.stream;

  void notifySessionExpired() {
    if (_isHandling) return; // many parallel 401s -> logout only once
    _isHandling = true;
    if (!_controller.isClosed) _controller.add(null);
  }

  void resetHandlingFlag() => _isHandling = false;

  void dispose() => _controller.close();
}