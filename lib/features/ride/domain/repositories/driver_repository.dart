import '../../../../core/network/api_result.dart';
import '../../data/models/ride_model.dart';

abstract class DriverRepository {
  Future<ApiResult<List<RideModel>>> getPendingRides();
  Future<ApiResult<RideModel>> acceptRide(String rideId);
  Future<ApiResult<RideModel>> makeCounterOffer(String rideId, double counterOffer);
  Future<ApiResult<RideModel>> startRide(String rideId); // 👈 Nuevo
  Future<ApiResult<RideModel>> completeRide(String rideId); // 👈 Nuevo
}