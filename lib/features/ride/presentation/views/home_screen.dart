import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/storage/secure_storage.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    _redirectBasedOnRole();
  }

  Future<void> _redirectBasedOnRole() async {
    // Leemos el rol directamente del almacenamiento seguro (es instantáneo)
    final role = await SecureStorage.instance.getUserRole();

    if (!mounted) return;

    if (role == 'driver') {
      context.go(AppRoutes.driverHome);
    } else if (role == 'passenger') {
      context.go(AppRoutes.passengerHome);
    } else {
      // Si no hay rol (por algún error), lo mandamos al login por seguridad
      context.go(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Mientras lee el rol del teléfono (toma milisegundos), muestra un loader
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}