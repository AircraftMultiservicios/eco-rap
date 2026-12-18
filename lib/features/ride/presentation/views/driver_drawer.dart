import 'package:material_ui/material_ui.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../../profile/presentation/views/profile_screen.dart';
import '../../../profile/presentation/views/earnings_screen.dart';
import '../../../settings/presentation/views/settings_screen.dart'; // 👈 NUEVO
import 'ride_history_screen.dart';

class DriverDrawer extends StatefulWidget {
  final VoidCallback onLogout;

  const DriverDrawer({super.key, required this.onLogout});

  @override
  State<DriverDrawer> createState() => _DriverDrawerState();
}

class _DriverDrawerState extends State<DriverDrawer> {
  String _userName = 'Conductor';
  String? _profileImageUrl;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final data = await SecureStorage.instance.getUserData();
    final name = data['name'] as String?;
    final imageUrl = data['profileImageUrl'] as String?;

    if (!mounted) return;

    setState(() {
      if (name != null && name.isNotEmpty) {
        _userName = name.split(' ').first;
      }
      _profileImageUrl = imageUrl;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: Colors.green[800]),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: Colors.white,
                  backgroundImage: _profileImageUrl != null && _profileImageUrl!.isNotEmpty
                      ? NetworkImage(_profileImageUrl!)
                      : null,
                  child: _profileImageUrl == null || _profileImageUrl!.isEmpty
                      ? const Icon(Icons.directions_car, size: 40, color: Colors.grey)
                      : null,
                ),
                const SizedBox(height: 10),
                Text(
                  _userName,
                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const Text(
                  'Conductor',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Mi Perfil'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.account_balance_wallet_outlined),
            title: const Text('Mis Ganancias'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const EarningsScreen()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('Historial de Viajes'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const RideHistoryScreen()));
            },
          ),
          // 👇 NUEVA OPCIÓN DE CONFIGURACIÓN
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Configuración'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen()));
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Cerrar Sesión', style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pop(context);
              widget.onLogout();
            },
          ),
        ],
      ),
    );
  }
}