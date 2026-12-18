import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../viewmodels/driver_viewmodel.dart';
import '../../data/models/ride_model.dart';

class IncomingRideSheet extends StatelessWidget {
  final RideModel ride;
  final Function(String) onAccept;

  const IncomingRideSheet({
    super.key,
    required this.ride,
    required this.onAccept,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<DriverViewModel>(
      builder: (context, vm, child) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[600], borderRadius: BorderRadius.circular(2))),
                const SizedBox(height: 20),
                const Text('¡Nuevo viaje disponible!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 20),
                
                // 👇 DATOS DEL PASAJERO CON FOTO
                Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.grey[700],
                      backgroundImage: ride.passengerImageUrl != null && ride.passengerImageUrl!.isNotEmpty
                          ? NetworkImage(ride.passengerImageUrl!)
                          : null,
                      child: ride.passengerImageUrl == null || ride.passengerImageUrl!.isEmpty
                          ? const Icon(Icons.person, color: Colors.white, size: 30)
                          : null,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ride.passengerName ?? 'Pasajero',
                            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.star, color: Colors.amber, size: 16),
                              const SizedBox(width: 4),
                              Text(
                                (ride.passengerRating ?? 5.0).toStringAsFixed(1),
                                style: const TextStyle(color: Colors.grey, fontSize: 14),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildInfoColumn(Icons.route, '${ride.distanceKm.toStringAsFixed(1)} km', 'Distancia'),
                    Container(width: 1, height: 40, color: Colors.grey),
                    _buildInfoColumn(Icons.access_time, '${ride.durationMin.toStringAsFixed(0)} min', 'Tiempo'),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Oferta del pasajero', style: TextStyle(color: Colors.grey, fontSize: 16)),
                    Text('\$${ride.offeredFare.toStringAsFixed(0)}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green)),
                  ],
                ),
                const SizedBox(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: vm.isLoading ? null : () {
                          Navigator.pop(context);
                          vm.clearIncomingRide();
                        },
                        style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.grey), minimumSize: const Size(0, 56)),
                        child: const Text('Rechazar'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: vm.isLoading ? null : () {
                          Navigator.pop(context);
                          onAccept(ride.id!);
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green[700], foregroundColor: Colors.white, minimumSize: const Size(0, 56)),
                        child: vm.isLoading 
                            ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : const Text('Aceptar'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoColumn(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }
}