import '../../../../core/network/api_result.dart';
import '../../data/models/ride_model.dart';

abstract class RideRepository {
  // Método para solicitar un viaje
  Future<ApiResult<RideModel>> requestRide({
    required List<double> pickupCoordinates,
    required List<double> destinationCoordinates,
    required double distanceKm,
    required double durationMin,
    required double offeredFare,
  });

  // Método para obtener un viaje por su ID (para actualizar el estado luego)
  Future<ApiResult<RideModel>> getRideById(String rideId);
}