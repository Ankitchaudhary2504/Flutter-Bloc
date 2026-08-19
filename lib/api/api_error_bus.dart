import 'dart:async';
import 'api_exceptions.dart';

/// Fired whenever [ApiWrapper] hits a non-silent [ApiException].
class ApiErrorEvent {
  final ApiException error;
  const ApiErrorEvent(this.error);
}

/// Pure-Dart broadcast bus — no Flutter/widget imports. This is what lets
/// [ApiWrapper]/`api/` stay UI-independent and unit-testable: it reports
/// errors here instead of calling a snackbar directly. A presentation-layer
/// listener (see `helpers/api_error_listener.dart`, wired up once in
/// `main.dart`) subscribes and decides how to actually show it.
class ApiErrorBus {
  ApiErrorBus._();

  static final _controller = StreamController<ApiErrorEvent>.broadcast();

  static Stream<ApiErrorEvent> get stream => _controller.stream;

  static void report(ApiException error) =>
      _controller.add(ApiErrorEvent(error));
}
