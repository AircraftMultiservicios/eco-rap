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

  // 👇 NUEVO MÉTODO PARA ESPERAR LA CONEXIÓN Y UNIRSE A LA SALA
  void joinRide(String rideId) {
    if (_socket == null) {
      print('⚠️ No se puede unir a la sala, el socket no está inicializado.');
      return;
    }

    if (_socket!.connected) {
      _socket!.emit('join_ride', rideId);
      print('✅ join_ride emitido inmediatamente para el viaje: $rideId');
    } else {
      // Si no está conectado, esperamos al evento onConnect
      _socket!.onConnect((_) {
        _socket!.emit('join_ride', rideId);
        print('✅ join_ride emitido tras esperar la conexión para el viaje: $rideId');
      });
      print('⏳ Esperando conexión para emitir join_ride...');
    }
  }
}