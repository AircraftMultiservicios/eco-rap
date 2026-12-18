class User {
  final String id;
  final String name;
  final String email;
  final String role;
  final String? phone;
  final bool isVerified;
  final String? vehiclePlate;
  final String? vehicleModel;
  final double rating;
  final String? profileImageUrl; // 👈 NUEVO

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
    this.isVerified = false,
    this.vehiclePlate,
    this.vehicleModel,
    this.rating = 5.0,
    this.profileImageUrl,
  });

  bool get isDriver => role == 'driver';
  bool get isPassenger => role == 'passenger';

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['uid'].toString(),
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: json['role'] as String? ?? 'passenger',
      phone: json['phone'] as String?,
      isVerified: json['isVerified'] as bool? ?? false,
      vehiclePlate: json['vehiclePlate'] as String?,
      vehicleModel: json['vehicleModel'] as String?,
      rating: (json['rating'] as num?)?.toDouble() ?? 5.0,
      profileImageUrl: json['profileImageUrl'] as String?, // 👈 NUEVO
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': id,
      'name': name,
      'email': email,
      'role': role,
      'phone': phone,
      'isVerified': isVerified,
      'vehiclePlate': vehiclePlate,
      'vehicleModel': vehicleModel,
      'rating': rating,
      'profileImageUrl': profileImageUrl,
    };
  }
}