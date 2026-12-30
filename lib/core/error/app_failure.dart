import 'package:dio/dio.dart';

/// Typed domain failure hierarchy for the entire application.
sealed class AppFailure {
  const AppFailure({this.message});

  final String? message;
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure({super.message});
}

final class UnauthorizedFailure extends AppFailure {
  const UnauthorizedFailure({super.message});
}

final class ForbiddenFailure extends AppFailure {
  const ForbiddenFailure({super.message});
}

final class NotFoundFailure extends AppFailure {
  const NotFoundFailure({super.message});
}

final class ValidationFailure extends AppFailure {
  const ValidationFailure({required String super.message, this.statusCode});

  final int? statusCode;
}

final class ServerFailure extends AppFailure {
  const ServerFailure({super.message, this.statusCode});

  final int? statusCode;
}

final class UnknownFailure extends AppFailure {
  const UnknownFailure({super.message, this.cause});

  final Object? cause;
}

/// Lightweight typed result wrapper using Dart 3 sealed classes.
sealed class Result<T> {
  const Result();
}

final class Success<T> extends Result<T> {
  const Success(this.data);

  final T data;
}

final class FailureResult<T> extends Result<T> {
  const FailureResult(this.failure);

  final AppFailure failure;
}

/// Maps [DioException] instances to strongly typed [AppFailure] variants.
AppFailure mapDioExceptionToFailure(DioException error) {
  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
    case DioExceptionType.connectionError:
      return const NetworkFailure();
    case DioExceptionType.cancel:
      return const UnknownFailure(message: 'Request cancelled');
    case DioExceptionType.badCertificate:
      return const NetworkFailure(message: 'Invalid SSL certificate');
    case DioExceptionType.badResponse:
      return _mapStatusCode(
        error.response?.statusCode,
        _extractFastApiDetail(error.response?.data),
      );
    case DioExceptionType.unknown:
      return UnknownFailure(message: error.message, cause: error.error);
  }
}

AppFailure _mapStatusCode(int? statusCode, String? detail) {
  return switch (statusCode) {
    401 => UnauthorizedFailure(message: detail),
    403 => ForbiddenFailure(message: detail),
    404 => NotFoundFailure(message: detail),
    400 || 405 || 409 || 422 => ValidationFailure(
      message: detail ?? 'Invalid request',
      statusCode: statusCode,
    ),
    final int code when code >= 500 => ServerFailure(
      message: detail,
      statusCode: code,
    ),
    _ => UnknownFailure(message: detail),
  };
}

String? _extractFastApiDetail(Object? data) {
  if (data is Map<String, Object?>) {
    final detail = data['detail'];
    if (detail is String && detail.isNotEmpty) {
      return detail;
    }
    if (detail is List<Object?> && detail.isNotEmpty) {
      final first = detail.first;
      if (first is Map<String, Object?> && first['msg'] is String) {
        return first['msg']! as String;
      }
    }
  }
  return null;
}
