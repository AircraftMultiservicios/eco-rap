class ApiConstants {
  ApiConstants._();

  // 👇 URL REAL DE RENDER
  static const String baseUrl = 'https://ride-backend-z53e.onrender.com';

  // 👇 SUBIMOS LOS TIEMPOS DE ESPERA (Para que Render despierte)
  static const Duration connectTimeout = Duration(seconds: 45);
  static const Duration receiveTimeout = Duration(seconds: 45);

  // Endpoints de Auth
  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
  
  // Endpoints de Rides
  static const String requestRideEndpoint = '/rides/request';
  static const String cancelRideEndpoint = '/rides/cancel';
  static const String rideStatusEndpoint = '/rides/status';
  static const String updateLocationEndpoint = '/rides/location';
  
  // Endpoints de Perfil
  static const String profileEndpoint = '/profile';
  static const String rideHistoryEndpoint = '/rides/history';
}