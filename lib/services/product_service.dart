import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';

import '../config/api_config.dart';
import 'api_service.dart';

class ProductService {
  // Mengambil semua produk aktif
  static Future<dynamic> getProducts() async {
    return await ApiService.get('/api/products');
  }

  // Mengambil detail produk
  static Future<dynamic> getProductDetail(int id) async {
    return await ApiService.get('/api/products/$id');
  }

  // Mengambil semua produk untuk admin
  static Future<dynamic> getAllProducts() async {
    return await ApiService.get('/api/products/all', withAuth: true);
  }

  // Menambahkan produk
  static Future<dynamic> createProduct(Map<String, dynamic> data) async {
    return await ApiService.post('/api/products', data, withAuth: true);
  }

  // Mengubah produk
  static Future<dynamic> updateProduct(
    int id,
    Map<String, dynamic> data,
  ) async {
    return await ApiService.put('/api/products/$id', data, withAuth: true);
  }

  // Menonaktifkan produk
  static Future<dynamic> deactivateProduct(int id) async {
    return await ApiService.patch(
      '/api/products/$id/deactivate',
      {},
      withAuth: true,
    );
  }

  // Mengaktifkan produk
  static Future<dynamic> activateProduct(int id) async {
    return await ApiService.patch(
      '/api/products/$id/activate',
      {},
      withAuth: true,
    );
  }

  // Upload gambar produk ke Cloudinary
  static Future<dynamic> uploadProductImage(int productId, File image) async {
    final token = await ApiService.getToken();

    final mimeType = lookupMimeType(image.path) ?? 'image/jpeg';

    if (!mimeType.startsWith('image/')) {
      throw Exception('File yang dipilih bukan gambar!');
    }

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${ApiConfig.baseUrl}/api/products/$productId/image'),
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
    final response = await http.Response.fromStream(streamedResponse);

    return ApiService.handleMultipartResponse(response);
  }
}
