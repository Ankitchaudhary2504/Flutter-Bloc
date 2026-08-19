import 'dart:async';
import '../api/auth_event_bus.dart';
import '../blocs/auth/auth_bloc.dart';
import 'common_widgets/common_snackbar.dart';

/// Bridges the API layer's [AuthEventBus] to [AuthBloc].
///
/// `api/` can't import a bloc (it must stay UI- and app-independent), and
/// [AuthBloc] shouldn't know about Dio. This one-way adapter is the seam:
/// [DioClient] reports "the token was rejected" on the bus, and this listener
/// turns it into an [AuthSessionExpired] event plus a user-facing snackbar.
/// The router's redirect does the actual navigation.
///
/// Call [attach] exactly once, right after `runApp()` in `main.dart`.
abstract final class SessionExpiryHandler {
  static StreamSubscription<void>? _subscription;

  /// Guards against a burst of parallel 401s (several requests in flight when
  /// the token dies) showing the snackbar over and over.
  static bool _handling = false;

  static void attach(AuthBloc authBloc) {
    _subscription ??= AuthEventBus.onSessionExpired.listen((_) {
      if (_handling) return;
      // Already signed out — nothing to do.
      if (!authBloc.state.isAuthenticated) return;

      _handling = true;
      try {
        authBloc.add(const AuthSessionExpired());
        CommonSnackbar.info(
          title: 'Session Expired',
          message: 'Please login again to continue.',
        );
      } finally {
        _handling = false;
      }
    });
  }

  /// Test-only teardown.
  static Future<void> detach() async {
    await _subscription?.cancel();
    _subscription = null;
    _handling = false;
  }
}
