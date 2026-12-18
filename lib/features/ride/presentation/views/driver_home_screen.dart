import 'dart:async';
import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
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
import 'available_rides_sheet.dart'; 
import 'incoming_ride_sheet.dart'; 
import 'rating_sheet.dart'; 
import 'driver_action_button.dart'; 
import 'driver_drawer.dart'; // 👈 IMPORT DEL DRAWER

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
  String _userName = 'Conductor';
  
  StreamSubscription<Position>? _positionStreamSubscription;
  List<LatLng> _currentRoute = [];
  bool _isLoadingRoute = false;
  bool _isIncomingRideSheetOpen = false;

  @override
  void initState() {
    super.initState();
    _getUserLocation();
    _loadUserName();
    
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final fcmToken = await FirebaseMessaging.instance.getToken();
        final driverId = await SecureStorage.instance.getUserId();
        
        if (fcmToken != null && driverId != null) {
          SocketClient.instance.connect();
          Future.delayed(const Duration(seconds: 2), () {
            SocketClient.instance.emit('register_device_token', {
              'userId': driverId,
              'fcmToken': fcmToken,
            });
            print('📱 Token enviado al backend al iniciar: $fcmToken');
          });
        }
      } catch (e) {
        print('⚠️ Error obteniendo token de Firebase al iniciar: $e');
      }
    });
  }

  Future<void> _loadUserName() async {
    final data = await SecureStorage.instance.getUserData();
    final name = data['name'] as String?;
    if (mounted && name != null) {
      setState(() => _userName = name.split(' ').first);
    }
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

  void _showAvailableRidesSheet(BuildContext context, DriverViewModel vm) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (bottomSheetContext) {
        return ChangeNotifierProvider.value(
          value: vm,
          child: AvailableRidesSheet(
            onAcceptRide: (rideId) async {
              Navigator.pop(bottomSheetContext);
              final success = await vm.acceptRide(rideId);
              if (success) {
                final ride = vm.activeRide!;
                final passengerLoc = LatLng(ride.pickupCoordinates[1], ride.pickupCoordinates[0]);
                _drawRoute(passengerLoc);
                _startTrackingLocation(ride.id!);
              }
            },
          ),
        );
      },
    );
  }

  void _showIncomingRideSheet(BuildContext context, DriverViewModel vm) {
    final ride = vm.incomingRide;
    if (ride == null) return;

    _isIncomingRideSheetOpen = true;

    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (bottomSheetContext) {
        return ChangeNotifierProvider.value(
          value: vm,
          child: IncomingRideSheet(
            ride: ride,
            onAccept: (rideId) async {
              final success = await vm.acceptRide(rideId);
              _isIncomingRideSheetOpen = false;
              
              if (success && context.mounted) {
                final passengerLoc = LatLng(ride.pickupCoordinates[1], ride.pickupCoordinates[0]);
                _drawRoute(passengerLoc);
                _startTrackingLocation(ride.id!); 
              }
            },
          ),
        );
      },
    ).then((_) {
      _isIncomingRideSheetOpen = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DriverViewModel>();

    if (vm.incomingRide != null && vm.incomingRide!.status == 'pending' && !_isIncomingRideSheetOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showIncomingRideSheet(context, vm);
      });
    }

    final bool hasActiveRide = vm.activeRide != null;
    
    final LatLng? passengerLoc = hasActiveRide ? LatLng(vm.activeRide!.pickupCoordinates[1], vm.activeRide!.pickupCoordinates[0]) : null;
    final LatLng? destinationLoc = hasActiveRide ? LatLng(vm.activeRide!.destinationCoordinates[1], vm.activeRide!.destinationCoordinates[0]) : null;

    return Scaffold(
      drawer: DriverDrawer(
        onLogout: () => _logout(context),
      ),
      appBar: AppBar(
        backgroundColor: hasActiveRide ? Colors.blue[800] : Colors.green[800],
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _userName,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              hasActiveRide ? 'Conductor · Viaje en curso' : 'Conductor',
              style: const TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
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
                child: DriverActionButton(
                  vm: vm,
                  currentCenter: _currentCenter,
                  onToggleOnline: () {
                    vm.toggleOnlineStatus(_currentCenter.latitude, _currentCenter.longitude);
                    if (vm.isOnline) {
                      _startTrackingLocation('');
                    } else {
                      _positionStreamSubscription?.cancel();
                    }
                  },
                  onShowAvailableRides: () {
                    vm.loadPendingRides();
                    _showAvailableRidesSheet(context, vm);
                  },
                  onArrived: () => vm.markAsArrived(),
                  onStartRide: () async {
                    final success = await vm.startRide();
                    if (success && destinationLoc != null) {
                      setState(() => _currentRoute = []);
                      _drawRoute(destinationLoc);
                    }
                  },
                  onCompleteRide: () async {
                    final rideId = vm.activeRide!.id!;
                    final success = await vm.completeRide();
                    if (success) {
                      setState(() { _currentRoute = []; });
                      _positionStreamSubscription?.cancel();
                      if (context.mounted) {
                        showModalBottomSheet(
                          context: context,
                          isDismissible: false,
                          backgroundColor: Colors.grey[900],
                          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
                          builder: (context) => RatingSheet(rideId: rideId, role: 'driver'),
                        );
                      }
                    }
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}