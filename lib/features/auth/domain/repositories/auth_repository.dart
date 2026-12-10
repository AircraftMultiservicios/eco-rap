import '../../../../core/errors/failures.dart';
import '../../../../core/network/api_result.dart';
import '../entities/user.dart';

abstract class AuthRepository {
  Future<ApiResult<User>> login({
    required String email,
    required String password,
  });

  Future<ApiResult<User>> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String role,
    String? vehiclePlate,
    String? vehicleModel,
  });

  Future<ApiResult<void>> logout();
}