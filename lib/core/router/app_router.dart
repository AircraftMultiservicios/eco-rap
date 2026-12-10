import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/presentation/views/login_screen.dart';
import '../../features/auth/presentation/views/register_screen.dart';
import '../../features/ride/presentation/views/home_screen.dart';
import '../../features/ride/presentation/views/driver_home_screen.dart';
import '../../features/ride/presentation/views/passenger_home_screen.dart';
import '../../features/ride/presentation/views/search_destination_screen.dart'; 
import '../storage/secure_storage.dart';

class AppRoutes {
  AppRoutes._();
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';
  static const home = '/home';
  static const driverHome = '/driver-home';
  static const passengerHome = '/passenger-home';
  static const searchDestination = '/search-destination'; 
}

class AppRouter {
  AppRouter._();

  // Llave del root navigator para abrir la pantalla encima de todo
  static final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    redirect: (context, state) async {
      final hasSession = await SecureStorage.instance.hasSession();
      final isLoggingIn = state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.register;

      // Si no hay sesión y no está en login/registro, lo mandamos a login
      if (!hasSession && !isLoggingIn) return AppRoutes.login;
      
      // Si hay sesión y está en login/registro, lo mandamos al home
      if (hasSession && isLoggingIn) return AppRoutes.home;
      
      // Si está en el splash, lo mandamos al home
      if (state.matchedLocation == AppRoutes.splash && hasSession) {
        return AppRoutes.home;
      }
      
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (_, __) => const _SplashPlaceholder(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (_, __) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (_, __) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.driverHome,
        builder: (_, __) => const DriverHomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.passengerHome,
        builder: (_, __) => const PassengerHomeScreen(),
      ),
      // Ruta para la búsqueda del destino
      GoRoute(
        path: AppRoutes.searchDestination,
        parentNavigatorKey: _rootNavigatorKey, // Se abre encima de todo
        builder: (_, __) => const SearchDestinationScreen(),
      ),
    ],
  );
}

class _SplashPlaceholder extends StatelessWidget {
  const _SplashPlaceholder();
  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}