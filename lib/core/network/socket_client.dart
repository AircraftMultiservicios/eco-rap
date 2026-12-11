import 'package:socket_io_client/socket_io_client.dart' as io;
import '../constants/api_constants.dart';

class SocketClient {
  SocketClient._();
  static final SocketClient instance = SocketClient._();

  io.Socket? _socket;

  void connect() {
    if (_socket != null && _socket!.connected) return;

    _socket = io.io(
      ApiConstants.baseUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect() 
          .build(),
    );

    _socket!.connect();

    _socket!.onConnect((_) {
      print('🔌 Conectado al servidor de WebSockets de Node.js');
    });

    _socket!.onDisconnect((_) {
      print('🔌 Desconectado del servidor de WebSockets');
    });

    _socket!.onConnectError((err) {
      print('❌ Error de conexión Socket: $err');
    });
  }

  void disconnect() {
    _socket?.disconnect();
    _socket = null;
  }

  void listen(String event, Function(dynamic) handler) {
    _socket?.on(event, handler);
  }

  void stopListening(String event) {
    _socket?.off(event);
  }

  void emit(String event, dynamic data) {
    if (_socket != null && _socket!.connected) {
      _socket!.emit(event, data);
    } else {
      print('⚠️ No se puede emitir $event, el socket no está conectado.');
    }
  }

  void joinRide(String rideId) {
    if (_socket == null) return;
    if (_socket!.connected) {
      _socket!.emit('join_ride', rideId);
    } else {
      _socket!.onConnect((_) => _socket!.emit('join_ride', rideId));
    }
  }

  // 👇 NUEVA FUNCIÓN BLINDADA PARA CONDUCTORES
  void driverOnline(String driverId, double lat, double lng) {
    if (_socket == null) return;

    void emitOnline() {
      _socket!.emit('driver_online', {
        'driverId': driverId,
        'lat': lat,
        'lng': lng,
      });
      print('🚗 Conductor $driverId reportado en línea en $lat, $lng');
    }

    if (_socket!.connected) {
      emitOnline();
    } else {
      _socket!.onConnect((_) => emitOnline());
    }
  }

  void driverOffline(String driverId) {
    if (_socket != null && _socket!.connected) {
      _socket!.emit('driver_offline', driverId);
      print('🚗 Conductor $driverId se desconectó');
    }
  }

  void getAvailableDrivers() {
    if (_socket != null && _socket!.connected) {
      _socket!.emit('get_available_drivers', {});
      print('🔍 Solicitando lista de conductores disponibles');
    } else {
      _socket?.onConnect((_) => _socket!.emit('get_available_drivers', {}));
    }
  }
}