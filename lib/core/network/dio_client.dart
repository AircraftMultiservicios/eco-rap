import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../storage/secure_storage.dart';
import 'auth_interceptor.dart';

class DioClient {
  DioClient._();
  static final DioClient instance = DioClient._();

  late final Dio dio = _build();

  Dio _build() {
    final d = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        contentType: Headers.jsonContentType,
        responseType: ResponseType.json,
      ),
    );

    d.interceptors.add(AuthInterceptor(SecureStorage.instance));

    // Logging solo en debug
    assert(() {
      d.interceptors.add(
        LogInterceptor(requestBody: true, responseBody: true, error: true),
      );
      return true;
    }());

    return d;
  }
}