import 'package:socket_io_client/socket_io_client.dart' as io;
import '../constants/api_constants.dart';

class SocketClient {
  SocketClient._();
  static final SocketClient instance = SocketClient._();

  io.Socket? _socket;

  void connect() {
    if (_socket != null && _socket!.connected) return;

    // 👇 Limpiamos la URL para que no agregue :0 y use wss:// automáticamente
    String url = ApiConstants.baseUrl;
    // Si la URL termina en :0, lo quitamos
    if (url.endsWith(':0')) {
      url = url.substring(0, url.length - 2);
    }

    _socket = io.io(
      url,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .enableForceNew()
          .enableReconnection()
          .setReconnectionAttempts(10)
          .setReconnectionDelay(2000)
          .build(),
    );

    _socket!.connect();

    _socket!.onConnect((_) {
      print('🔌 Conectado al servidor de WebSockets (Render)');
    });

    _socket!.onDisconnect((reason) {
      print('🔌 Desconectado del servidor de WebSockets. Razón: $reason');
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
      print('✅ join_ride emitido: $rideId');
    } else {
      _socket!.onConnect((_) {
        _socket!.emit('join_ride', rideId);
        print('✅ join_ride emitido tras conectar: $rideId');
      });
    }
  }

  void driverOnline(String driverId, double lat, double lng) {
    if (_socket == null) return;
    void emitOnline() {
      _socket!.emit('driver_online', {
        'driverId': driverId,
        'lat': lat,
        'lng': lng,
      });
      print('🚗 Conductor $driverId en línea.');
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
    }
  }

  void getAvailableDrivers() {
    if (_socket != null && _socket!.connected) {
      _socket!.emit('get_available_drivers', {});
    } else {
      _socket?.onConnect((_) => _socket!.emit('get_available_drivers', {}));
    }
  }
}