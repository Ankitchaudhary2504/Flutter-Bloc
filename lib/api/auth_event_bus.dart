import 'dart:async';

/// Fired by [DioClient] when an *authenticated* request comes back 401 —
/// i.e. the stored token was rejected (expired/revoked). A presentation-layer
/// listener (see `helpers/session_expiry_handler.dart`, wired in `main.dart`)
/// subscribes, clears the session and routes to login.
///
/// Pure Dart, no Flutter imports — keeps `api/` free of routing/UI concerns.
class AuthEventBus {
  AuthEventBus._();

  static final _controller = StreamController<void>.broadcast();

  static Stream<void> get onSessionExpired => _controller.stream;

  static void reportSessionExpired() => _controller.add(null);
}
