import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/secure_storage.dart';
import '../models/auth_response_model.dart';

class AuthRemoteDataSource {
  final Dio _dio = DioClient.instance.dio;
  final SecureStorage _storage = SecureStorage.instance;

  Future<AuthResponseModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.loginEndpoint,
        data: {'email': email, 'password': password},
        options: Options(extra: {'public': true}), 
      );

      final model = AuthResponseModel.fromJson(response.data as Map<String, dynamic>);

      await _storage.saveTokens(accessToken: model.token);
      await _storage.saveUserId(model.user.id);
      await _storage.saveUserRole(model.user.role); 
      await _storage.saveUserData(
        name: model.user.name,
        email: model.user.email,
        phone: model.user.phone,
        rating: model.user.rating,
        vehiclePlate: model.user.vehiclePlate,
        vehicleModel: model.user.vehicleModel,
        profileImageUrl: model.user.profileImageUrl, // 👈 NUEVO
      );

      return model;
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data?['error']?.toString() ?? 'Error al iniciar sesión',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException('Error inesperado: $e');
    }
  }

  Future<AuthResponseModel> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String role,
    String? vehiclePlate,
    String? vehicleModel,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.registerEndpoint,
        data: {
          'name': name,
          'email': email,
          'password': password,
          'phone': phone,
          'role': role,
          if (role == 'driver') 'vehiclePlate': vehiclePlate,
          if (role == 'driver') 'vehicleModel': vehicleModel,
        },
        options: Options(extra: {'public': true}),
      );

      final model = AuthResponseModel.fromJson(response.data as Map<String, dynamic>);

      await _storage.saveTokens(accessToken: model.token);
      await _storage.saveUserId(model.user.id);
      await _storage.saveUserRole(model.user.role);
      await _storage.saveUserData(
        name: model.user.name,
        email: model.user.email,
        phone: model.user.phone,
        rating: model.user.rating,
        vehiclePlate: model.user.vehiclePlate,
        vehicleModel: model.user.vehicleModel,
        profileImageUrl: model.user.profileImageUrl, // 👈 NUEVO
      );

      return model;
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data?['error']?.toString() ?? 'Error al registrarse',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException('Error inesperado: $e');
    }
  }

  Future<void> logout() async {
    try {
    } catch (_) {
    } finally {
      await _storage.clearSession();
    }
  }
}