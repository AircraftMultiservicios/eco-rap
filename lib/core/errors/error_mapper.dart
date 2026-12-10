import 'package:dio/dio.dart';
import 'exceptions.dart';
import 'failures.dart';

class ErrorMapper {
  ErrorMapper._();

  static Failure mapExceptionToFailure(Object error) {
    if (error is ServerException) {
      return ServerFailure(error.message);
    }
    if (error is NetworkException) {
      return NetworkFailure(error.message);
    }
    if (error is AuthException) {
      return AuthFailure(error.message);
    }
    if (error is CacheException) {
      return CacheFailure(error.message);
    }
    if (error is DioException) {
      return _mapDioException(error);
    }
    return const UnknownFailure();
  }

  static Failure _mapDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkFailure('La conexión tardó demasiado');
      case DioExceptionType.connectionError:
        return const NetworkFailure();
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode;
        final data = e.response?.data;
        final serverMsg = (data is Map && data['message'] is String)
            ? data['message'] as String
            : 'Error del servidor';
        if (status == 401 || status == 403) {
          return AuthFailure(serverMsg);
        }
        return ServerFailure(serverMsg);
      case DioExceptionType.cancel:
        return const UnknownFailure('Solicitud cancelada');
      default:
        return const UnknownFailure();
    }
  }
}