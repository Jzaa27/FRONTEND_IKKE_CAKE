
import 'api_service.dart';

class CartService {
  // Melihat isi keranjang
  static Future<dynamic> getCart() async {
    return await ApiService.get(
      '/api/cart',
      withAuth: true,
    );
  }

  // Menambahkan produk ke keranjang
  static Future<dynamic> addToCart({
    required int productId,
    required int quantity,
  }) async {
    return await ApiService.post(
      '/api/cart/items',
      {
        'product_id': productId,
        'quantity': quantity,
      },
      withAuth: true,
    );
  }

  // Mengubah jumlah produk
  static Future<dynamic> updateCartItem({
    required int itemId,
    required int quantity,
  }) async {
    return await ApiService.put(
      '/api/cart/items/$itemId',
      {
        'quantity': quantity,
      },
      withAuth: true,
    );
  }

  // Menghapus satu produk dari keranjang
  static Future<dynamic> removeCartItem(int itemId) async {
    return await ApiService.delete(
      '/api/cart/items/$itemId',
      withAuth: true,
    );
  }

  // Mengosongkan keranjang
  static Future<dynamic> clearCart() async {
    return await ApiService.delete(
      '/api/cart',
      withAuth: true,
    );
  }
}
