import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../viewmodels/ride_viewmodel.dart';

class RideRequestSheet extends StatefulWidget {
  final double distanceInKm;
  final double durationInMin;
  final double minFare;
  final double maxFare;
  final TextEditingController fareController;
  final List<double> pickupCoordinates;
  final List<double> destinationCoordinates;
  final VoidCallback onRideRequested;

  const RideRequestSheet({
    super.key,
    required this.distanceInKm,
    required this.durationInMin,
    required this.minFare,
    required this.maxFare,
    required this.fareController,
    required this.pickupCoordinates,
    required this.destinationCoordinates,
    required this.onRideRequested,
  });

  @override
  State<RideRequestSheet> createState() => _RideRequestSheetState();
}

class _RideRequestSheetState extends State<RideRequestSheet> {
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RideViewModel>();
    
    // Esto hace que el panel se adapte cuando el teclado se abre
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40, 
                height: 4, 
                decoration: BoxDecoration(
                  color: Colors.grey[600], 
                  borderRadius: BorderRadius.circular(2)
                )
              ),
              const SizedBox(height: 20),
              const Text(
                'Detalles del viaje', 
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildInfoColumn(Icons.route, '${widget.distanceInKm.toStringAsFixed(1)} km', 'Distancia'),
                  Container(width: 1, height: 40, color: Colors.grey),
                  _buildInfoColumn(Icons.access_time, '${widget.durationInMin.toStringAsFixed(0)} min', 'Tiempo est.'),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Tu oferta', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(
                    width: 120,
                    child: TextField(
                      controller: widget.fareController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green),
                      textAlign: TextAlign.right,
                      decoration: const InputDecoration(
                        prefixText: '\$ ',
                        prefixStyle: TextStyle(color: Colors.green, fontSize: 24),
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Rango permitido: \$${widget.minFare.toStringAsFixed(0)} - \$${widget.maxFare.toStringAsFixed(0)}',
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: vm.isLoading ? null : () async {
                  final double offeredFare = double.tryParse(widget.fareController.text) ?? 0.0;
                  
                  if (offeredFare < widget.minFare) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('La oferta mínima es \$${widget.minFare.toStringAsFixed(0)}'), backgroundColor: Colors.red),
                    );
                    return;
                  }
                  if (offeredFare > widget.maxFare) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('La oferta máxima es \$${widget.maxFare.toStringAsFixed(0)}'), backgroundColor: Colors.red),
                    );
                    return;
                  }

                  final success = await vm.requestRide(
                    pickupCoordinates: widget.pickupCoordinates,
                    destinationCoordinates: widget.destinationCoordinates,
                    distanceKm: widget.distanceInKm,
                    durationMin: widget.durationInMin,
                    offeredFare: offeredFare,
                  );

                  if (!context.mounted) return;

                  if (success) {
                    Navigator.pop(context); 
                    widget.onRideRequested(); 
                  } else {
                    setState(() {}); 
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(vm.errorMessage ?? 'Error al pedir viaje'), backgroundColor: Colors.red),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[700],
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: vm.isLoading 
                    ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Solicitar Viaje', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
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