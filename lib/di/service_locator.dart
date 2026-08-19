import 'package:get_it/get_it.dart';
import '../api/api_wrapper.dart';
import '../api/connectivity_service.dart';
import '../api/dio_client.dart';
import '../api/repositories/auth_repository.dart';
import '../blocs/auth/auth_bloc.dart';
import '../blocs/connectivity/connectivity_bloc.dart';
import '../services/user_session_service.dart';

/// The app's single [GetIt] instance. Import this (`sl<Foo>()`) anywhere that
/// needs an app-lifetime singleton.
final GetIt sl = GetIt.instance;

/// Registers every app-lifetime singleton. Called ONCE from `main()` before
/// `runApp`, and awaited so the session is restored before the first frame.
///
/// Registration order matters: things are registered before whatever depends
/// on them, and [UserSessionService] is registered first because [DioClient]'s
/// interceptor reads the auth token from it on every request.
///
/// What belongs here:
///   • services       — app-lifetime, survive navigation ([UserSessionService])
///   • infrastructure — [DioClient], [ApiWrapper]
///   • repositories   — one per feature area
///   • GLOBAL blocs   — only [AuthBloc] / [ConnectivityBloc], which outlive
///                      every route.
///
/// What does NOT belong here: screen blocs. Those are created per-route by a
/// `BlocProvider` in `routes/app_router.dart` so they're disposed with the
/// screen. See CLAUDE.md § B.5.
Future<void> setupServiceLocator() async {
  // ── Services ────────────────────────────────────────────────────────────
  final session = UserSessionService();
  await session.init();
  sl.registerSingleton<UserSessionService>(session);

  sl.registerLazySingleton<ConnectivityService>(() => ConnectivityService());

  // ── Networking infrastructure ───────────────────────────────────────────
  sl.registerLazySingleton<DioClient>(() => DioClient());
  sl.registerLazySingleton<ApiWrapper>(() => ApiWrapper(sl<DioClient>()));

  // ── Repositories (one per feature area) ─────────────────────────────────
  sl.registerLazySingleton<AuthRepository>(() => AuthRepository(sl<ApiWrapper>()));

  // ── Global blocs ────────────────────────────────────────────────────────
  sl.registerLazySingleton<AuthBloc>(
    () => AuthBloc(sessionService: sl<UserSessionService>()),
  );
  sl.registerLazySingleton<ConnectivityBloc>(
    () => ConnectivityBloc(connectivityService: sl<ConnectivityService>()),
  );
}

/// Tears everything down. Only used by tests that need a clean locator
/// between cases — never call this from app code.
Future<void> resetServiceLocator() => sl.reset();
