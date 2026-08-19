import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../app/app_keys.dart';
import '../api/repositories/auth_repository.dart';
import '../blocs/auth/auth_bloc.dart';
import '../blocs/connectivity/connectivity_bloc.dart';
import '../di/service_locator.dart';
import '../helpers/common_widgets/app_error_view.dart';
import '../screens/auth/login_screen/bloc/login_bloc.dart';
import '../screens/auth/login_screen/login_screen.dart';
import '../screens/dashboard/bloc/dashboard_bloc.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/no_internet_screen/no_internet_screen.dart';
import '../screens/splash_screen/splash_screen.dart';
import 'app_routes.dart';
import 'bloc_refresh_listenable.dart';

/// Builds the app's single [GoRouter].
///
/// Two jobs live here and nowhere else:
///
/// 1. **Route registration** — every screen, plus the [BlocProvider] that
///    creates that screen's bloc. Screen blocs are created HERE (not in the
///    locator) so they are disposed when the route is popped.
/// 2. **Guards** — the [_redirect] below is the ONLY place that decides
///    "should this user be on this screen". No screen calls `context.go` to
///    enforce auth; they fire a bloc event and the redirect follows.
class AppRouter {
  AppRouter({
    required AuthBloc authBloc,
    required ConnectivityBloc connectivityBloc,
  })  : _authBloc = authBloc,
        _connectivityBloc = connectivityBloc;

  final AuthBloc _authBloc;
  final ConnectivityBloc _connectivityBloc;

  late final BlocRefreshListenable _refresh = BlocRefreshListenable([
    _authBloc.stream,
    _connectivityBloc.stream,
  ]);

  late final GoRouter router = GoRouter(
    navigatorKey: appNavigatorKey,
    initialLocation: Routes.splash,
    debugLogDiagnostics: kDebugMode,
    refreshListenable: _refresh,
    redirect: _redirect,
    errorBuilder: (context, state) => Scaffold(
      body: AppErrorView(
        message: 'Page not found:\n${state.uri}',
        onRetry: () => context.go(Routes.splash),
      ),
    ),
    routes: [
      GoRoute(
        path: Routes.splash,
        name: RouteNames.splash,
        pageBuilder: (context, state) => _fadePage(
          state,
          const SplashScreen(),
        ),
      ),
      GoRoute(
        path: Routes.login,
        name: RouteNames.login,
        pageBuilder: (context, state) => _fadePage(
          state,
          BlocProvider(
            create: (_) => LoginBloc(
              authRepository: sl<AuthRepository>(),
              authBloc: sl<AuthBloc>(),
            ),
            child: const LoginScreen(),
          ),
        ),
      ),
      GoRoute(
        path: Routes.dashboard,
        name: RouteNames.dashboard,
        pageBuilder: (context, state) => _fadePage(
          state,
          BlocProvider(
            create: (_) => DashboardBloc(),
            child: const DashboardScreen(),
          ),
        ),
      ),
      GoRoute(
        path: Routes.noInternet,
        name: RouteNames.noInternet,
        pageBuilder: (context, state) => _fadePage(
          state,
          const NoInternetScreen(),
        ),
      ),

      // TODO: register your feature routes here as you build screens. Each one
      // wraps its screen in a BlocProvider, exactly like login/dashboard above.
    ],
  );

  /// The whole navigation guard, in evaluation order.
  ///
  /// Returning `null` means "stay where you are". Returning a path moves the
  /// user there. Every branch must be reachable-free of loops: each returned
  /// path must itself return `null` on the next pass.
  String? _redirect(BuildContext context, GoRouterState state) {
    final location = state.matchedLocation;
    final auth = _authBloc.state;
    final isOffline = _connectivityBloc.state.isOffline;

    // 1. Offline beats everything — you can't do anything useful anyway.
    if (isOffline) {
      return location == Routes.noInternet ? null : Routes.noInternet;
    }

    // 2. Back online: leave the no-internet screen for wherever auth says.
    if (location == Routes.noInternet) return _homeFor(auth);

    // 3. Session not resolved yet → hold on the splash screen.
    if (!auth.isResolved) {
      return location == Routes.splash ? null : Routes.splash;
    }

    // 4. Signed in → keep them out of splash/login.
    if (auth.isAuthenticated) {
      return (location == Routes.splash || location == Routes.login)
          ? Routes.dashboard
          : null;
    }

    // 5. Signed out → only public routes are reachable.
    return Routes.publicRoutes.contains(location) ? null : Routes.login;
  }

  /// Where a user with this auth state belongs when they have no better
  /// destination.
  String _homeFor(AuthState auth) => switch (auth.status) {
        AuthStatus.unknown => Routes.splash,
        AuthStatus.authenticated => Routes.dashboard,
        AuthStatus.unauthenticated => Routes.login,
      };

  /// Fade transition on every route, matching the template's previous feel.
  static CustomTransitionPage<void> _fadePage(
    GoRouterState state,
    Widget child,
  ) {
    return CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 250),
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          FadeTransition(opacity: animation, child: child),
    );
  }

  void dispose() => _refresh.dispose();
}
