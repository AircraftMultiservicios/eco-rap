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

  // 👇 NUEVOS CAMPOS PARA MOSTRAR EN LAS TARJETAS
  final String? passengerName;
  final String? passengerImageUrl;
  final double? passengerRating;
  final String? driverName;
  final String? driverImageUrl;
  final double? driverRating;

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
    this.passengerName,
    this.passengerImageUrl,
    this.passengerRating,
    this.driverName,
    this.driverImageUrl,
    this.driverRating,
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
      pickupCoordinates: _parseCoordinates(json['pickup']),
      destinationCoordinates: _parseCoordinates(json['destination']),
      distanceKm: (json['distanceKm'] as num?)?.toDouble() ?? 0.0,
      durationMin: (json['durationMin'] as num?)?.toDouble() ?? 0.0,
      offeredFare: (json['offeredFare'] as num?)?.toDouble() ?? 0.0,
      counterOffer: (json['counterOffer'] as num?)?.toDouble(),
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
      // 👇 Parseamos pasajero y conductor si vienen populados
      passengerName: json['passenger'] is Map ? json['passenger']['name'] as String? : null,
      passengerImageUrl: json['passenger'] is Map ? json['passenger']['profileImageUrl'] as String? : null,
      passengerRating: json['passenger'] is Map ? (json['passenger']['rating'] as num?)?.toDouble() : null,
      driverName: json['driver'] is Map ? json['driver']['name'] as String? : null,
      driverImageUrl: json['driver'] is Map ? json['driver']['profileImageUrl'] as String? : null,
      driverRating: json['driver'] is Map ? (json['driver']['rating'] as num?)?.toDouble() : null,
    );
  }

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