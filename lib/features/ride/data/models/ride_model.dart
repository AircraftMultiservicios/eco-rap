class RideModel {
  final String? id;
  final String? status; 
  final String passengerId;
  final String? driverId;
  final List<double> pickupCoordinates; 
  final List<double> destinationCoordinates; 
  final double distanceKm;
  final double durationMin;
  final double offeredFare;
  final double? counterOffer; 
  final DateTime? createdAt;

  const RideModel({
    this.id,
    this.status,
    required this.passengerId,
    this.driverId,
    required this.pickupCoordinates,
    required this.destinationCoordinates,
    required this.distanceKm,
    required this.durationMin,
    required this.offeredFare,
    this.counterOffer,
    this.createdAt,
  });

  factory RideModel.fromJson(Map<String, dynamic> json) {
    return RideModel(
      id: json['_id'] as String?,
      status: json['status'] as String? ?? 'pending',
      passengerId: json['passenger'] is String 
          ? json['passenger'] as String 
          : json['passenger']?['_id'] as String? ?? '',
      driverId: json['driver'] is String 
          ? json['driver'] as String 
          : json['driver']?['_id'] as String?,
      
      // 👇 USAMOS LA FUNCIÓN SEGURA PARA LAS COORDENADAS
      pickupCoordinates: _parseCoordinates(json['pickup']),
      destinationCoordinates: _parseCoordinates(json['destination']),
      
      distanceKm: (json['distanceKm'] as num?)?.toDouble() ?? 0.0,
      durationMin: (json['durationMin'] as num?)?.toDouble() ?? 0.0,
      offeredFare: (json['offeredFare'] as num?)?.toDouble() ?? 0.0,
      counterOffer: (json['counterOffer'] as num?)?.toDouble(),
      
      // 👇 FECHA BLINDADA (si falla, simplemente se queda en null y no rompe la app)
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }

  // Función auxiliar para leer coordenadas de forma segura
  static List<double> _parseCoordinates(dynamic point) {
    if (point == null || point['coordinates'] == null) return [0.0, 0.0];
    final List<dynamic> coords = point['coordinates'];
    return coords.map((e) => (e as num).toDouble()).toList();
  }

  Map<String, dynamic> toJson() {
    return {
      'passenger': passengerId,
      'pickup': {
        'type': 'Point',
        'coordinates': pickupCoordinates,
      },
      'destination': {
        'type': 'Point',
        'coordinates': destinationCoordinates,
      },
      'distanceKm': distanceKm,
      'durationMin': durationMin,
      'offeredFare': offeredFare,
    };
  }
}