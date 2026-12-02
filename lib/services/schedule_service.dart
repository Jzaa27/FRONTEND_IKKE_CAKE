
import 'api_service.dart';

class ScheduleService {
  // Mengambil semua jadwal
  static Future<dynamic> getSchedules() async {
    return await ApiService.get('/api/schedules');
  }

  // Menambahkan jadwal
  static Future<dynamic> createSchedule(
    Map<String, dynamic> data,
  ) async {
    return await ApiService.post(
      '/api/schedules',
      data,
      withAuth: true,
    );
  }

  // Mengedit jadwal
  static Future<dynamic> updateSchedule(
    int id,
    Map<String, dynamic> data,
  ) async {
    return await ApiService.put(
      '/api/schedules/$id',
      data,
      withAuth: true,
    );
  }

  // Menghapus jadwal
  static Future<dynamic> deleteSchedule(int id) async {
    return await ApiService.delete(
      '/api/schedules/$id',
      withAuth: true,
    );
  }
}
