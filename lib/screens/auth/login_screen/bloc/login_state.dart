part of 'login_bloc.dart';

enum LoginStatus { idle, loading, success, failure }

/// Login is a form screen, so it does NOT extend [BaseBlocState] — a failed
/// attempt must leave the form on screen, not replace it with a full-page
/// error view. The status drives a button spinner; the message goes to a
/// snackbar. See CLAUDE.md § B.5.
final class LoginState extends Equatable {
  const LoginState({
    required this.email,
    required this.password,
    required this.obscurePassword,
    required this.status,
    required this.errorMessage,
  });

  /// Starting state. When [AppFlags.devBypassLogin] is on, the fields are
  /// pre-filled so the live validators pass and you can tap straight through.
  factory LoginState.initial() => LoginState(
        email: AppFlags.devBypassLogin ? 'dev@example.com' : '',
        password: AppFlags.devBypassLogin ? 'password' : '',
        obscurePassword: true,
        status: LoginStatus.idle,
        errorMessage: '',
      );

  final String email;
  final String password;
  final bool obscurePassword;
  final LoginStatus status;
  final String errorMessage;

  bool get isLoading => status == LoginStatus.loading;

  LoginState copyWith({
    String? email,
    String? password,
    bool? obscurePassword,
    LoginStatus? status,
    String? errorMessage,
  }) {
    return LoginState(
      email: email ?? this.email,
      password: password ?? this.password,
      obscurePassword: obscurePassword ?? this.obscurePassword,
      status: status ?? this.status,
      // Cleared unless explicitly set, so a stale message can't resurface.
      errorMessage: errorMessage ?? '',
    );
  }

  @override
  List<Object?> get props =>
      [email, password, obscurePassword, status, errorMessage];
}
