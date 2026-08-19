import 'package:dio/dio.dart' show CancelToken;
import '../../models/auth/login_request.dart';
import '../../models/auth/login_response.dart';
import '../api_wrapper.dart';
import '../config.dart';

/// Example repository showing the pattern: one class per feature area, each
/// method maps a [Config] endpoint + request model to a typed response model
/// via [ApiWrapper]'s typed helpers (no hand-written `as Map` casts). Add new
/// repositories under `api/repositories/` following this same shape, and
/// register each one in `di/service_locator.dart`.
///
/// The [ApiWrapper] is constructor-injected so a bloc test can hand the
/// repository a fake. Blocs get the repository from the locator
/// (`sl<AuthRepository>()`) or, better, have it injected in their own
/// constructor so they can be unit-tested with a mock.
///
/// Pass a [CancelToken] from the bloc when the request should die with the
/// screen (cancel it in `close()`), so a late response can't land on a
/// closed bloc.
class AuthRepository {
  const AuthRepository(this._api);

  final ApiWrapper _api;

  /// POST login
  Future<LoginResponse> login(
    LoginRequest request, {
    bool silent = false,
    CancelToken? cancelToken,
  }) {
    return _api.postTyped(
      Config.login,
      parser: LoginResponse.fromJson,
      data: request.toJson(),
      silent: silent,
      cancelToken: cancelToken,
    );
  }
}
