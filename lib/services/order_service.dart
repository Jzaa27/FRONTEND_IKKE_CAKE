
import 'api_service.dart';

class OrderService {
  // Checkout
  static Future<dynamic> checkout({
    required String deliveryDate,
    required String deliveryTime,
    required String paymentMethod,
    String? notes,
  }) async {
    // Menggabungkan tanggal dan jam
    final pickupAt = '$deliveryDate $deliveryTime:00';

    return await ApiService.post(
      '/api/orders/checkout',
      {
        'pickup_at': pickupAt,
        'payment_method': paymentMethod,
        'notes': notes,
      },
      withAuth: true,
    );
  }

  // Melihat semua pesanan milik pengguna
  static Future<dynamic> getMyOrders() async {
    return await ApiService.get(
      '/api/orders/my-orders',
      withAuth: true,
    );
  }

  // Melihat detail pesanan pengguna
  static Future<dynamic> getOrderDetail(int id) async {
    return await ApiService.get(
      '/api/orders/my-orders/$id',
      withAuth: true,
    );
  }

  // Melihat riwayat perubahan status pesanan
  static Future<dynamic> getOrderHistory(int id) async {
    return await ApiService.get(
      '/api/orders/$id/history',
      withAuth: true,
    );
  }

  // Membatalkan pesanan pengguna
  static Future<dynamic> cancelOrder(int id) async {
    return await ApiService.patch(
      '/api/orders/$id/cancel',
      {},
      withAuth: true,
    );
  }

  // ADMIN: Melihat semua pesanan
  static Future<dynamic> getAdminOrders() async {
    return await ApiService.get(
      '/api/orders/admin',
      withAuth: true,
    );
  }

  // ADMIN: Melihat detail pesanan
  static Future<dynamic> getAdminOrderDetail(int id) async {
    return await ApiService.get(
      '/api/orders/admin/$id',
      withAuth: true,
    );
  }

  // ADMIN: Mengubah status pesanan
  static Future<dynamic> updateOrderStatus(
    int id,
    String status,
  ) async {
    return await ApiService.patch(
      '/api/orders/admin/$id/status',
      {
        'status': status,
      },
      withAuth: true,
    );
  }
}
