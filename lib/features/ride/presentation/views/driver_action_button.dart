import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/network/socket_client.dart';
import '../../../../core/storage/secure_storage.dart';
import '../viewmodels/driver_viewmodel.dart';

class DriverActionButton extends StatelessWidget {
  final DriverViewModel vm;
  final LatLng currentCenter;
  final VoidCallback onToggleOnline;
  final VoidCallback onShowAvailableRides; // 👈 NUEVO
  final VoidCallback onArrived;
  final VoidCallback onStartRide;
  final VoidCallback onCompleteRide;

  const DriverActionButton({
    super.key,
    required this.vm,
    required this.currentCenter,
    required this.onToggleOnline,
    required this.onShowAvailableRides,
    required this.onArrived,
    required this.onStartRide,
    required this.onCompleteRide,
  });

  @override
  Widget build(BuildContext context) {
    final hasActiveRide = vm.activeRide != null;

    if (!hasActiveRide) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (vm.isOnline)
            Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: ElevatedButton.icon(
                icon: const Icon(Icons.list),
                label: const Text('Ver Viajes Disponibles'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[700],
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: onShowAvailableRides, // 👈 Ahora usa su propio callback
              ),
            ),
          ElevatedButton.icon(
            icon: Icon(vm.isOnline ? Icons.pause_circle_filled : Icons.play_circle_fill),
            label: Text(vm.isOnline ? 'Desconectarse' : 'Conectarse a recibir viajes'),
            style: ElevatedButton.styleFrom(
              backgroundColor: vm.isOnline ? Colors.red[700] : Colors.green[700],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
              minimumSize: const Size(double.infinity, 56),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            onPressed: () async {
              if (!vm.isOnline) {
                try {
                  final fcmToken = await FirebaseMessaging.instance.getToken();
                  final driverId = await SecureStorage.instance.getUserId();
                  if (fcmToken != null && driverId != null) {
                    SocketClient.instance.emit('register_device_token', {
                      'userId': driverId,
                      'fcmToken': fcmToken,
                    });
                    print('📱 Token enviado al backend: $fcmToken');
                  }
                } catch (e) {
                  print('⚠️ Error obteniendo token de Firebase: $e');
                }
              }
              onToggleOnline();
            },
          ),
        ],
      );
    } else if (vm.rideStep == 'accepted') {
      return ElevatedButton.icon(
        icon: const Icon(Icons.person_pin_circle),
        label: const Text('Llegué por el pasajero'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue[700],
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        onPressed: onArrived,
      );
    } else if (vm.rideStep == 'arrived') {
      return ElevatedButton.icon(
        icon: const Icon(Icons.navigation),
        label: const Text('Iniciar Viaje al Destino'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green[700],
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        onPressed: onStartRide,
      );
    } else {
      return ElevatedButton.icon(
        icon: const Icon(Icons.check_circle),
        label: const Text('Finalizar Viaje'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red[700],
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        onPressed: onCompleteRide,
      );
    }
  }
}