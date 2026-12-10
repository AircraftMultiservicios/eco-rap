import '../../domain/entities/user.dart';

class AuthResponseModel {
  final String token;
  final User user;

  const AuthResponseModel({
    required this.token,
    required this.user,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      // Tu backend envía "token", no "access_token"
      token: json['token'] as String,
      // Tu backend envía un objeto "user" con los datos sanitizados
      user: User.fromJson(json['user'] as Map<String, dynamic>),
    );
  }

  User toEntity() => user;
}