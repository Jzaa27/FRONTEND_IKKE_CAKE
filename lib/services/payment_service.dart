
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../config/api_config.dart';
import 'api_service.dart';

class PaymentService {
  // Upload bukti pembayaran
  static Future<dynamic> uploadPaymentProof({
    required int orderId,
    required File image,
  }) async {
    final token = await ApiService.getToken();

    final request = http.MultipartRequest(
      'POST',
      Uri.parse(
        '${ApiConfig.baseUrl}/api/payments/$orderId/proof',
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
