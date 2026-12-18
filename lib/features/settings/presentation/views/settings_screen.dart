import 'package:dio/dio.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../../auth/presentation/views/terms_screen.dart';
import '../../../auth/presentation/views/privacy_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _currentRole = 'passenger';
  bool _isLoadingRole = false;

  @override
  void initState() {
    super.initState();
    _loadRole();
  }

  Future<void> _loadRole() async {
    final role = await SecureStorage.instance.getUserRole();
    if (mounted && role != null) {
      setState(() => _currentRole = role);
    }
  }

  Future<void> _changeRole() async {
    final newRole = _currentRole == 'passenger' ? 'driver' : 'passenger';
    final isGoingToDriver = newRole == 'driver';

    final plateCtrl = TextEditingController();
    final modelCtrl = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.grey[850],
          title: Text(
            isGoingToDriver ? 'Cambiar a Conductor' : 'Cambiar a Pasajero',
            style: const TextStyle(color: Colors.white),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isGoingToDriver
                    ? 'Para ser conductor necesitas registrar tu vehículo.'
                    : '¿Seguro que quieres cambiar a modo pasajero?',
                style: const TextStyle(color: Colors.grey),
              ),
              if (isGoingToDriver) ...[
                const SizedBox(height: 16),
                TextField(
                  controller: plateCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Placa del vehículo',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: modelCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Modelo del vehículo',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: isGoingToDriver ? Colors.green[700] : Colors.blue[700],
              ),
              child: const Text('Confirmar'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    setState(() => _isLoadingRole = true);

    try {
      final response = await DioClient.instance.dio.put(
        '/auth/role',
        data: {
          'newRole': newRole,
          if (isGoingToDriver) 'vehiclePlate': plateCtrl.text.trim(),
          if (isGoingToDriver) 'vehicleModel': modelCtrl.text.trim(),
        },
      );

      final newToken = response.data['token'] as String;
      final updatedUser = response.data['user'];

      await SecureStorage.instance.saveTokens(accessToken: newToken);
      await SecureStorage.instance.saveUserRole(updatedUser['role']);
      await SecureStorage.instance.saveUserData(
        name: updatedUser['name'],
        email: updatedUser['email'],
        phone: updatedUser['phone'],
        rating: (updatedUser['rating'] as num?)?.toDouble(),
        vehiclePlate: updatedUser['vehiclePlate'],
        vehicleModel: updatedUser['vehicleModel'],
      );

      if (!mounted) return;
      setState(() {
        _currentRole = updatedUser['role'];
        _isLoadingRole = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Rol actualizado. Redirigiendo...'),
          backgroundColor: Colors.green,
        ),
      );

      // Redirigimos a la pantalla correspondiente
      if (newRole == 'driver') {
        context.go(AppRoutes.driverHome);
      } else {
        context.go(AppRoutes.passengerHome);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoadingRole = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al cambiar de rol: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración'),
        backgroundColor: Colors.grey[900],
        foregroundColor: Colors.white,
      ),
      backgroundColor: Colors.grey[900],
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildOption(
            context,
            icon: Icons.description_outlined,
            title: 'Términos y Condiciones',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const TermsScreen()),
            ),
          ),
          const SizedBox(height: 12),
          _buildOption(
            context,
            icon: Icons.privacy_tip_outlined,
            title: 'Política de Privacidad',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const PrivacyScreen()),
            ),
          ),
          const SizedBox(height: 12),
          _buildOption(
            context,
            icon: Icons.info_outline,
            title: 'Acerca de EcoRap',
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  backgroundColor: Colors.grey[850],
                  title: const Text('Acerca de EcoRap', style: TextStyle(color: Colors.white)),
                  content: const Text(
                    'EcoRap es una plataforma que conecta pasajeros con conductores para servicios de transporte.\n\nVersión 1.0.0',
                    style: TextStyle(color: Colors.grey),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cerrar'),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          _buildOption(
            context,
            icon: _currentRole == 'passenger' ? Icons.drive_eta : Icons.person,
            title: _currentRole == 'passenger' ? 'Cambiar a Conductor' : 'Cambiar a Pasajero',
            trailing: _isLoadingRole
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : null,
            onTap: _isLoadingRole ? null : _changeRole,
          ),
        ],
      ),
    );
  }

  Widget _buildOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback? onTap,
    Widget? trailing,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[850],
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.grey),
        title: Text(title, style: const TextStyle(color: Colors.white)),
        trailing: trailing ?? const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
        onTap: onTap,
      ),
    );
  }
}