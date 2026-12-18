import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorage {
  SecureStorage._();
  static final SecureStorage instance = SecureStorage._();

  static const _kAccessToken = 'access_token';
  static const _kRefreshToken = 'refresh_token';
  static const _kUserId = 'user_id';
  static const _kUserRole = 'user_role';
  static const _kUserName = 'user_name';
  static const _kUserEmail = 'user_email';
  static const _kUserPhone = 'user_phone';
  static const _kUserRating = 'user_rating';
  static const _kVehiclePlate = 'vehicle_plate';
  static const _kVehicleModel = 'vehicle_model';
  static const _kProfileImageUrl = 'profile_image_url'; // 👈 NUEVO

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<void> saveTokens({required String accessToken, String? refreshToken}) async {
    await _storage.write(key: _kAccessToken, value: accessToken);
    if (refreshToken != null) await _storage.write(key: _kRefreshToken, value: refreshToken);
  }

  Future<String?> getAccessToken() => _storage.read(key: _kAccessToken);
  Future<String?> getRefreshToken() => _storage.read(key: _kRefreshToken);

  Future<void> saveUserId(String userId) => _storage.write(key: _kUserId, value: userId);
  Future<String?> getUserId() => _storage.read(key: _kUserId);

  Future<void> saveUserRole(String role) => _storage.write(key: _kUserRole, value: role);
  Future<String?> getUserRole() => _storage.read(key: _kUserRole);

  Future<void> saveUserData({
    required String name,
    required String email,
    String? phone,
    double? rating,
    String? vehiclePlate,
    String? vehicleModel,
    String? profileImageUrl, // 👈 NUEVO
  }) async {
    await _storage.write(key: _kUserName, value: name);
    await _storage.write(key: _kUserEmail, value: email);
    if (phone != null) await _storage.write(key: _kUserPhone, value: phone);
    if (rating != null) await _storage.write(key: _kUserRating, value: rating.toString());
    if (vehiclePlate != null) await _storage.write(key: _kVehiclePlate, value: vehiclePlate);
    if (vehicleModel != null) await _storage.write(key: _kVehicleModel, value: vehicleModel);
    if (profileImageUrl != null) await _storage.write(key: _kProfileImageUrl, value: profileImageUrl);
  }

  Future<Map<String, dynamic>> getUserData() async {
    final name = await _storage.read(key: _kUserName);
    final email = await _storage.read(key: _kUserEmail);
    final phone = await _storage.read(key: _kUserPhone);
    final rating = await _storage.read(key: _kUserRating);
    final plate = await _storage.read(key: _kVehiclePlate);
    final model = await _storage.read(key: _kVehicleModel);
    final imageUrl = await _storage.read(key: _kProfileImageUrl);
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'rating': rating != null ? double.tryParse(rating) : 5.0,
      'vehiclePlate': plate,
      'vehicleModel': model,
      'profileImageUrl': imageUrl,
    };
  }

  Future<bool> hasSession() async {
    try {
      final token = await getAccessToken();
      return token != null && token.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  Future<void> clearSession() async {
    await _storage.delete(key: _kAccessToken);
    await _storage.delete(key: _kRefreshToken);
    await _storage.delete(key: _kUserId);
    await _storage.delete(key: _kUserRole);
    await _storage.delete(key: _kUserName);
    await _storage.delete(key: _kUserEmail);
    await _storage.delete(key: _kUserPhone);
    await _storage.delete(key: _kUserRating);
    await _storage.delete(key: _kVehiclePlate);
    await _storage.delete(key: _kVehicleModel);
    await _storage.delete(key: _kProfileImageUrl);
  }
}