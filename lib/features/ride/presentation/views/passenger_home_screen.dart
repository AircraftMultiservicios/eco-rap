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
import '../../data/datasources/ride_remote_datasource.dart';
import '../../data/repositories/ride_repository_impl.dart';
import '../../data/services/route_service.dart';
import '../viewmodels/ride_viewmodel.dart';
import 'search_destination_screen.dart'; 
import 'ride_request_sheet.dart'; 
import 'searching_ride_sheet.dart'; 
import 'active_ride_sheet.dart'; 
import 'rating_sheet.dart'; 
import 'passenger_drawer.dart'; 
import 'passenger_bottom_bar.dart'; 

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
  final RouteService _routeService = RouteService(); 
  
  LatLng _currentCenter = const LatLng(4.6097, -74.0817); 
  bool _isLoadingLocation = true;
  bool _hasLocationPermission = false;
  String _userName = 'Pasajero'; // 👈 NUEVO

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
    _loadUserName(); // 👈 CARGAMOS EL NOMBRE
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RideViewModel>().initPassengerSocket();
      _registerPassengerToken();
    });
  }

  Future<void> _loadUserName() async {
    final data = await SecureStorage.instance.getUserData();
    final name = data['name'] as String?;
    if (mounted && name != null) {
      final firstName = name.split(' ').first;
      setState(() => _userName = firstName);
    }
  }

  Future<void> _registerPassengerToken() async {
    try {
      final fcmToken = await FirebaseMessaging.instance.getToken();
      final userId = await SecureStorage.instance.getUserId();
      
      if (fcmToken != null && userId != null) {
        Future.delayed(const Duration(seconds: 2), () {
          SocketClient.instance.emit('register_device_token', {
            'userId': userId,
            'fcmToken': fcmToken,
          });
          print('📱 Token del pasajero enviado al backend: $fcmToken');
        });
      }
    } catch (e) {
      print('⚠️ Error obteniendo token de Firebase (pasajero): $e');
    }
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

    final result = await _routeService.getRoute(
      origin: _currentCenter,
      destination: destination,
    );

    if (!mounted) return;

    if (result != null) {
      final points = result['points'] as List<LatLng>;
      final distanceKm = (result['distanceKm'] as num).toDouble();
      final durationMin = (result['durationMin'] as num).toDouble();

      final double suggestedFare = 3000 + (distanceKm * 1600);
      final double minFare = suggestedFare * 0.7;
      final double maxFare = (suggestedFare * 2) > 30000 ? (suggestedFare * 2) : 30000.0;

      setState(() {
        _routePoints = points;
        _distanceInKm = distanceKm; 
        _durationInMin = durationMin; 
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
  }

  Future<void> _openSearchDestination() async {
    final result = await context.push<LatLng>('/search-destination');
    if (result != null && mounted) _getRoute(result);
  }

  void _clearDestination() {
    setState(() {
      _destinationPoint = null;
      _routePoints = [];
      _distanceInKm = 0.0;
      _durationInMin = 0.0;
      _minFare = 0.0;
      _maxFare = 30000.0;
      _fareController.clear();
    });
    _mapController.move(_currentCenter, 16.0); 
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

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (vm.currentRide != null) return; 
        context.go(AppRoutes.login);
      },
      child: Scaffold(
        drawer: PassengerDrawer(
          onLogout: () => _logout(context),
        ),
        // 👇 APP BAR PERSONALIZADO CON NOMBRE Y ROL
        appBar: AppBar(
          backgroundColor: Colors.blue[800],
          foregroundColor: Colors.white,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _userName,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Text(
                'Pasajero',
                style: TextStyle(fontSize: 12, color: Colors.white70),
              ),
            ],
          ),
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

            PassengerBottomBar(
              hasDestination: _destinationPoint != null,
              hasActiveRide: vm.currentRide != null,
              onSearch: _openSearchDestination,
              onRideRequest: _showRideRequestSheet,
              onClearDestination: _clearDestination,
            ),
          ],
        ),
      ),
    );
  }
}