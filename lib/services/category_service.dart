
import 'api_service.dart';

class CategoryService {
  // Mengambil semua kategori
  static Future<dynamic> getCategories() async {
    return await ApiService.get(
      '/api/categories',
    );
  }

  // Mengambil detail kategori
  static Future<dynamic> getCategoryDetail(int id) async {
    return await ApiService.get(
      '/api/categories/$id',
    );
  }

  // Menambah kategori (Admin)
  static Future<dynamic> createCategory(
    Map<String, dynamic> data,
  ) async {
    return await ApiService.post(
      '/api/categories',
      data,
      withAuth: true,
    );
  }

  // Mengubah kategori (Admin)
  static Future<dynamic> updateCategory(
    int id,
    Map<String, dynamic> data,
  ) async {
    return await ApiService.put(
      '/api/categories/$id',
      data,
      withAuth: true,
    );
  }

  // Menghapus kategori (Admin)
  static Future<dynamic> deleteCategory(int id) async {
    return await ApiService.delete(
      '/api/categories/$id',
      withAuth: true,
    );
  }
}
