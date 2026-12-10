import 'package:material_ui/material_ui.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/network/socket_client.dart';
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

  void toggleOnlineStatus() {
    _isOnline = !_isOnline;
    
    if (_isOnline) {
      SocketClient.instance.connect();
      
      SocketClient.instance.listen('new_ride_request', (data) {
        if (_activeRide != null) return;
        try {
          final ride = RideModel.fromJson(data as Map<String, dynamic>);
          _incomingRide = ride;
          notifyListeners();
        } catch (e) {
          debugPrint('Error parseando el viaje del socket: $e');
        }
      });
    } else {
      SocketClient.instance.stopListening('new_ride_request');
      SocketClient.instance.disconnect();
      _incomingRide = null;
    }
    
    notifyListeners();
  }

  Future<bool> acceptRide() async {
    if (_incomingRide?.id == null) return false;

    _setLoading(true);
    final result = await _repository.acceptRide(_incomingRide!.id!);
    _setLoading(false);

    switch (result) {
      case ApiSuccess(:final data):
        _activeRide = data; 
        _incomingRide = null;
        _rideStep = 'accepted';
        
        // 👇 Nos unimos a la sala del socket para este viaje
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