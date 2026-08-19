import 'dart:async';
import 'package:flutter/foundation.dart';

/// Adapts one or more bloc [Stream]s into the [Listenable] that `GoRouter`
/// wants for its `refreshListenable`.
///
/// Give it the `.stream` of every bloc whose state the router's `redirect`
/// reads (auth + connectivity here). Each new state pokes the router, which
/// re-runs `redirect` and moves the user if the guard result changed.
///
/// Without this, a logout would update `AuthBloc` but leave the user sitting
/// on the dashboard, because nothing told the router to re-evaluate.
///
/// (go_router shipped a `GoRouterRefreshStream` helper until v5, when it was
/// removed. This is the replacement, extended to take more than one stream.)
class BlocRefreshListenable extends ChangeNotifier {
  BlocRefreshListenable(List<Stream<dynamic>> streams) {
    // Fire once up front so the router's first redirect uses current state.
    notifyListeners();
    for (final stream in streams) {
      _subscriptions.add(
        stream.asBroadcastStream().listen((_) => notifyListeners()),
      );
    }
  }

  final List<StreamSubscription<dynamic>> _subscriptions = [];

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    _subscriptions.clear();
    super.dispose();
  }
}
