import 'package:dio/dio.dart';
import 'package:latlong2/latlong.dart';

class RouteService {
  final Dio _dio = Dio();

  Future<Map<String, dynamic>?> getRoute({
    required LatLng origin,
    required LatLng destination,
  }) async {
    try {
      final start = '${origin.longitude},${origin.latitude}';
      final end = '${destination.longitude},${destination.latitude}';
      final url = 'https://router.project-osrm.org/route/v1/driving/$start;$end?overview=full&geometries=geojson';

      final response = await _dio.get(
        url,
        options: Options(headers: {'User-Agent': 'com.tuempresa.ride_app'}),
      );

      final data = response.data;
      if (data['routes'] != null && (data['routes'] as List).isNotEmpty) {
        final route = data['routes'][0];
        final geometry = route['geometry']['coordinates'] as List;
        final points = geometry.map((coord) => LatLng(coord[1] as double, coord[0] as double)).toList();
        
        return {
          'points': points,
          'distanceKm': (route['distance'] as num) / 1000,
          'durationMin': (route['duration'] as num) / 60,
        };
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}