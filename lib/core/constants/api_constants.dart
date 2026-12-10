class ApiConstants {
  ApiConstants._();

  // 👇 IP de tu PC con Node.js corriendo en el puerto 3000
  static const String baseUrl = 'http://10.223.234.206:3000';

  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 15);

  // Endpoints de Auth (según tu archivo de rutas en Node.js)
  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
  
  // Endpoints futuros que armaremos luego
  static const String logoutEndpoint = '/auth/logout';
  static const String requestRideEndpoint = '/rides/request';
  static const String cancelRideEndpoint = '/rides/cancel';
  static const String updateLocationEndpoint = '/rides/location';
  static const String profileEndpoint = '/profile';
  static const String rideHistoryEndpoint = '/rides/history';
}