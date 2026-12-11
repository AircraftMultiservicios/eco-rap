import 'package:material_ui/material_ui.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/network/socket_client.dart';
import '../../../../core/storage/secure_storage.dart'; // Para obtener el ID
import '../../data/models/ride_model.dart';
import '../../domain/repositories/driver_repository.dart';

class DriverViewModel extends ChangeNotifier {
  final DriverRepository _repository;

  DriverViewModel(this._repository);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  RideModel? _incomingRide;
  RideModel? get incomingRide => _incomingRide;

  RideModel? _activeRide;
  RideModel? get activeRide => _activeRide;

  bool _isOnline = false;
  bool get isOnline => _isOnline;

  String _rideStep = 'accepted'; 
  String get rideStep => _rideStep;

  List<RideModel> _availableRides = [];
  List<RideModel> get availableRides => _availableRides;

  void toggleOnlineStatus(double currentLat, double currentLng) async {
    _isOnline = !_isOnline;
    final driverId = await SecureStorage.instance.getUserId();
    
    if (_isOnline) {
      SocketClient.instance.connect();
      
      // 👇 Avisamos al backend que estamos en línea
      if (driverId != null) {
        SocketClient.instance.driverOnline(driverId, currentLat, currentLng);
      }

      SocketClient.instance.listen('new_ride_request', (data) {
        if (_activeRide != null || _incomingRide != null) return; 
        try {
          final ride = RideModel.fromJson(data as Map<String, dynamic>);
          _incomingRide = ride;
          _availableRides.insert(0, ride); 
          notifyListeners();
        } catch (e) {
          debugPrint('Error parseando el viaje del socket: $e');
        }
      });
    } else {
      if (driverId != null) {
        SocketClient.instance.driverOffline(driverId);
      }
      SocketClient.instance.stopListening('new_ride_request');
      SocketClient.instance.disconnect();
      _incomingRide = null;
      _availableRides = [];
    }
    
    notifyListeners();
  }

  // ... (El resto de funciones como loadPendingRides, discardRide, acceptRide, markAsArrived, startRide, completeRide, clearIncomingRide se quedan exactamente igual)

  Future<void> loadPendingRides() async {
    _setLoading(true);
    final result = await _repository.getPendingRides();
    _setLoading(false);

    switch (result) {
      case ApiSuccess(:final data):
        _availableRides = data;
        notifyListeners();
      case ApiError(:final failure):
        _errorMessage = failure.message;
        notifyListeners();
    }
  }

  void discardRide(String rideId) {
    _availableRides.removeWhere((ride) => ride.id == rideId);
    notifyListeners();
  }

  Future<bool> acceptRide(String rideId) async {
    _incomingRide = null;
    _availableRides.removeWhere((ride) => ride.id == rideId);
    notifyListeners();

    _setLoading(true);
    final result = await _repository.acceptRide(rideId);
    _setLoading(false);

    switch (result) {
      case ApiSuccess(:final data):
        _activeRide = data; 
        _rideStep = 'accepted';
        SocketClient.instance.emit('join_ride', data.id);
        notifyListeners();
        return true;
      case ApiError(:final failure):
        _errorMessage = failure.message;
        notifyListeners();
        return false;
    }
  }

  void markAsArrived() {
    _rideStep = 'arrived';
    notifyListeners();
  }

  Future<bool> startRide() async {
    if (_activeRide?.id == null) return false;

    _setLoading(true);
    final result = await _repository.startRide(_activeRide!.id!);
    _setLoading(false);

    switch (result) {
      case ApiSuccess(:final data):
        _activeRide = data;
        _rideStep = 'in_progress';
        notifyListeners();
        return true;
      case ApiError(:final failure):
        _errorMessage = failure.message;
        notifyListeners();
        return false;
    }
  }

  Future<bool> completeRide() async {
    if (_activeRide?.id == null) return false;

    _setLoading(true);
    final result = await _repository.completeRide(_activeRide!.id!);
    _setLoading(false);

    switch (result) {
      case ApiSuccess(:final data):
        _activeRide = null;
        _rideStep = 'accepted';
        notifyListeners();
        return true;
      case ApiError(:final failure):
        _errorMessage = failure.message;
        notifyListeners();
        return false;
    }
  }

  void clearIncomingRide() {
    _incomingRide = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  @override
  void dispose() {
    SocketClient.instance.stopListening('new_ride_request');
    SocketClient.instance.disconnect();
    super.dispose();
  }
}