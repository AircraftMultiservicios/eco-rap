import '../../../../core/errors/error_mapper.dart';
import '../../../../core/network/api_result.dart';
import '../../domain/repositories/ride_repository.dart';
import '../datasources/ride_remote_datasource.dart';
import '../models/ride_model.dart';

class RideRepositoryImpl implements RideRepository {
  final RideRemoteDataSource _remoteDataSource;

  RideRepositoryImpl(this._remoteDataSource);

  @override
  Future<ApiResult<RideModel>> requestRide({
    required List<double> pickupCoordinates,
    required List<double> destinationCoordinates,
    required double distanceKm,
    required double durationMin,
    required double offeredFare,
  }) async {
    try {
      final ride = await _remoteDataSource.requestRide(
        pickupCoordinates: pickupCoordinates,
        destinationCoordinates: destinationCoordinates,
        distanceKm: distanceKm,
        durationMin: durationMin,
        offeredFare: offeredFare,
      );
      return ApiSuccess(ride);
    } catch (e) {
      return ApiError(ErrorMapper.mapExceptionToFailure(e));
    }
  }

  @override
  Future<ApiResult<RideModel>> getRideById(String rideId) async {
    try {
      final ride = await _remoteDataSource.getRideById(rideId);
      return ApiSuccess(ride);
    } catch (e) {
      return ApiError(ErrorMapper.mapExceptionToFailure(e));
    }
  }
}