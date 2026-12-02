import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';

class ApiService {
  // MENGAMBIL TOKEN LOGIN
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // MENYIMPAN TOKEN LOGIN
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  // MENGHAPUS TOKEN SAAT LOGOUT
  static Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  // HEADER REQUEST
  static Future<Map<String, String>> getHeaders({bool withAuth = false}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (withAuth) {
      final token = await getToken();

      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  // GET
  static Future<dynamic> get(String endpoint, {bool withAuth = false}) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}$endpoint'),
      headers: await getHeaders(withAuth: withAuth),
    );

    return _handleResponse(response);
  }

  // POST
  static Future<dynamic> post(
    String endpoint,
    Map<String, dynamic> data, {
    bool withAuth = false,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}$endpoint'),
      headers: await getHeaders(withAuth: withAuth),
      body: jsonEncode(data),
    );

    return _handleResponse(response);
  }

  // PUT
  static Future<dynamic> put(
    String endpoint,
    Map<String, dynamic> data, {
    bool withAuth = false,
  }) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}$endpoint'),
      headers: await getHeaders(withAuth: withAuth),
      body: jsonEncode(data),
    );

    return _handleResponse(response);
  }

  // DELETE
  static Future<dynamic> delete(
    String endpoint, {
    bool withAuth = false,
  }) async {
    final response = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}$endpoint'),
      headers: await getHeaders(withAuth: withAuth),
    );

    return _handleResponse(response);
  }

  // PATCH
  static Future<dynamic> patch(
    String endpoint,
    Map<String, dynamic> data, {
    bool withAuth = false,
  }) async {
    final response = await http.patch(
      Uri.parse('${ApiConfig.baseUrl}$endpoint'),
      headers: await getHeaders(withAuth: withAuth),
      body: jsonEncode(data),
    );

    return _handleResponse(response);
  }

  // RESPONSE UPLOAD MULTIPART
  static dynamic handleMultipartResponse(http.Response response) {
    return _handleResponse(response);
  }

  // MEMERIKSA RESPONSE BACKEND
  static dynamic _handleResponse(http.Response response) {
    dynamic body;

    try {
      body = response.body.isNotEmpty
          ? jsonDecode(response.body)
          : <String, dynamic>{};
    } catch (_) {
      throw Exception(
        'Server mengirim respons bukan JSON. '
        'Status: ${response.statusCode}. '
        'Periksa alamat API dan route backend.',
      );
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }

    if (body is Map && body['message'] != null) {
      throw Exception(body['message'].toString());
    }

    throw Exception(
      'Terjadi kesalahan pada server: '
      '${response.statusCode}',
    );
  }
}
