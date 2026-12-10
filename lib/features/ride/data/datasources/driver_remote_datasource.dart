import 'package:dio/dio.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../models/ride_model.dart';

class DriverRemoteDataSource {
  final Dio _dio = DioClient.instance.dio;

  Future<List<RideModel>> getPendingRides() async {
    try {
      final response = await _dio.get('/rides/pending');
      final List<dynamic> data = response.data as List<dynamic>;
      return data.map((json) => RideModel.fromJson(json as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data?['error']?.toString() ?? 'Error al obtener viajes',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException('Error inesperado: $e');
    }
  }

  Future<RideModel> acceptRide(String rideId) async {
    try {
      final response = await _dio.post('/rides/$rideId/accept');
      return RideModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data?['error']?.toString() ?? 'Error al aceptar viaje',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException('Error inesperado: $e');
    }
  }

  Future<RideModel> makeCounterOffer(String rideId, double counterOffer) async {
    try {
      final response = await _dio.post(
        '/rides/$rideId/counter',
        data: {'counterOffer': counterOffer},
      );
      return RideModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data?['error']?.toString() ?? 'Error al enviar contraoferta',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException('Error inesperado: $e');
    }
  }

  // 👇 NUEVO MÉTODO: Iniciar viaje (PUT /rides/:id/start)
  Future<RideModel> startRide(String rideId) async {
    try {
      final response = await _dio.put('/rides/$rideId/start');
      return RideModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data?['error']?.toString() ?? 'Error al iniciar viaje',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException('Error inesperado: $e');
    }
  }

  // 👇 NUEVO MÉTODO: Completar viaje (PUT /rides/:id/complete)
  Future<RideModel> completeRide(String rideId) async {
    try {
      final response = await _dio.put('/rides/$rideId/complete');
      return RideModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data?['error']?.toString() ?? 'Error al completar viaje',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException('Error inesperado: $e');
    }
  }
}