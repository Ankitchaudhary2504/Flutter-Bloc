/// Route paths and names. NEVER hardcode a path string (`'/login'`) at a call
/// site — always use these constants.
///
/// Every path here must also be registered in `routes/app_router.dart`.
abstract final class Routes {
  static const splash = '/';
  static const login = '/login';
  static const dashboard = '/dashboard';
  static const noInternet = '/no-internet';

  // TODO: add your feature routes here as you build screens, e.g.:
  // static const profile = '/profile';

  /// Routes reachable while signed OUT. Anything not listed here redirects to
  /// [login] when there is no session. Add `/forgot-password`, `/register`,
  /// `/otp` etc. here as you build them, or the guard will bounce them.
  static const Set<String> publicRoutes = {login};
}

/// Named-route identifiers, for `context.goNamed(RouteNames.dashboard)`.
/// Names survive path refactors, so prefer them for deep links.
abstract final class RouteNames {
  static const splash = 'splash';
  static const login = 'login';
  static const dashboard = 'dashboard';
  static const noInternet = 'noInternet';
}
