import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final requestOptions = RequestOptions(path: '/test');

  group('mapDioExceptionToFailure', () {
    test('maps connection timeout to NetworkFailure', () {
      final error = DioException(
        requestOptions: requestOptions,
        type: DioExceptionType.connectionTimeout,
      );

      expect(mapDioExceptionToFailure(error), isA<NetworkFailure>());
    });

    test('maps 401 response to UnauthorizedFailure with detail', () {
      final error = DioException(
        requestOptions: requestOptions,
        type: DioExceptionType.badResponse,
        response: Response<Map<String, Object?>>(
          requestOptions: requestOptions,
          statusCode: 401,
          data: const {'detail': 'Token has expired'},
        ),
      );

      final failure = mapDioExceptionToFailure(error);
      expect(failure, isA<UnauthorizedFailure>());
      expect(failure.message, 'Token has expired');
    });

    test('maps 403 response to ForbiddenFailure', () {
      final error = DioException(
        requestOptions: requestOptions,
        type: DioExceptionType.badResponse,
        response: Response<Map<String, Object?>>(
          requestOptions: requestOptions,
          statusCode: 403,
          data: const {'detail': 'Access denied'},
        ),
      );

      final failure = mapDioExceptionToFailure(error);
      expect(failure, isA<ForbiddenFailure>());
      expect(failure.message, 'Access denied');
    });

    test('maps 404 response to NotFoundFailure', () {
      final error = DioException(
        requestOptions: requestOptions,
        type: DioExceptionType.badResponse,
        response: Response<Map<String, Object?>>(
          requestOptions: requestOptions,
          statusCode: 404,
          data: const {'detail': 'Playlist not found'},
        ),
      );

      final failure = mapDioExceptionToFailure(error);
      expect(failure, isA<NotFoundFailure>());
      expect(failure.message, 'Playlist not found');
    });

    test('maps 422 FastAPI list detail to ValidationFailure', () {
      final error = DioException(
        requestOptions: requestOptions,
        type: DioExceptionType.badResponse,
        response: Response<Map<String, Object?>>(
          requestOptions: requestOptions,
          statusCode: 422,
          data: const {
            'detail': [
              {'msg': 'value is not a valid email address'},
            ],
          },
        ),
      );

      final failure = mapDioExceptionToFailure(error);
      expect(failure, isA<ValidationFailure>());
      expect(failure.message, 'value is not a valid email address');
    });

    test('maps 500 response to ServerFailure', () {
      final error = DioException(
        requestOptions: requestOptions,
        type: DioExceptionType.badResponse,
        response: Response<Map<String, Object?>>(
          requestOptions: requestOptions,
          statusCode: 500,
          data: const {'detail': 'Internal error'},
        ),
      );

      final failure = mapDioExceptionToFailure(error);
      expect(failure, isA<ServerFailure>());
      expect((failure as ServerFailure).statusCode, 500);
    });
  });
}
