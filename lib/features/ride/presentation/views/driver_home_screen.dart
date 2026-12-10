import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../../../core/network/socket_client.dart'; 
import '../../data/datasources/driver_remote_datasource.dart';
import '../../data/repositories/driver_repository_impl.dart';
import '../viewmodels/driver_viewmodel.dart';
import 'ride_history_screen.dart';
import '../../../profile/presentation/views/profile_screen.dart';

class DriverHomeScreen extends StatelessWidget {
  const DriverHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => DriverViewModel(DriverRepositoryImpl(DriverRemoteDataSource())),
      child: const _DriverHomeView(),
    );
  }
}

class _DriverHomeView extends StatefulWidget {
  const _DriverHomeView();

  @override
  State<_DriverHomeView> createState() => _DriverHomeViewState();
}

class _DriverHomeViewState extends State<_DriverHomeView> {
  final MapController _mapController = MapController();
  final Dio _dio = Dio();
  
  LatLng _currentCenter = const LatLng(4.6097, -74.0817);
  bool _isLoadingLocation = true;
  bool _hasLocationPermission = false;
  
  StreamSubscription<Position>? _positionStreamSubscription;
  List<LatLng> _currentRoute = [];
  bool _isLoadingRoute = false;

  // 👇 CANDADO PARA EVITAR PANELES DUPLICADOS
  bool _isIncomingRideSheetOpen = false;

  @override
  void initState() {
    super.initState();
    _getUserLocation();
  }

  @override
  void dispose() {
    _positionStreamSubscription?.cancel();
    super.dispose();
  }

  Future<void> _getUserLocation() async {
    setState(() => _isLoadingLocation = true);
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() { _isLoadingLocation = false; _hasLocationPermission = false; });
      return;
    }
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() { _isLoadingLocation = false; _hasLocationPermission = false; });
        return;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      setState(() { _isLoadingLocation = false; _hasLocationPermission = false; });
      return;
    }
    Position position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
    if (!mounted) return;
    setState(() {
      _currentCenter = LatLng(position.latitude, position.longitude);
      _isLoadingLocation = false;
      _hasLocationPermission = true;
    });
    _mapController.move(_currentCenter, 16.0);
  }

  Future<void> _drawRoute(LatLng targetLocation) async {
    setState(() => _isLoadingRoute = true);
    try {
      final start = '${_currentCenter.longitude},${_currentCenter.latitude}';
      final end = '${targetLocation.longitude},${targetLocation.latitude}';
      final url = 'https://router.project-osrm.org/route/v1/driving/$start;$end?overview=full&geometries=geojson';

      final response = await _dio.get(url, options: Options(headers: {'User-Agent': 'com.tuempresa.ride_app'}));
      if (!mounted) return;

      final data = response.data;
      if (data['routes'] != null && (data['routes'] as List).isNotEmpty) {
        final geometry = data['routes'][0]['geometry']['coordinates'] as List;
        final List<LatLng> points = geometry.map((coord) => LatLng(coord[1] as double, coord[0] as double)).toList();
        
        setState(() {
          _currentRoute = points;
          _isLoadingRoute = false;
        });

        _mapController.fitCamera(
          CameraFit.bounds(
            bounds: LatLngBounds.fromPoints([_currentCenter, targetLocation]),
            padding: const EdgeInsets.all(50),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoadingRoute = false);
    }
  }

  void _startTrackingLocation(String rideId) {
    final LocationSettings locationSettings = const LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: 10);
    
    _positionStreamSubscription = Geolocator.getPositionStream(locationSettings: locationSettings).listen((Position position) {
      if (!mounted) return;
      
      final newLatLng = LatLng(position.latitude, position.longitude);
      setState(() { _currentCenter = newLatLng; });
      _mapController.move(newLatLng, _mapController.camera.zoom);

      SocketClient.instance.emit('driver_location', {
        'rideId': rideId,
        'driverId': 'driver_id',
        'lat': position.latitude,
        'lng': position.longitude,
      });
    });
  }

  Future<void> _logout(BuildContext context) async {
    await SecureStorage.instance.clearSession();
    if (context.mounted) context.go(AppRoutes.login);
  }

  void _showIncomingRideSheet(BuildContext context, DriverViewModel vm) {
    final ride = vm.incomingRide;
    if (ride == null) return;

    // 👇 Ponemos el candado en true para que no se abra otro
    _isIncomingRideSheetOpen = true;

    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (bottomSheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[600], borderRadius: BorderRadius.circular(2))),
                const SizedBox(height: 20),
                const Text('¡Nuevo viaje disponible!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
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
                          Navigator.pop(bottomSheetContext);
                          vm.clearIncomingRide();
                          _isIncomingRideSheetOpen = false; // 👈 Liberamos el candado
                        },
                        style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.grey), minimumSize: const Size(0, 56)),
                        child: const Text('Rechazar'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: vm.isLoading ? null : () async {
                          final success = await vm.acceptRide();
                          if (!bottomSheetContext.mounted) return;
                          
                          if (success) {
                            Navigator.pop(bottomSheetContext);
                            _isIncomingRideSheetOpen = false; // 👈 Liberamos el candado
                            
                            final passengerLoc = LatLng(ride.pickupCoordinates[1], ride.pickupCoordinates[0]);
                            _drawRoute(passengerLoc);
                            _startTrackingLocation(ride.id!); 
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(vm.errorMessage ?? 'Error al aceptar'), backgroundColor: Colors.red));
                            _isIncomingRideSheetOpen = false; // 👈 Liberamos el candado si falla
                          }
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
    ).then((_) {
      // Si el usuario cierra el panel deslizándolo (aunque enableDrag está en false), nos aseguramos de liberar el candado
      _isIncomingRideSheetOpen = false;
    });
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

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DriverViewModel>();

    // 👇 AQUÍ EVALUAMOS EL CANDADO
    if (vm.incomingRide != null && vm.incomingRide!.status == 'pending' && !_isIncomingRideSheetOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showIncomingRideSheet(context, vm);
      });
    }

    final bool hasActiveRide = vm.activeRide != null;
    
    final LatLng? passengerLoc = hasActiveRide ? LatLng(vm.activeRide!.pickupCoordinates[1], vm.activeRide!.pickupCoordinates[0]) : null;
    final LatLng? destinationLoc = hasActiveRide ? LatLng(vm.activeRide!.destinationCoordinates[1], vm.activeRide!.destinationCoordinates[0]) : null;

    Widget _buildActionButton() {
      if (!hasActiveRide) {
        return ElevatedButton.icon(
          icon: Icon(vm.isOnline ? Icons.pause_circle_filled : Icons.play_circle_fill),
          label: Text(vm.isOnline ? 'Desconectarse' : 'Conectarse a recibir viajes'),
          style: ElevatedButton.styleFrom(
            backgroundColor: vm.isOnline ? Colors.red[700] : Colors.green[700],
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            minimumSize: const Size(double.infinity, 56),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          onPressed: () {
            vm.toggleOnlineStatus();
            if (vm.isOnline) {
              _startTrackingLocation(''); 
            } else {
              _positionStreamSubscription?.cancel();
            }
          },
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
          onPressed: () {
            vm.markAsArrived();
          },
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
          onPressed: () async {
            final success = await vm.startRide(); 
            if (success && destinationLoc != null) {
              setState(() => _currentRoute = []); 
              _drawRoute(destinationLoc);
            }
          },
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
          onPressed: () async {
            final success = await vm.completeRide(); 
            if (success) {
              setState(() { _currentRoute = []; });
              _positionStreamSubscription?.cancel();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('¡Viaje completado con éxito!'), backgroundColor: Colors.green),
              );
            }
          },
        );
      }
    }

    return Scaffold(
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.green[800]),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(Icons.directions_car, size: 60, color: Colors.white),
                  SizedBox(height: 10),
                  Text('Conductor', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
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
              leading: const Icon(Icons.history), 
              title: const Text('Historial de Viajes'), 
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const RideHistoryScreen()));
              }
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red), 
              title: const Text('Cerrar Sesión', style: TextStyle(color: Colors.red)), 
              onTap: () { Navigator.pop(context); _logout(context); }
            ),
          ],
        ),
      ),
      appBar: AppBar(
        title: Text(hasActiveRide ? 'Viaje en Curso' : 'Modo Conductor'),
        backgroundColor: hasActiveRide ? Colors.blue[800] : Colors.green[800],
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(initialCenter: _currentCenter, initialZoom: 15.0),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.tuempresa.ride_app', 
              ),
              
              if (_currentRoute.isNotEmpty)
                PolylineLayer(
                  polylines: [Polyline(points: _currentRoute, strokeWidth: 5.0, color: Colors.blue)],
                ),

              MarkerLayer(
                markers: [
                  if (_hasLocationPermission)
                    Marker(point: _currentCenter, width: 40, height: 40, child: Icon(Icons.directions_car, color: vm.isOnline ? Colors.green : Colors.grey, size: 40)),
                  if (passengerLoc != null && vm.rideStep != 'in_progress')
                    Marker(point: passengerLoc, width: 40, height: 40, child: const Icon(Icons.person_pin_circle, color: Colors.red, size: 40)),
                  if (destinationLoc != null && vm.rideStep == 'in_progress')
                    Marker(point: destinationLoc, width: 40, height: 40, child: const Icon(Icons.location_on, color: Colors.red, size: 40)),
                ],
              ),
            ],
          ),
          
          if (_isLoadingLocation || _isLoadingRoute)
            Container(color: Colors.black.withValues(alpha: 0.3), child: const Center(child: CircularProgressIndicator())),

          Positioned(
            bottom: 140, right: 20,
            child: FloatingActionButton(
              backgroundColor: Colors.white, foregroundColor: Colors.green[800],
              onPressed: _getUserLocation, child: const Icon(Icons.my_location),
            ),
          ),

          SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
                child: _buildActionButton(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}