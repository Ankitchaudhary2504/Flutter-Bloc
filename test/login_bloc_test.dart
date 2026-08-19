// LoginBloc owns the form only — the assertions below are as much about what
// it does NOT do (persist a session, navigate) as what it does. On success it
// must hand off to AuthBloc; that handoff is the seam the whole auth flow
// hangs on.
//
// NOTE: these tests exercise the REAL login path. While
// AppFlags.devBypassLogin is true, LoginBloc short-circuits before touching
// the repository, so the submit tests are skipped rather than silently
// asserting the wrong thing. Flip the flag to false and they run.

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_master_bloc/api/api_exceptions.dart';
import 'package:flutter_master_bloc/api/repositories/auth_repository.dart';
import 'package:flutter_master_bloc/app/app_flags.dart';
import 'package:flutter_master_bloc/blocs/auth/auth_bloc.dart';
import 'package:flutter_master_bloc/models/auth/login_request.dart';
import 'package:flutter_master_bloc/models/auth/login_response.dart';
import 'package:flutter_master_bloc/models/auth/user_model.dart';
import 'package:flutter_master_bloc/screens/auth/login_screen/bloc/login_bloc.dart';
import 'package:flutter_master_bloc/services/user_session_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockUserSessionService extends Mock implements UserSessionService {}

class _FakeLoginRequest extends Fake implements LoginRequest {}

const _user = UserModel(
  id: '1',
  name: 'Asha Patel',
  email: 'asha@example.com',
  phone: '',
  profilePicturePath: '',
);

void main() {
  late _MockAuthRepository repository;
  late AuthBloc authBloc;

  setUpAll(() => registerFallbackValue(_FakeLoginRequest()));

  setUp(() {
    repository = _MockAuthRepository();

    final session = _MockUserSessionService();
    when(() => session.saveSession(any(), any())).thenAnswer((_) async {});
    when(() => session.clearSession()).thenAnswer((_) async {});
    authBloc = AuthBloc(sessionService: session);
  });

  tearDown(() => authBloc.close());

  LoginBloc build() =>
      LoginBloc(authRepository: repository, authBloc: authBloc);

  group('form state', () {
    blocTest<LoginBloc, LoginState>(
      'LoginEmailChanged updates email',
      build: build,
      act: (bloc) => bloc.add(const LoginEmailChanged('a@b.com')),
      expect: () => [
        isA<LoginState>().having((s) => s.email, 'email', 'a@b.com'),
      ],
    );

    blocTest<LoginBloc, LoginState>(
      'LoginPasswordVisibilityToggled flips obscurePassword',
      build: build,
      act: (bloc) => bloc.add(const LoginPasswordVisibilityToggled()),
      expect: () => [
        isA<LoginState>().having((s) => s.obscurePassword, 'obscure', false),
      ],
    );
  });

  group('LoginSubmitted (real path)', () {
    blocTest<LoginBloc, LoginState>(
      'success → loading, success, and AuthBloc is told about the new session',
      setUp: () {
        when(() => repository.login(
              any(),
              silent: any(named: 'silent'),
              cancelToken: any(named: 'cancelToken'),
            )).thenAnswer(
          (_) async => const LoginResponse(token: 'tok', user: _user),
        );
      },
      build: build,
      act: (bloc) => bloc
        ..add(const LoginEmailChanged('asha@example.com'))
        ..add(const LoginPasswordChanged('secret'))
        ..add(const LoginSubmitted()),
      skip: 2,
      expect: () => [
        isA<LoginState>().having((s) => s.status, 'status', LoginStatus.loading),
        isA<LoginState>().having((s) => s.status, 'status', LoginStatus.success),
      ],
      wait: const Duration(milliseconds: 10),
      verify: (_) {
        expect(authBloc.state.isAuthenticated, isTrue);
        expect(authBloc.state.user, _user);
      },
    );

    blocTest<LoginBloc, LoginState>(
      'ApiException → failure carrying the server message, auth untouched',
      setUp: () {
        when(() => repository.login(
              any(),
              silent: any(named: 'silent'),
              cancelToken: any(named: 'cancelToken'),
            )).thenThrow(ApiException(message: 'Invalid credentials'));
      },
      build: build,
      act: (bloc) => bloc.add(const LoginSubmitted()),
      expect: () => [
        isA<LoginState>().having((s) => s.status, 'status', LoginStatus.loading),
        isA<LoginState>()
            .having((s) => s.status, 'status', LoginStatus.failure)
            .having((s) => s.errorMessage, 'errorMessage', 'Invalid credentials'),
      ],
      verify: (_) => expect(authBloc.state.isAuthenticated, isFalse),
    );

    blocTest<LoginBloc, LoginState>(
      'non-ApiException → generic failure message, never a raw toString',
      setUp: () {
        when(() => repository.login(
              any(),
              silent: any(named: 'silent'),
              cancelToken: any(named: 'cancelToken'),
            )).thenThrow(StateError('boom'));
      },
      build: build,
      act: (bloc) => bloc.add(const LoginSubmitted()),
      expect: () => [
        isA<LoginState>().having((s) => s.status, 'status', LoginStatus.loading),
        isA<LoginState>()
            .having((s) => s.status, 'status', LoginStatus.failure)
            .having((s) => s.errorMessage, 'errorMessage',
                'Something went wrong. Please try again.'),
      ],
    );
  },
      skip: AppFlags.devBypassLogin
          ? 'AppFlags.devBypassLogin is true — the real login path is bypassed.'
          : false);

  test('dev bypass short-circuits to AuthBloc without calling the API', () async {
    if (!AppFlags.devBypassLogin) return;

    final bloc = build();
    bloc.add(const LoginSubmitted());
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.status, LoginStatus.success);
    expect(authBloc.state.isAuthenticated, isTrue);
    verifyNever(() => repository.login(
          any(),
          silent: any(named: 'silent'),
          cancelToken: any(named: 'cancelToken'),
        ));
    await bloc.close();
  });
}
