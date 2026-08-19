part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => const [];
}

/// Dispatched once at app start (from `app/app.dart`) to resolve the restored
/// session into a concrete authenticated/unauthenticated state.
final class AuthSessionRequested extends AuthEvent {
  const AuthSessionRequested({this.brandingDelay = const Duration(seconds: 1)});

  /// How long to hold the splash screen before resolving. Set to
  /// [Duration.zero] in tests.
  final Duration brandingDelay;

  @override
  List<Object?> get props => [brandingDelay];
}

/// Fired by [LoginBloc] after the API returns a token + user.
final class AuthLoggedIn extends AuthEvent {
  const AuthLoggedIn({required this.token, required this.user});

  final String token;
  final UserModel user;

  @override
  List<Object?> get props => [token, user];
}

/// Fired by the drawer's logout action.
final class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

/// Fired by [SessionExpiryHandler] on a 401 for an authenticated request.
final class AuthSessionExpired extends AuthEvent {
  const AuthSessionExpired();
}

/// DEV ONLY — see [AppFlags.devBypassLogin].
final class AuthDevBypassRequested extends AuthEvent {
  const AuthDevBypassRequested();
}
