part of 'auth_bloc.dart';

/// [unknown] is the boot state: the app has not yet decided whether there is a
/// valid session. The router keeps you on the splash screen while it holds.
enum AuthStatus { unknown, authenticated, unauthenticated }

final class AuthState extends Equatable {
  const AuthState._({required this.status, this.user});

  const AuthState.unknown() : this._(status: AuthStatus.unknown);

  const AuthState.authenticated(UserModel this.user)
      : status = AuthStatus.authenticated;

  const AuthState.unauthenticated() : this._(status: AuthStatus.unauthenticated);

  final AuthStatus status;

  /// Non-null exactly when [status] is [AuthStatus.authenticated].
  final UserModel? user;

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isResolved => status != AuthStatus.unknown;

  @override
  List<Object?> get props => [status, user];
}
