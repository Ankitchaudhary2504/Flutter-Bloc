import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  ApiException({required this.message, this.statusCode, this.data});

  @override
  String toString() => message;
}

class NetworkException extends ApiException {
  NetworkException(String message) : super(message: message);
}

class ValidationException extends ApiException {
  /// Field-level errors as returned by e.g. Laravel: `{ "email": ["msg"], ... }`
  /// Adjust [ApiErrorHandler._buildValidationException] below to match your
  /// backend's actual validation error shape.
  final Map<String, List<String>> fieldErrors;

  ValidationException(
    String message, {
    super.statusCode,
    super.data,
    this.fieldErrors = const {},
  }) : super(message: message);
}

class AuthenticationException extends ApiException {
  AuthenticationException(String message, {super.data})
      : super(message: message, statusCode: 401);
}

class ForbiddenException extends ApiException {
  ForbiddenException(String message, {super.data})
      : super(message: message, statusCode: 403);
}

class ServerException extends ApiException {
  ServerException(String message, {super.statusCode})
      : super(message: message);
}

/// Converts any thrown error (DioException or otherwise) into an [ApiException]
/// subtype so the rest of the app only ever deals with one error type.
///
/// TODO: this default mapping assumes a JSON body of the shape
/// `{ "message": "...", "errors": { ... } }` on 4xx/5xx responses — adjust the
/// status-code branches and [_buildValidationException] to match your backend.
class ApiErrorHandler {
  static ApiException handle(dynamic error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return NetworkException("Connection timed out. Please check your internet.");
        case DioExceptionType.badResponse:
          final statusCode = error.response?.statusCode;
          final data = error.response?.data;
          if (statusCode == 401) {
            final msg = (data is Map && data['message'] is String)
                ? data['message'] as String
                : "Session expired. Please login again.";
            return AuthenticationException(msg, data: data);
          } else if (statusCode == 403) {
            final msg = (data is Map && data['message'] is String)
                ? data['message'] as String
                : "You do not have permission to perform this action.";
            return ForbiddenException(msg, data: data);
          } else if (statusCode == 422) {
            return _buildValidationException(data, statusCode);
          } else if (statusCode != null && statusCode >= 500) {
            return ServerException("Internal server error. Please try again later.", statusCode: statusCode);
          }
          return ApiException(
            message: (data is Map && data['message'] is String)
                ? data['message'] as String
                : "Something went wrong",
            statusCode: statusCode,
            data: data,
          );
        case DioExceptionType.cancel:
          return ApiException(message: "Request cancelled");
        case DioExceptionType.connectionError:
          return NetworkException("No internet connection.");
        default:
          return ApiException(message: "An unexpected error occurred");
      }
    }
    return ApiException(message: error.toString());
  }

  /// Extract the first field-error message from a 422 body so the user sees
  /// something actionable instead of a generic "Validation failed".
  static ValidationException _buildValidationException(dynamic data, int? statusCode) {
    final Map<String, List<String>> fieldErrors = {};
    String message = (data is Map && data['message'] is String)
        ? data['message'] as String
        : "Validation failed";

    if (data is Map && data['errors'] is Map) {
      final errors = data['errors'] as Map;
      errors.forEach((key, value) {
        if (value is List) {
          fieldErrors[key.toString()] =
              value.map((e) => e.toString()).toList();
        }
      });
      if (fieldErrors.isNotEmpty) {
        message = fieldErrors.values.first.first;
      }
    }

    return ValidationException(
      message,
      statusCode: statusCode,
      data: data,
      fieldErrors: fieldErrors,
    );
  }
}
