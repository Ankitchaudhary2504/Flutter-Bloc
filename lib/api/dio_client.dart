import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../di/service_locator.dart';
import '../services/user_session_service.dart';
import 'api_exceptions.dart';
import 'auth_event_bus.dart';
import 'config.dart';

/// Thin wrapper around a singleton [Dio] instance.
///
/// Handles base URL, timeouts, and cross-cutting concerns via interceptors
/// (auth header injection, debug-only logging, global 401 detection).
/// Business code should go through [ApiWrapper] instead of this class directly.
class DioClient {
  static final DioClient _instance = DioClient._internal();
  late final Dio _dio;

  factory DioClient() => _instance;

  /// Exposed for tests that need to install a mock adapter.
  @visibleForTesting
  Dio get dio => _dio;

  DioClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: Config.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        // Debug-only logging — nothing is logged in release builds, so no
        // PII/token can leak into production device logs. Paths only, never
        // headers or bodies.
        if (kDebugMode) {
          log('API REQUEST[${options.method}] => PATH: ${options.path}');
        }

        // Inject the Bearer token from the session if there is one. The
        // narrow `isRegistered` check (rather than a blanket try/catch) means
        // a real bug inside UserSessionService still surfaces instead of
        // being silently swallowed.
        if (sl.isRegistered<UserSessionService>()) {
          final token = sl<UserSessionService>().authToken;
          if (token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
        }
        return handler.next(options);
      },
      onResponse: (response, handler) {
        if (kDebugMode) {
          log('API RESPONSE[${response.statusCode}] => PATH: ${response.requestOptions.path}');
        }
        return handler.next(response);
      },
      onError: (DioException e, handler) {
        if (kDebugMode) {
          log('API ERROR[${e.response?.statusCode}] => PATH: ${e.requestOptions.path} MESSAGE: ${e.message}');
        }

        // ── Global session-expiry hook ──────────────────────────────────
        // A 401 on a request that CARRIED a token means the stored session
        // is no longer valid (expired/revoked) → notify the app once so it
        // can clear the session and route to login. A 401 on an
        // unauthenticated request (e.g. a wrong-password login attempt)
        // is a normal error and is NOT treated as session expiry.
        final sentAuthHeader =
            e.requestOptions.headers.containsKey('Authorization');
        if (e.response?.statusCode == 401 && sentAuthHeader) {
          AuthEventBus.reportSessionExpired();
        }
        return handler.next(e);
      },
    ));
  }

  Future<Response> get(
    String url, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      return await _dio.get(
        url,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onReceiveProgress: onReceiveProgress,
      );
    } catch (e) {
      throw ApiErrorHandler.handle(e);
    }
  }

  Future<Response> post(
    String url, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      return await _dio.post(
        url,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
    } catch (e) {
      throw ApiErrorHandler.handle(e);
    }
  }

  Future<Response> put(
    String url, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      return await _dio.put(
        url,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
    } catch (e) {
      throw ApiErrorHandler.handle(e);
    }
  }

  Future<Response> delete(
    String url, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.delete(
        url,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } catch (e) {
      throw ApiErrorHandler.handle(e);
    }
  }
}
