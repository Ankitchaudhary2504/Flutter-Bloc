import 'dart:developer';
import 'package:dio/dio.dart' as dio;
import 'api_error_bus.dart';
import 'dio_client.dart';
import 'api_exceptions.dart';

/// Feature repositories should call through this class rather than
/// [DioClient] directly — it converts errors to [ApiException] and (unless
/// [silent]) reports them on [ApiErrorBus], which a presentation-layer
/// listener turns into a snackbar. `api/` itself never touches a widget.
///
/// Get it from the locator (`sl<ApiWrapper>()`) — never `ApiWrapper(DioClient())`.
class ApiWrapper {
  /// Injected rather than constructed so tests can pass a [DioClient]
  /// backed by a mock adapter. Wired up in `di/service_locator.dart`.
  const ApiWrapper(this._dioClient);

  final DioClient _dioClient;

  /// GET request.
  /// Set [silent] = true when the calling screen shows its own full-page
  /// error view (e.g. via [StateWrapper]), so the error isn't shown twice.
  Future<dynamic> get(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    bool silent = false,
    dio.CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dioClient.get(
        endpoint,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
      );
      return response.data;
    } on ApiException catch (e) {
      if (!silent) _handleError(e);
      rethrow;
    } catch (e) {
      if (!silent) _handleError(ApiException(message: e.toString()));
      rethrow;
    }
  }

  /// POST request.
  /// Set [silent] = true when the calling screen shows its own full-page error view.
  Future<dynamic> post(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    bool silent = false,
    dio.CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dioClient.post(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
      );
      return response.data;
    } on ApiException catch (e) {
      if (!silent) _handleError(e);
      rethrow;
    } catch (e) {
      if (!silent) _handleError(ApiException(message: e.toString()));
      rethrow;
    }
  }

  /// PUT request.
  Future<dynamic> put(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    bool silent = false,
    dio.CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dioClient.put(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
      );
      return response.data;
    } on ApiException catch (e) {
      if (!silent) _handleError(e);
      rethrow;
    } catch (e) {
      if (!silent) _handleError(ApiException(message: e.toString()));
      rethrow;
    }
  }

  /// DELETE request.
  Future<dynamic> delete(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    bool silent = false,
    dio.CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dioClient.delete(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
      );
      return response.data;
    } on ApiException catch (e) {
      if (!silent) _handleError(e);
      rethrow;
    } catch (e) {
      if (!silent) _handleError(ApiException(message: e.toString()));
      rethrow;
    }
  }

  /// Multipart POST (file upload).
  Future<dynamic> uploadFile(
    String endpoint,
    Map<String, dynamic> data, {
    dio.CancelToken? cancelToken,
  }) async {
    try {
      final formData = dio.FormData.fromMap(data);
      final response = await _dioClient.post(
        endpoint,
        data: formData,
        options: dio.Options(contentType: 'multipart/form-data'),
        cancelToken: cancelToken,
      );
      return response.data;
    } on ApiException catch (e) {
      _handleError(e);
      rethrow;
    } catch (e) {
      _handleError(ApiException(message: e.toString()));
      rethrow;
    }
  }

  // ── Typed convenience methods ────────────────────────────────────────────
  // Parse straight into a response model so repositories don't each repeat
  // `json as Map<String, dynamic>` + a separate `Model.fromJson(...)` call.
  // Prefer these over the raw get/post/put/delete above for anything that
  // returns a JSON object.

  Future<T> getTyped<T>(
    String endpoint, {
    required T Function(Map<String, dynamic> json) parser,
    Map<String, dynamic>? queryParameters,
    bool silent = false,
    dio.CancelToken? cancelToken,
  }) async {
    final json = await get(
      endpoint,
      queryParameters: queryParameters,
      silent: silent,
      cancelToken: cancelToken,
    );
    return parser(json as Map<String, dynamic>);
  }

  Future<T> postTyped<T>(
    String endpoint, {
    required T Function(Map<String, dynamic> json) parser,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    bool silent = false,
    dio.CancelToken? cancelToken,
  }) async {
    final json = await post(
      endpoint,
      data: data,
      queryParameters: queryParameters,
      silent: silent,
      cancelToken: cancelToken,
    );
    return parser(json as Map<String, dynamic>);
  }

  Future<T> putTyped<T>(
    String endpoint, {
    required T Function(Map<String, dynamic> json) parser,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    bool silent = false,
    dio.CancelToken? cancelToken,
  }) async {
    final json = await put(
      endpoint,
      data: data,
      queryParameters: queryParameters,
      silent: silent,
      cancelToken: cancelToken,
    );
    return parser(json as Map<String, dynamic>);
  }

  Future<T> deleteTyped<T>(
    String endpoint, {
    required T Function(Map<String, dynamic> json) parser,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    bool silent = false,
    dio.CancelToken? cancelToken,
  }) async {
    final json = await delete(
      endpoint,
      data: data,
      queryParameters: queryParameters,
      silent: silent,
      cancelToken: cancelToken,
    );
    return parser(json as Map<String, dynamic>);
  }

  void _handleError(ApiException e) {
    log('ApiWrapper Error: ${e.message}');
    ApiErrorBus.report(e);
  }
}
