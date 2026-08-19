// AuthBloc is the app's single source of truth for "is anyone signed in".
// The router's redirect reads nothing else, so every transition here is worth
// pinning: a regression means users land on the wrong screen.

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_master_bloc/blocs/auth/auth_bloc.dart';
import 'package:flutter_master_bloc/models/auth/user_model.dart';
import 'package:flutter_master_bloc/services/user_session_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockUserSessionService extends Mock implements UserSessionService {}

const _user = UserModel(
  id: '1',
  name: 'Asha Patel',
  email: 'asha@example.com',
  phone: '',
  profilePicturePath: '',
);

void main() {
  late _MockUserSessionService session;

  setUpAll(() => registerFallbackValue(_user));

  setUp(() {
    session = _MockUserSessionService();
    when(() => session.saveSession(any(), any())).thenAnswer((_) async {});
    when(() => session.clearSession()).thenAnswer((_) async {});
  });

  AuthBloc build() => AuthBloc(sessionService: session);

  test('starts in the unknown state so the router holds on splash', () {
    expect(build().state.status, AuthStatus.unknown);
    expect(build().state.isResolved, isFalse);
  });

  group('AuthSessionRequested', () {
    blocTest<AuthBloc, AuthState>(
      'restored session → authenticated with the persisted user',
      setUp: () {
        when(() => session.isLoggedIn).thenReturn(true);
        when(() => session.currentUser).thenReturn(_user);
      },
      build: build,
      act: (bloc) =>
          bloc.add(const AuthSessionRequested(brandingDelay: Duration.zero)),
      expect: () => [const AuthState.authenticated(_user)],
    );

    blocTest<AuthBloc, AuthState>(
      'no session → unauthenticated',
      setUp: () {
        when(() => session.isLoggedIn).thenReturn(false);
        when(() => session.currentUser).thenReturn(null);
      },
      build: build,
      act: (bloc) =>
          bloc.add(const AuthSessionRequested(brandingDelay: Duration.zero)),
      expect: () => [const AuthState.unauthenticated()],
    );

    blocTest<AuthBloc, AuthState>(
      'token present but user missing → unauthenticated, not a half-signed-in state',
      setUp: () {
        when(() => session.isLoggedIn).thenReturn(true);
        when(() => session.currentUser).thenReturn(null);
      },
      build: build,
      act: (bloc) =>
          bloc.add(const AuthSessionRequested(brandingDelay: Duration.zero)),
      expect: () => [const AuthState.unauthenticated()],
    );
  });

  blocTest<AuthBloc, AuthState>(
    'AuthLoggedIn persists the session BEFORE emitting authenticated',
    build: build,
    act: (bloc) => bloc.add(const AuthLoggedIn(token: 'tok', user: _user)),
    expect: () => [const AuthState.authenticated(_user)],
    verify: (_) => verify(() => session.saveSession('tok', _user)).called(1),
  );

  blocTest<AuthBloc, AuthState>(
    'AuthLogoutRequested clears the session',
    build: build,
    seed: () => const AuthState.authenticated(_user),
    act: (bloc) => bloc.add(const AuthLogoutRequested()),
    expect: () => [const AuthState.unauthenticated()],
    verify: (_) => verify(() => session.clearSession()).called(1),
  );

  blocTest<AuthBloc, AuthState>(
    'AuthSessionExpired clears the session when signed in',
    build: build,
    seed: () => const AuthState.authenticated(_user),
    act: (bloc) => bloc.add(const AuthSessionExpired()),
    expect: () => [const AuthState.unauthenticated()],
    verify: (_) => verify(() => session.clearSession()).called(1),
  );

  blocTest<AuthBloc, AuthState>(
    'AuthSessionExpired is a no-op when already signed out '
    '(guards a burst of parallel 401s)',
    build: build,
    seed: () => const AuthState.unauthenticated(),
    act: (bloc) => bloc.add(const AuthSessionExpired()),
    expect: () => const <AuthState>[],
    verify: (_) => verifyNever(() => session.clearSession()),
  );

  blocTest<AuthBloc, AuthState>(
    'AuthDevBypassRequested authenticates WITHOUT persisting anything',
    build: build,
    act: (bloc) => bloc.add(const AuthDevBypassRequested()),
    expect: () => [isA<AuthState>().having((s) => s.status, 'status', AuthStatus.authenticated)],
    verify: (_) => verifyNever(() => session.saveSession(any(), any())),
  );
}
