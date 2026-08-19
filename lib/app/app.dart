import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../app_colors/app_colors.dart';
import '../blocs/auth/auth_bloc.dart';
import '../blocs/connectivity/connectivity_bloc.dart';
import '../di/service_locator.dart';
import '../helpers/api_error_listener.dart';
import '../helpers/session_expiry_handler.dart';
import '../routes/app_router.dart';
import 'app_keys.dart';

/// Root widget.
///
/// Owns the three things that must exist exactly once for the whole app:
///
/// 1. The two global blocs ([AuthBloc], [ConnectivityBloc]) — taken from the
///    locator and provided here so every screen can `context.read` them.
/// 2. The [AppRouter], built once. Rebuilding it would reset navigation.
/// 3. The presentation-layer listeners for API-layer events.
///
/// Stateful purely to give those a stable lifetime — it holds no UI state.
class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  final AuthBloc _authBloc = sl<AuthBloc>();
  final ConnectivityBloc _connectivityBloc = sl<ConnectivityBloc>();
  late final AppRouter _appRouter = AppRouter(
    authBloc: _authBloc,
    connectivityBloc: _connectivityBloc,
  );

  @override
  void initState() {
    super.initState();

    // Kick off the two global state machines.
    _authBloc.add(const AuthSessionRequested());
    _connectivityBloc.add(const ConnectivityStarted());

    // Presentation-layer listeners for API-layer events:
    // - ApiErrorListener:     non-silent ApiException → snackbar.
    // - SessionExpiryHandler: 401 on an authenticated request → AuthBloc.
    // Screens never handle either of these themselves.
    ApiErrorListener.attach();
    SessionExpiryHandler.attach(_authBloc);
  }

  @override
  void dispose() {
    _appRouter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // .value — these blocs are owned by the locator, not by the provider,
        // so they must NOT be closed when this widget is disposed.
        BlocProvider<AuthBloc>.value(value: _authBloc),
        BlocProvider<ConnectivityBloc>.value(value: _connectivityBloc),
      ],
      child: MaterialApp.router(
        // TODO: rename to your app's display name.
        title: 'Flutter Master Bloc',
        debugShowCheckedModeBanner: false,
        scaffoldMessengerKey: appScaffoldMessengerKey,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primaryColor),
          useMaterial3: true,
        ),
        routerConfig: _appRouter.router,
      ),
    );
  }
}
