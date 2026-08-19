import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';

/// Debug-only observer for every bloc in the app.
///
/// Installed once in `main()` via `Bloc.observer = AppBlocObserver();`.
/// Logs transitions and errors so you can trace a screen's state machine
/// without adding print statements to individual blocs.
///
/// Everything is guarded by [kDebugMode] — release builds log nothing, so no
/// state (which may contain user data) can leak into production device logs.
class AppBlocObserver extends BlocObserver {
  const AppBlocObserver();

  @override
  void onTransition(Bloc<dynamic, dynamic> bloc, Transition<dynamic, dynamic> transition) {
    super.onTransition(bloc, transition);
    if (kDebugMode) {
      log('[${bloc.runtimeType}] ${transition.event.runtimeType} '
          '=> ${transition.nextState.runtimeType}');
    }
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    if (kDebugMode) {
      log('[${bloc.runtimeType}] ERROR: $error', stackTrace: stackTrace);
    }
    super.onError(bloc, error, stackTrace);
  }
}
