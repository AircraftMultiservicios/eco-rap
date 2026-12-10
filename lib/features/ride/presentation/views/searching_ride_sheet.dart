import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../viewmodels/ride_viewmodel.dart';

class SearchingRideSheet extends StatelessWidget {
  final RideViewModel vm;
  final VoidCallback onCancelOrFinish;

  const SearchingRideSheet({
    super.key,
    required this.vm,
    required this.onCancelOrFinish,
  });

  @override
  Widget build(BuildContext context) {
    // Escuchamos al ViewModel que nos pasaron por parámetro
    return ChangeNotifierProvider.value(
      value: vm,
      child: Consumer<RideViewModel>(
        builder: (context, viewModel, child) {
          final currentRide = viewModel.currentRide;
          final status = currentRide?.status ?? 'pending';

          return SafeArea(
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
                  
                  // 👇 LÓGICA VISUAL SEGÚN EL ESTADO
                  if (status == 'completed') ...[
                    const Icon(Icons.check_circle, color: Colors.green, size: 80),
                    const SizedBox(height: 20),
                    const Text(
                      '¡Has llegado a tu destino!', 
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)
                    ),
                  ] else ...[
                    if (status == 'pending')
                      const CircularProgressIndicator(color: Colors.green)
                    else
                      const Icon(Icons.directions_car, color: Colors.green, size: 60),
                    
                    const SizedBox(height: 20),
                    
                    Text(
                      status == 'pending' 
                          ? 'Buscando conductor...' 
                          : (status == 'accepted' 
                              ? 'Conductor en camino' 
                              : 'En camino al destino'),
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Ofreciste \$${currentRide?.offeredFare.toStringAsFixed(0) ?? 0}', 
                      style: const TextStyle(color: Colors.grey, fontSize: 16)
                    ),
                  ],
                  
                  const SizedBox(height: 32),
                  
                  // Botón de acción (Cancelar o Finalizar)
                  if (status == 'completed')
                    ElevatedButton(
                      onPressed: () {
                        viewModel.clearRide();
                        Navigator.pop(context);
                        onCancelOrFinish();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green[700],
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 56),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: const Text('Finalizar', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    )
                  else
                    TextButton(
                      onPressed: () {
                        viewModel.clearRide();
                        Navigator.pop(context);
                        onCancelOrFinish();
                      },
                      child: Text(
                        status == 'pending' ? 'Cancelar búsqueda' : 'Cancelar Viaje', 
                        style: const TextStyle(color: Colors.red)
                      ),
                    ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}