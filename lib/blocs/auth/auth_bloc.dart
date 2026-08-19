import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../models/auth/user_model.dart';
import '../../services/user_session_service.dart';

part 'auth_event.dart';
part 'auth_state.dart';

/// The single source of truth for "is someone signed in, and who".
///
/// This bloc is app-lifetime: registered in `di/service_locator.dart` and
/// provided above [MaterialApp.router] in `app/app.dart`. Its state drives the
/// router's redirect (see `routes/app_router.dart`), which is why NO screen
/// ever calls `context.go('/login')` after a logout — it just fires an event
/// here and the router follows.
///
/// It owns [UserSessionService] (persistence) but exposes only state. Nothing
/// else in the app may call `saveSession`/`clearSession` directly.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required UserSessionService sessionService})
      : _session = sessionService,
        super(const AuthState.unknown()) {
    on<AuthSessionRequested>(_onSessionRequested);
    on<AuthLoggedIn>(_onLoggedIn);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthSessionExpired>(_onSessionExpired);
    on<AuthDevBypassRequested>(_onDevBypassRequested);
  }

  final UserSessionService _session;

  /// App start. The session itself was already restored from disk before
  /// `runApp` (see `setupServiceLocator`), so this only reads it — the delay
  /// exists purely to hold the branding splash on screen for a beat.
  Future<void> _onSessionRequested(
    AuthSessionRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (event.brandingDelay > Duration.zero) {
      await Future<void>.delayed(event.brandingDelay);
    }
    final user = _session.currentUser;
    if (_session.isLoggedIn && user != null) {
      emit(AuthState.authenticated(user));
    } else {
      emit(const AuthState.unauthenticated());
    }
  }

  /// Successful login. Persists first, then flips state — so by the time the
  /// router redirects to the dashboard, [DioClient] can already read the token.
  Future<void> _onLoggedIn(AuthLoggedIn event, Emitter<AuthState> emit) async {
    await _session.saveSession(event.token, event.user);
    emit(AuthState.authenticated(event.user));
  }

  /// User-initiated logout (drawer → Logout).
  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _session.clearSession();
    emit(const AuthState.unauthenticated());
  }

  /// Forced logout after a 401 on an authenticated request. Fired by
  /// [SessionExpiryHandler], which bridges [AuthEventBus] to this bloc.
  Future<void> _onSessionExpired(
    AuthSessionExpired event,
    Emitter<AuthState> emit,
  ) async {
    if (state.status == AuthStatus.unauthenticated) return; // already handled
    await _session.clearSession();
    emit(const AuthState.unauthenticated());
  }

  /// DEV ONLY — see [AppFlags.devBypassLogin]. Marks the app authenticated
  /// with a throwaway in-memory user and persists NOTHING, so a restart
  /// lands back on the login screen.
  void _onDevBypassRequested(
    AuthDevBypassRequested event,
    Emitter<AuthState> emit,
  ) {
    emit(const AuthState.authenticated(_devUser));
  }

  static const UserModel _devUser = UserModel(
    id: 'dev-user',
    name: 'Dev User',
    email: 'dev@example.com',
    phone: '',
    profilePicturePath: '',
  );
}
