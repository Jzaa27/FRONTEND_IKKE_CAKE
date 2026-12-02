
import 'api_service.dart';

class AuthService {
  // REGISTER
 static Future<dynamic> register({
  required String name,
  required String email,
  required String password,
  required String phone,
  required String address,
}) async {
  final response = await ApiService.post(
    '/api/auth/register',
    {
      'username': name,
      'email': email,
      'password': password,
    },
  );

  return response;
}

  // LOGIN
  static Future<dynamic> login({
    required String email,
    required String password,
  }) async {
    final response = await ApiService.post(
      '/api/auth/login',
      {
        'email': email,
        'password': password,
      },
    );

    // Simpan token jika login berhasil
    if (response['token'] != null) {
      await ApiService.saveToken(response['token']);
    }

    return response;
  }

  // LOGOUT
  static Future<void> logout() async {
    await ApiService.removeToken();
  }
}
