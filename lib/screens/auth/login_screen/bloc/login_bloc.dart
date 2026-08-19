import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart' show CancelToken;
import 'package:equatable/equatable.dart';
import '../../../../api/api_exceptions.dart';
import '../../../../api/repositories/auth_repository.dart';
import '../../../../app/app_flags.dart';
import '../../../../blocs/auth/auth_bloc.dart';
import '../../../../models/auth/login_request.dart';

part 'login_event.dart';
part 'login_state.dart';

/// Drives the login form.
///
/// It owns the *form* only. It deliberately does NOT persist the session or
/// navigate — on success it hands the token + user to [AuthBloc], which saves
/// the session and flips app-wide auth state, and the router's redirect moves
/// to the dashboard. That split is why logging in, session expiry and logout
/// all converge on one code path.
///
/// Both dependencies are constructor-injected (wired in `routes/app_router.dart`)
/// so a unit test can pass mocks.
class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc({
    required AuthRepository authRepository,
    required AuthBloc authBloc,
  })  : _authRepository = authRepository,
        _authBloc = authBloc,
        super(LoginState.initial()) {
    on<LoginEmailChanged>(_onEmailChanged);
    on<LoginPasswordChanged>(_onPasswordChanged);
    on<LoginPasswordVisibilityToggled>(_onPasswordVisibilityToggled);
    on<LoginSubmitted>(_onSubmitted);
  }

  final AuthRepository _authRepository;
  final AuthBloc _authBloc;

  /// Cancelled in [close] so a slow login response can't land on a closed bloc
  /// after the user backs out of the screen.
  final CancelToken _cancelToken = CancelToken();

  void _onEmailChanged(LoginEmailChanged event, Emitter<LoginState> emit) {
    emit(state.copyWith(email: event.email, status: LoginStatus.idle));
  }

  void _onPasswordChanged(LoginPasswordChanged event, Emitter<LoginState> emit) {
    emit(state.copyWith(password: event.password, status: LoginStatus.idle));
  }

  void _onPasswordVisibilityToggled(
    LoginPasswordVisibilityToggled event,
    Emitter<LoginState> emit,
  ) {
    emit(state.copyWith(obscurePassword: !state.obscurePassword));
  }

  Future<void> _onSubmitted(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    // ── DEV SHORTCUT (AppFlags.devBypassLogin) ────────────────────────────
    // Skips the API entirely and marks the app authenticated with a
    // throwaway in-memory user. Set the flag to false and the real path
    // below runs — nothing is commented out. See CLAUDE.md § A.8.
    if (AppFlags.devBypassLogin) {
      _authBloc.add(const AuthDevBypassRequested());
      emit(state.copyWith(status: LoginStatus.success));
      return;
    }

    emit(state.copyWith(status: LoginStatus.loading));
    try {
      final response = await _authRepository.login(
        LoginRequest(
          email: state.email.trim(),
          password: state.password,
        ),
        // silent: the form stays on screen and shows its own snackbar, so we
        // don't want the global ApiErrorListener to show a second one.
        silent: true,
        cancelToken: _cancelToken,
      );

      _authBloc.add(
        AuthLoggedIn(token: response.token, user: response.user),
      );
      emit(state.copyWith(status: LoginStatus.success));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: LoginStatus.failure,
        errorMessage:
            e.message.isNotEmpty ? e.message : 'Login failed. Please try again.',
      ));
    } catch (_) {
      emit(state.copyWith(
        status: LoginStatus.failure,
        errorMessage: 'Something went wrong. Please try again.',
      ));
    }
  }

  @override
  Future<void> close() {
    _cancelToken.cancel('LoginBloc closed');
    return super.close();
  }
}
