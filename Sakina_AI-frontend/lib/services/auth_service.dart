import '../models/auth_response.dart';
import 'api_client.dart';

class AuthService {
  final ApiClient _api;

  AuthService(this._api);

  Future<AuthResponse> register({
    required String name,
    required String username,
    required String email,
    required String password,
    required String birthdate,
    required String sex,
  }) async {
    final response = await _api.dio.post('/api/auth/register', data: {
      'name': name,
      'username': username,
      'email': email,
      'password': password,
      'birthdate': birthdate,
      'sex': sex,
    });
    return AuthResponse.fromJson(response.data);
  }

  Future<AuthResponse> login(String username, String password) async {
    final response = await _api.dio.post('/api/auth/login', data: {
      'username': username,
      'password': password,
    });
    return AuthResponse.fromJson(response.data);
  }

  Future<void> logout() async {
    await _api.dio.post('/api/auth/logout');
    await _api.clearSession();
  }

  Future<AuthResponse> me() async {
    final response = await _api.dio.get('/api/auth/me');
    return AuthResponse.fromJson(response.data);
  }

  Future<void> changePassword(String oldPassword, String newPassword) async {
    await _api.dio.post('/api/auth/change-password', data: {
      'oldPassword': oldPassword,
      'newPassword': newPassword,
    });
  }
}
