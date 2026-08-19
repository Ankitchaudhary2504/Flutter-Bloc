import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'api/config.dart';
import 'app/app.dart';
import 'app/app_bloc_observer.dart';
import 'di/service_locator.dart';

/// App bootstrap ONLY. No business logic, no widgets beyond [App].
///
/// Any new async startup work goes between `FlutterNativeSplash.preserve` and
/// `FlutterNativeSplash.remove` — that pairing is what hides the white flash
/// between the native launch screen and Flutter's first frame.
Future<void> main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();

  // Keep the native launch splash on screen (instead of a white flash) until
  // the async init below finishes. Configured via the `flutter_native_splash`
  // block in pubspec.yaml — re-run `dart run flutter_native_splash:create`
  // after changing it.
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // Debug-only bloc transition logging; the observer itself is a no-op in
  // release builds.
  Bloc.observer = const AppBlocObserver();

  if (kDebugMode) {
    log('[Config] API base URL → ${Config.baseUrl}');
  }

  // Registers every app-lifetime singleton and restores the persisted session
  // from disk, so the first frame already knows whether the user is signed in.
  await setupServiceLocator();

  FlutterNativeSplash.remove();
  runApp(const App());
}
