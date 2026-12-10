import 'package:material_ui/material_ui.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../../../core/network/api_result.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthRepository _repository;

  AuthViewModel(this._repository);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  User? _user;
  User? get user => _user;

  bool get isDriver => _user?.role == 'driver';
  bool get isPassenger => _user?.role == 'passenger';

  Future<bool> login({required String email, required String password}) async {
    _setLoading(true);
    _errorMessage = null;
    
    final result = await _repository.login(email: email, password: password);
    _setLoading(false);

    switch (result) {
      case ApiSuccess(:final data):
        _user = data;
        notifyListeners();
        return true;
      case ApiError(:final failure):
        _errorMessage = failure.message;
        notifyListeners();
        return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String role,
    String? vehiclePlate,
    String? vehicleModel,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    final result = await _repository.register(
      name: name,
      email: email,
      password: password,
      phone: phone,
      role: role,
      vehiclePlate: vehiclePlate,
      vehicleModel: vehicleModel,
    );
    _setLoading(false);

    switch (result) {
      case ApiSuccess(:final data):
        _user = data;
        notifyListeners();
        return true;
      case ApiError(:final failure):
        _errorMessage = failure.message;
        notifyListeners();
        return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}