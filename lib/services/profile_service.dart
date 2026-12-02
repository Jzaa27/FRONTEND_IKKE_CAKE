
import 'dart:io';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'api_service.dart';

import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';

class ProfileService {
  // Mengambil data profil
  static Future<dynamic> getProfile() async {
    return await ApiService.get(
      '/api/profile',
      withAuth: true,
    );
  }

  // Mengubah data profil
  static Future<dynamic> updateProfile(
    Map<String, dynamic> data,
  ) async {
    return await ApiService.put(
      '/api/profile',
      data,
      withAuth: true,
    );
  }

  // Upload foto profil
  
static Future<dynamic> uploadProfileImage(
  File image,
) async {
  final token = await ApiService.getToken();

  final mimeType = lookupMimeType(image.path) ?? 'image/jpeg';

  if (!mimeType.startsWith('image/')) {
    throw Exception('File yang dipilih bukan gambar!');
  }

  final request = http.MultipartRequest(
    'POST',
    Uri.parse('${ApiConfig.baseUrl}/api/profile/image'),
  );

  if (token != null) {
    request.headers['Authorization'] = 'Bearer $token';
  }

  request.files.add(
    await http.MultipartFile.fromPath(
      'image',
      image.path,
      contentType: MediaType.parse(mimeType),
    ),
  );

  final streamedResponse = await request.send();

  final response = await http.Response.fromStream(
    streamedResponse,
  );

  return ApiService.handleMultipartResponse(response);
}


  // Menghapus foto profil
  static Future<dynamic> deleteProfileImage() async {
    return await ApiService.delete(
      '/api/profile/image',
      withAuth: true,
    );
  }
}
