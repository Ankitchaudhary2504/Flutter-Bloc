// Unit tests for ApiErrorHandler — the pure mapping from raw DioExceptions
// to the app's typed ApiException hierarchy. This branching (timeout / 401 /
// 403 / 422 / 5xx / cancel / connection error / unknown) is what every screen
// relies on for correct error UX, so every branch is pinned here.

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_master_bloc/api/api_exceptions.dart';

DioException _dioError(
  DioExceptionType type, {
  int? statusCode,
  dynamic body,
}) {
  final options = RequestOptions(path: '/test');
  return DioException(
    requestOptions: options,
    type: type,
    response: statusCode == null
        ? null
        : Response(requestOptions: options, statusCode: statusCode, data: body),
  );
}

void main() {
  group('ApiErrorHandler.handle', () {
    test('maps all three timeout types to NetworkException', () {
      for (final type in [
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
      ]) {
        final e = ApiErrorHandler.handle(_dioError(type));
        expect(e, isA<NetworkException>(), reason: '$type');
      }
    });

    test('maps connectionError to NetworkException', () {
      final e = ApiErrorHandler.handle(
        _dioError(DioExceptionType.connectionError),
      );
      expect(e, isA<NetworkException>());
    });

    test('401 → AuthenticationException with server message and statusCode', () {
      final e = ApiErrorHandler.handle(_dioError(
        DioExceptionType.badResponse,
        statusCode: 401,
        body: {'message': 'Token has expired'},
      ));
      expect(e, isA<AuthenticationException>());
      expect(e.message, 'Token has expired');
      expect(e.statusCode, 401);
    });

    test('401 without a message body → default session-expired message', () {
      final e = ApiErrorHandler.handle(_dioError(
        DioExceptionType.badResponse,
        statusCode: 401,
        body: 'not-a-map',
      ));
      expect(e, isA<AuthenticationException>());
      expect(e.message, contains('login again'));
    });

    test('403 → ForbiddenException', () {
      final e = ApiErrorHandler.handle(_dioError(
        DioExceptionType.badResponse,
        statusCode: 403,
        body: {'message': 'Not allowed'},
      ));
      expect(e, isA<ForbiddenException>());
      expect(e.message, 'Not allowed');
      expect(e.statusCode, 403);
    });

    test('422 → ValidationException with parsed fieldErrors, message = first field error', () {
      final e = ApiErrorHandler.handle(_dioError(
        DioExceptionType.badResponse,
        statusCode: 422,
        body: {
          'message': 'Validation failed',
          'errors': {
            'email': ['Email is already taken', 'Email is invalid'],
            'phone': ['Phone is required'],
          },
        },
      )) as ValidationException;

      expect(e.fieldErrors['email'], ['Email is already taken', 'Email is invalid']);
      expect(e.fieldErrors['phone'], ['Phone is required']);
      // The user should see the first actionable field error, not the generic message.
      expect(e.message, 'Email is already taken');
      expect(e.statusCode, 422);
    });

    test('422 with no errors map → falls back to server message, empty fieldErrors', () {
      final e = ApiErrorHandler.handle(_dioError(
        DioExceptionType.badResponse,
        statusCode: 422,
        body: {'message': 'Bad input'},
      )) as ValidationException;
      expect(e.message, 'Bad input');
      expect(e.fieldErrors, isEmpty);
    });

    test('500 and above → ServerException carrying the status code', () {
      for (final code in [500, 502, 503]) {
        final e = ApiErrorHandler.handle(_dioError(
          DioExceptionType.badResponse,
          statusCode: code,
        ));
        expect(e, isA<ServerException>(), reason: 'status $code');
        expect(e.statusCode, code);
      }
    });

    test('other 4xx → plain ApiException with server message', () {
      final e = ApiErrorHandler.handle(_dioError(
        DioExceptionType.badResponse,
        statusCode: 404,
        body: {'message': 'Resource not found'},
      ));
      expect(e.runtimeType, ApiException);
      expect(e.message, 'Resource not found');
      expect(e.statusCode, 404);
    });

    test('cancel → plain ApiException("Request cancelled")', () {
      final e = ApiErrorHandler.handle(_dioError(DioExceptionType.cancel));
      expect(e.runtimeType, ApiException);
      expect(e.message, 'Request cancelled');
    });

    test('non-Dio error → ApiException wrapping toString()', () {
      final e = ApiErrorHandler.handle(StateError('boom'));
      expect(e.runtimeType, ApiException);
      expect(e.message, contains('boom'));
    });
  });
}
