import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../viewmodels/driver_viewmodel.dart';

class AvailableRidesSheet extends StatelessWidget {
  final Function(String) onAcceptRide;

  const AvailableRidesSheet({super.key, required this.onAcceptRide});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DriverViewModel>();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[600], borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Viajes Disponibles', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                IconButton(
                  icon: const Icon(Icons.refresh, color: Colors.blue),
                  onPressed: () => vm.loadPendingRides(),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (vm.isLoading)
              const Center(child: CircularProgressIndicator())
            else if (vm.availableRides.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32.0),
                child: Text('No hay viajes disponibles en este momento.', style: TextStyle(color: Colors.grey)),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: vm.availableRides.length,
                  itemBuilder: (context, index) {
                    final ride = vm.availableRides[index];
                    return Card(
                      color: Colors.grey[850],
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Información del viaje a la izquierda
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Viaje a ${ride.distanceKm.toStringAsFixed(1)} km', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 4),
                                Text('Tiempo: ${ride.durationMin.toStringAsFixed(0)} min', style: const TextStyle(color: Colors.grey, fontSize: 14)),
                              ],
                            ),
                            // Precio y Botón a la derecha
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('\$${ride.offeredFare.toStringAsFixed(0)}', style: const TextStyle(color: Colors.green, fontSize: 20, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    // 👇 BOTÓN DE DESCARTAR (La X)
                                    IconButton(
                                      icon: const Icon(Icons.close, color: Colors.grey, size: 20),
                                      onPressed: () {
                                        vm.discardRide(ride.id!);
                                      },
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                    ),
                                    const SizedBox(width: 8),
                                    // Botón de Aceptar
                                    ElevatedButton(
                                      onPressed: () => onAcceptRide(ride.id!),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green[700],
                                        minimumSize: const Size(80, 36),
                                        padding: const EdgeInsets.symmetric(horizontal: 12),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                      ),
                                      child: const Text('Aceptar', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}