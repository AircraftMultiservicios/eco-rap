import 'package:dio/dio.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart'; 

import '../../../../core/router/app_router.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../data/datasources/ride_remote_datasource.dart';
import '../../data/repositories/ride_repository_impl.dart';
import '../viewmodels/ride_viewmodel.dart';
import 'search_destination_screen.dart'; 
import 'ride_history_screen.dart'; 
import 'ride_request_sheet.dart'; 
import 'searching_ride_sheet.dart'; 
import 'active_ride_sheet.dart'; 
import 'rating_sheet.dart'; 
import '../../../profile/presentation/views/profile_screen.dart'; 

class PassengerHomeScreen extends StatelessWidget {
  const PassengerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RideViewModel(RideRepositoryImpl(RideRemoteDataSource())),
      child: const _PassengerHomeView(),
    );
  }
}

class _PassengerHomeView extends StatefulWidget {
  const _PassengerHomeView();

  @override
  State<_PassengerHomeView> createState() => _PassengerHomeViewState();
}

class _PassengerHomeViewState extends State<_PassengerHomeView> {
  final MapController _mapController = MapController();
  final Dio _dio = Dio(); 
  
  LatLng _currentCenter = const LatLng(4.6097, -74.0817); 
  bool _isLoadingLocation = true;
  bool _hasLocationPermission = false;

  LatLng? _destinationPoint;
  List<LatLng> _routePoints = [];
  bool _isLoadingRoute = false;

  double _distanceInKm = 0.0;
  double _durationInMin = 0.0;
  double _minFare = 0.0;
  double _maxFare = 30000.0; 
  final TextEditingController _fareController = TextEditingController();
  
  bool _isSearchingSheetOpen = false;
  bool _isRatingSheetOpen = false;

  @override
  void initState() {
    super.initState();
    _getUserLocation();
    
    // 👇 1. INICIAMOS EL SOCKET DEL PASAJERO AQUÍ
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RideViewModel>().initPassengerSocket();
    });
  }

  @override
  void dispose() {
    _fareController.dispose();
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

  Future<void> _getRoute(LatLng destination) async {
    setState(() {
      _destinationPoint = destination;
      _isLoadingRoute = true;
      _routePoints = []; 
    });

    try {
      final start = '${_currentCenter.longitude},${_currentCenter.latitude}';
      final end = '${destination.longitude},${destination.latitude}';
      final url = 'https://router.project-osrm.org/route/v1/driving/$start;$end?overview=full&geometries=geojson';

      final response = await _dio.get(url, options: Options(headers: {'User-Agent': 'com.tuempresa.ride_app'}));
      if (!mounted) return;

      final data = response.data;
      if (data['routes'] != null && (data['routes'] as List).isNotEmpty) {
        final route = data['routes'][0];
        final geometry = route['geometry']['coordinates'] as List;
        final List<LatLng> points = geometry.map((coord) => LatLng(coord[1] as double, coord[0] as double)).toList();
        final double distanceMeters = route['distance']; 
        final double durationSeconds = route['duration'];
        
        final double distanceKm = distanceMeters / 1000;
        final double suggestedFare = 3000 + (distanceKm * 1600);
        final double minFare = suggestedFare * 0.7;
        final double maxFare = (suggestedFare * 2) > 30000 ? (suggestedFare * 2) : 30000;

        setState(() {
          _routePoints = points;
          _distanceInKm = distanceKm; 
          _durationInMin = durationSeconds / 60; 
          _isLoadingRoute = false;
          _minFare = minFare;
          _maxFare = maxFare;
          _fareController.text = suggestedFare.toStringAsFixed(0);
        });

        _mapController.fitCamera(
          CameraFit.bounds(
            bounds: LatLngBounds.fromPoints([_currentCenter, destination]),
            padding: const EdgeInsets.all(50),
          ),
        );
      } else {
        setState(() => _isLoadingRoute = false);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoadingRoute = false);
    }
  }

  Future<void> _openSearchDestination() async {
    final result = await context.push<LatLng>('/search-destination');
    if (result != null && mounted) _getRoute(result);
  }

  Future<void> _logout(BuildContext context) async {
    await SecureStorage.instance.clearSession();
    if (context.mounted) context.go(AppRoutes.login);
  }

  void _showSearchingRideSheet(BuildContext context, RideViewModel vm) {
    _isSearchingSheetOpen = true;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      isScrollControlled: true, 
      isDismissible: false, 
      enableDrag: false, 
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (bottomSheetContext) {
        return SearchingRideSheet(
          vm: vm,
          role: 'passenger',
          onCancelOrFinish: () {
            _isSearchingSheetOpen = false;
            setState(() {
              _routePoints = [];
              _destinationPoint = null;
            });
          },
        );
      },
    ).then((_) => _isSearchingSheetOpen = false);
  }

  void _showRideRequestSheet() {
    final vm = context.read<RideViewModel>(); 

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      backgroundColor: Colors.grey[900],
      builder: (bottomSheetContext) {
        return ChangeNotifierProvider.value(
          value: vm, 
          child: RideRequestSheet(
            distanceInKm: _distanceInKm,
            durationInMin: _durationInMin,
            minFare: _minFare,
            maxFare: _maxFare,
            fareController: _fareController,
            pickupCoordinates: [_currentCenter.longitude, _currentCenter.latitude],
            destinationCoordinates: [_destinationPoint!.longitude, _destinationPoint!.latitude],
            onRideRequested: () {
              _showSearchingRideSheet(context, vm);
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RideViewModel>();
    final status = vm.currentRide?.status;

    if (status == 'in_progress' && _isSearchingSheetOpen) {
      Navigator.pop(context);
      _isSearchingSheetOpen = false;
    }

    if (status == 'completed' && !_isRatingSheetOpen) {
      _isRatingSheetOpen = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final rideId = vm.currentRide!.id!;
        showModalBottomSheet(
          context: context,
          isDismissible: false,
          backgroundColor: Colors.grey[900],
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
          builder: (context) => RatingSheet(rideId: rideId, role: 'passenger'),
        ).then((_) {
          _isRatingSheetOpen = false;
          vm.clearRide();
          setState(() {
            _routePoints = [];
            _destinationPoint = null;
          });
        });
      });
    }

    if (vm.driverLocation != null && vm.currentRide != null && status == 'in_progress') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _mapController.fitCamera(
            CameraFit.bounds(
              bounds: LatLngBounds.fromPoints([_currentCenter, vm.driverLocation!]),
              padding: const EdgeInsets.all(80),
            ),
          );
        }
      });
    }

    return Scaffold(
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.blue[800]),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(Icons.person, size: 60, color: Colors.white),
                  SizedBox(height: 10),
                  Text('Pasajero', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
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
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Cerrar Sesión', style: TextStyle(color: Colors.red)),
              onTap: () { Navigator.pop(context); _logout(context); },
            ),
          ],
        ),
      ),
      appBar: AppBar(
        title: const Text('Modo Pasajero'),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _currentCenter,
              initialZoom: 15.0,
              onTap: vm.currentRide != null ? null : (tapPosition, point) => _getRoute(point),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.tuempresa.ride_app', 
              ),
              
              if (_routePoints.isNotEmpty)
                PolylineLayer(
                  polylines: [Polyline(points: _routePoints, strokeWidth: 5.0, color: Colors.blue)],
                ),

              MarkerLayer(
                markers: [
                  if (_hasLocationPermission)
                    Marker(point: _currentCenter, width: 40, height: 40, child: const Icon(Icons.my_location, color: Colors.blue, size: 30)),
                  
                  if (_destinationPoint != null)
                    Marker(point: _destinationPoint!, width: 40, height: 40, child: const Icon(Icons.location_on, color: Colors.red, size: 40)),
                  
                  if (vm.driverLocation != null && status == 'in_progress')
                    Marker(
                      point: vm.driverLocation!,
                      width: 45,
                      height: 45,
                      child: const Icon(Icons.directions_car, color: Colors.green, size: 45),
                    ),

                  // 👇 2. AQUÍ PINTAMOS LOS CONDUCTORES DISPONIBLES (Carritos naranjas)
                  if (status == null)
                    ...vm.availableDrivers.map((driver) {
                      return Marker(
                        point: LatLng((driver['lat'] as num).toDouble(), (driver['lng'] as num).toDouble()),
                        width: 35,
                        height: 35,
                        child: const Icon(Icons.directions_car, color: Colors.orange, size: 35),
                      );
                    }),
                ],
              ),
            ],
          ),
          
          if (status == 'in_progress' && vm.currentRide != null)
            Positioned(
              top: 16, 
              left: 0,
              right: 0,
              child: ActiveRideSheet(offeredFare: vm.currentRide!.offeredFare),
            ),
          
          if (_isLoadingLocation || _isLoadingRoute)
            Container(color: Colors.black.withValues(alpha: 0.3), child: const Center(child: CircularProgressIndicator())),

          Positioned(
            bottom: 140, right: 20,
            child: FloatingActionButton(
              backgroundColor: Colors.white, foregroundColor: Colors.blue[800],
              onPressed: _getUserLocation, child: const Icon(Icons.my_location),
            ),
          ),

          SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
                child: Row(
                  children: [
                    if (_destinationPoint == null && vm.currentRide == null)
                      FloatingActionButton(
                        backgroundColor: Colors.white, foregroundColor: Colors.blue[800],
                        onPressed: _openSearchDestination, child: const Icon(Icons.search),
                      ),
                    if (_destinationPoint == null && vm.currentRide == null) const SizedBox(width: 10),
                    
                    if (vm.currentRide == null)
                      Expanded(
                        child: ElevatedButton.icon(
                          icon: Icon(_destinationPoint == null ? Icons.touch_app : Icons.navigation),
                          label: Text(_destinationPoint == null ? 'Toca el mapa o busca' : 'Destino seleccionado'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _destinationPoint == null ? Colors.blue[800] : Colors.green[700],
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                            minimumSize: const Size(0, 56),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          onPressed: () {
                            if (_destinationPoint == null) {
                              _openSearchDestination();
                            } else {
                              _showRideRequestSheet();
                            }
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}