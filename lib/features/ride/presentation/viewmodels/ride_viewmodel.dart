import 'package:material_ui/material_ui.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/network/socket_client.dart';
import '../../data/models/ride_model.dart';
import '../../domain/repositories/ride_repository.dart';

class RideViewModel extends ChangeNotifier {
  final RideRepository _repository;

  RideViewModel(this._repository);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  RideModel? _currentRide;
  RideModel? get currentRide => _currentRide;

  LatLng? _driverLocation;
  LatLng? get driverLocation => _driverLocation;

  Future<bool> requestRide({
    required List<double> pickupCoordinates,
    required List<double> destinationCoordinates,
    required double distanceKm,
    required double durationMin,
    required double offeredFare,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    final result = await _repository.requestRide(
      pickupCoordinates: pickupCoordinates,
      destinationCoordinates: destinationCoordinates,
      distanceKm: distanceKm,
      durationMin: durationMin,
      offeredFare: offeredFare,
    );

    _setLoading(false);

    switch (result) {
      case ApiSuccess(:final data):
        _currentRide = data;
        
        // 1. Conectamos el socket
        SocketClient.instance.connect();
        
        // 👇 2. Usamos el método seguro que espera a que conecte para unirse
        SocketClient.instance.joinRide(data.id!); 
        
        // 3. Escuchadores de eventos
        SocketClient.instance.listen('ride_accepted', (socketData) {
          try {
            final updatedRide = RideModel.fromJson(socketData as Map<String, dynamic>);
            _currentRide = updatedRide;
            notifyListeners();
            print('🎉 ¡El pasajero recibió que el conductor aceptó!');
          } catch (e) {
            debugPrint('Error parseando viaje aceptado: $e');
          }
        });

        SocketClient.instance.listen('ride_started', (socketData) {
          try {
            final updatedRide = RideModel.fromJson(socketData as Map<String, dynamic>);
            _currentRide = updatedRide;
            notifyListeners();
            print('🚗 ¡El pasajero recibió que el viaje inició!');
          } catch (e) {
            debugPrint('Error parseando viaje iniciado: $e');
          }
        });

        SocketClient.instance.listen('ride_completed', (socketData) {
          try {
            final updatedRide = RideModel.fromJson(socketData as Map<String, dynamic>);
            _currentRide = updatedRide;
            notifyListeners();
            print('🏁 ¡El pasajero recibió que el viaje terminó!');
          } catch (e) {
            debugPrint('Error parseando viaje completado: $e');
          }
        });

        SocketClient.instance.listen('driver_location_update', (socketData) {
          try {
            final lat = (socketData['lat'] as num).toDouble();
            final lng = (socketData['lng'] as num).toDouble();
            _driverLocation = LatLng(lat, lng);
            notifyListeners();
          } catch (e) {
            debugPrint('Error parseando ubicación del conductor: $e');
          }
        });

        notifyListeners();
        return true;
      case ApiError(:final failure):
        _errorMessage = failure.message;
        notifyListeners();
        return false;
    }
  }

  void clearRide() {
    _currentRide = null;
    _driverLocation = null;
    SocketClient.instance.stopListening('ride_accepted');
    SocketClient.instance.stopListening('ride_started');
    SocketClient.instance.stopListening('ride_completed');
    SocketClient.instance.stopListening('driver_location_update');
    SocketClient.instance.disconnect();
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  @override
  void dispose() {
    SocketClient.instance.stopListening('ride_accepted');
    SocketClient.instance.stopListening('ride_started');
    SocketClient.instance.stopListening('ride_completed');
    SocketClient.instance.stopListening('driver_location_update');
    super.dispose();
  }
}