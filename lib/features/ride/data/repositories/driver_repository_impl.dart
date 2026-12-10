import '../../../../core/errors/error_mapper.dart';
import '../../../../core/network/api_result.dart';
import '../../domain/repositories/driver_repository.dart';
import '../datasources/driver_remote_datasource.dart';
import '../models/ride_model.dart';

class DriverRepositoryImpl implements DriverRepository {
  final DriverRemoteDataSource _remoteDataSource;

  DriverRepositoryImpl(this._remoteDataSource);

  @override
  Future<ApiResult<List<RideModel>>> getPendingRides() async {
    try {
      final rides = await _remoteDataSource.getPendingRides();
      return ApiSuccess(rides);
    } catch (e) {
      return ApiError(ErrorMapper.mapExceptionToFailure(e));
    }
  }

  @override
  Future<ApiResult<RideModel>> acceptRide(String rideId) async {
    try {
      final ride = await _remoteDataSource.acceptRide(rideId);
      return ApiSuccess(ride);
    } catch (e) {
      return ApiError(ErrorMapper.mapExceptionToFailure(e));
    }
  }

  @override
  Future<ApiResult<RideModel>> makeCounterOffer(String rideId, double counterOffer) async {
    try {
      final ride = await _remoteDataSource.makeCounterOffer(rideId, counterOffer);
      return ApiSuccess(ride);
    } catch (e) {
      return ApiError(ErrorMapper.mapExceptionToFailure(e));
    }
  }

  @override
  Future<ApiResult<RideModel>> startRide(String rideId) async {
    try {
      final ride = await _remoteDataSource.startRide(rideId);
      return ApiSuccess(ride);
    } catch (e) {
      return ApiError(ErrorMapper.mapExceptionToFailure(e));
    }
  }

  @override
  Future<ApiResult<RideModel>> completeRide(String rideId) async {
    try {
      final ride = await _remoteDataSource.completeRide(rideId);
      return ApiSuccess(ride);
    } catch (e) {
      return ApiError(ErrorMapper.mapExceptionToFailure(e));
    }
  }
}