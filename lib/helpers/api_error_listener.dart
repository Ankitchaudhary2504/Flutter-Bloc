import 'dart:async';
import '../api/api_error_bus.dart';
import '../api/api_exceptions.dart';
import 'common_widgets/common_snackbar.dart';

/// Subscribes to [ApiErrorBus] and shows a snackbar for every non-silent
/// API error, so repositories/blocs don't each need to do this
/// themselves. This is the ONE place that translates a raw [ApiException]
/// into a user-facing snackbar — keeps `api/` free of widget imports.
///
/// Call [attach] exactly once, right after `runApp()` in `main.dart`.
abstract final class ApiErrorListener {
  static StreamSubscription<ApiErrorEvent>? _subscription;

  static void attach() {
    _subscription ??= ApiErrorBus.stream.listen((event) {
      final e = event.error;
      final title = e is ForbiddenException ? 'Permission Denied' : 'Something went wrong';
      CommonSnackbar.error(title: title, message: e.message);
    });
  }

  /// Test-only teardown.
  static Future<void> detach() async {
    await _subscription?.cancel();
    _subscription = null;
  }
}
