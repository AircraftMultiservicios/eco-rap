import 'package:dio/dio.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../models/ride_model.dart';

class RideRemoteDataSource {
  final Dio _dio = DioClient.instance.dio;

  // Crear un viaje (POST /rides)
  Future<RideModel> requestRide({
    required List<double> pickupCoordinates,
    required List<double> destinationCoordinates,
    required double distanceKm,
    required double durationMin,
    required double offeredFare,
  }) async {
    try {
      final response = await _dio.post(
        '/rides',
        data: {
          'pickup': {
            'type': 'Point',
            'coordinates': pickupCoordinates,
          },
          'destination': {
            'type': 'Point',
            'coordinates': destinationCoordinates,
          },
          'distanceKm': distanceKm,
          'durationMin': durationMin,
          'offeredFare': offeredFare,
        },
      );

      return RideModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data?['error']?.toString() ?? 'Error al solicitar el viaje',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException('Error inesperado: $e');
    }
  }

  // Obtener un viaje por ID (GET /rides/:id)
  Future<RideModel> getRideById(String rideId) async {
    try {
      final response = await _dio.get('/rides/$rideId');
      return RideModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data?['error']?.toString() ?? 'Error al obtener el viaje',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException('Error inesperado: $e');
    }
  }

  // 👇 CORRECCIÓN: Obtener el historial de viajes mapeado correctamente
  Future<List<RideModel>> getRideHistory() async {
    try {
      final response = await _dio.get('/rides/history');
      final List<dynamic> data = response.data as List<dynamic>;
      
      // Mapeamos el JSON a nuestros modelos de Flutter
      return data.map((json) => RideModel.fromJson(json as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data?['error']?.toString() ?? 'Error al obtener el historial',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException('Error inesperado: $e');
    }
  }
}