
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../config/api_config.dart';
import 'api_service.dart';

class StoreService {
  // Mengambil profil toko
  static Future<dynamic> getStore() async {
    return await ApiService.get(
      '/api/store',
    );
  }

  // Memperbarui profil toko
  static Future<dynamic> updateStore(
    Map<String, dynamic> data,
  ) async {
    return await ApiService.put(
      '/api/store',
      data,
      withAuth: true,
    );
  }

  // Upload gambar QRIS
  static Future<dynamic> uploadQris({
    required File image,
  }) async {
    final token = await ApiService.getToken();

    final request = http.MultipartRequest(
      'POST',
      Uri.parse(
        '${ApiConfig.baseUrl}/api/store/qris',
      ),
    );

    request.headers['Authorization'] = 'Bearer $token';

    request.files.add(
      await http.MultipartFile.fromPath(
        'image',
        image.path,
        contentType: MediaType('image', 'jpeg'),
      ),
    );

    final streamedResponse = await request.send();

    final response = await http.Response.fromStream(
      streamedResponse,
    );

    return ApiService.handleMultipartResponse(response);
  }
}
