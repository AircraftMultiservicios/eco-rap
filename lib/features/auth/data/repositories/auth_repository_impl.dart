import '../../../../core/errors/error_mapper.dart';
import '../../../../core/network/api_result.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remote;

  AuthRepositoryImpl(this._remote);

  @override
  Future<ApiResult<User>> login({
    required String email,
    required String password,
  }) async {
    try {
      final model = await _remote.login(email: email, password: password);
      return ApiSuccess(model.toEntity());
    } catch (e) {
      return ApiError(ErrorMapper.mapExceptionToFailure(e));
    }
  }

  @override
  Future<ApiResult<User>> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String role,
    String? vehiclePlate,
    String? vehicleModel,
  }) async {
    try {
      final model = await _remote.register(
        name: name,
        email: email,
        password: password,
        phone: phone,
        role: role,
        vehiclePlate: vehiclePlate,
        vehicleModel: vehicleModel,
      );
      return ApiSuccess(model.toEntity());
    } catch (e) {
      return ApiError(ErrorMapper.mapExceptionToFailure(e));
    }
  }

  @override
  Future<ApiResult<void>> logout() async {
    try {
      await _remote.logout();
      return const ApiSuccess(null);
    } catch (e) {
      return ApiError(ErrorMapper.mapExceptionToFailure(e));
    }
  }
}