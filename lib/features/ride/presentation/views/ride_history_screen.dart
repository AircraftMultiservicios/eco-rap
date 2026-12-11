import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/datasources/ride_remote_datasource.dart';
import '../viewmodels/ride_history_viewmodel.dart';
import '../../data/models/ride_model.dart';

class RideHistoryScreen extends StatelessWidget {
  const RideHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RideHistoryViewModel(RideRemoteDataSource())..loadHistory(),
      child: const _RideHistoryView(),
    );
  }
}

class _RideHistoryView extends StatelessWidget {
  const _RideHistoryView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RideHistoryViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Viajes'),
        backgroundColor: Colors.grey[900],
        foregroundColor: Colors.white,
      ),
      backgroundColor: Colors.grey[900],
      body: RefreshIndicator(
        onRefresh: () => vm.loadHistory(),
        child: _buildBody(context, vm),
      ),
    );
  }

  Widget _buildBody(BuildContext context, RideHistoryViewModel vm) {
    if (vm.isLoading && vm.rides.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (vm.errorMessage != null && vm.rides.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 50),
            const SizedBox(height: 16),
            Text(vm.errorMessage!, style: const TextStyle(color: Colors.white)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => vm.loadHistory(),
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    if (vm.rides.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: 100),
          Icon(Icons.history, size: 80, color: Colors.grey),
          SizedBox(height: 16),
          Center(
            child: Text(
              'No tienes viajes aún',
              style: TextStyle(color: Colors.grey, fontSize: 18),
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: vm.rides.length,
      itemBuilder: (context, index) {
        final ride = vm.rides[index];
        return _buildRideCard(context, vm, ride);
      },
    );
  }

  Widget _buildRideCard(BuildContext context, RideHistoryViewModel vm, RideModel ride) {
    Color statusColor;
    String statusText;
    
    switch (ride.status) {
      case 'pending':
        statusColor = Colors.orange;
        statusText = 'Pendiente';
        break;
      case 'accepted':
        statusColor = Colors.blue;
        statusText = 'Aceptado';
        break;
      case 'counter_offered':
        statusColor = Colors.purple;
        statusText = 'Contraoferta';
        break;
      case 'completed':
        statusColor = Colors.green;
        statusText = 'Completado';
        break;
      default:
        statusColor = Colors.grey;
        statusText = ride.status ?? 'Desconocido';
    }

    String dateStr = 'Fecha desconocida';
    if (ride.createdAt != null) {
      final d = ride.createdAt!;
      dateStr = '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year} - ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    }

    return Card(
      color: Colors.grey[850],
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  dateStr,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: statusColor),
                      ),
                      child: Text(
                        statusText,
                        style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // 👇 BOTÓN DE BASURA
                    InkWell(
                      onTap: () => _showDeleteDialog(context, vm, ride.id!),
                      child: const Icon(Icons.delete_outline, color: Colors.red, size: 24),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.route, color: Colors.grey, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      '${ride.distanceKm.toStringAsFixed(1)} km',
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ],
                ),
                Text(
                  '\$${ride.offeredFare.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: Colors.green,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(color: Colors.grey, height: 24),
            Row(
              children: [
                const Icon(Icons.location_on, color: Colors.red, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Origen: ${ride.pickupCoordinates[1].toStringAsFixed(4)}, ${ride.pickupCoordinates[0].toStringAsFixed(4)}',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.flag, color: Colors.blue, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Destino: ${ride.destinationCoordinates[1].toStringAsFixed(4)}, ${ride.destinationCoordinates[0].toStringAsFixed(4)}',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // 👇 VENTANA DE CONFIRMACIÓN ANTES DE BORRAR
  void _showDeleteDialog(BuildContext context, RideHistoryViewModel vm, String rideId) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          title: const Text('¿Eliminar viaje?', style: TextStyle(color: Colors.white)),
          content: const Text('Este viaje se borrará permanentemente de tu historial.', style: TextStyle(color: Colors.grey)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                final success = await vm.deleteRide(rideId);
                if (!success && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Error al eliminar el viaje'), backgroundColor: Colors.red),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red[700]),
              child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}