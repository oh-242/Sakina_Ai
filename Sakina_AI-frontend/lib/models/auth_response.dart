class AuthResponse {
  final String userId;
  final String email;
  final String name;
  final String username;
  final String birthdate;
  final String sex;
  final String role;
  final String message;

  AuthResponse({
    required this.userId,
    required this.email,
    required this.name,
    required this.username,
    required this.birthdate,
    required this.sex,
    required this.role,
    required this.message,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) => AuthResponse(
    userId: json['userId'],
    email: json['email'],
    name: json['name'],
    username: json['username'],
    birthdate: json['birthdate'],
    sex: json['sex'],
    role: json['role'],
    message: json['message'],
  );
}
