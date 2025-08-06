import '../models/dashboard.dart';
import '../core/api/api_client.dart';

class DashboardProvider {
  Future<Dashboard> fetchDashboard() async {
    try {
      // Gunakan ApiClient yang sudah otomatis meng-decode JSON
      final response = await ApiClient.get('admin/dashboard', useAuth: true);

      if (response['success'] == true || response.containsKey('data')) {
        final data = response['data'];
        return Dashboard.fromJson(data);
      } else {
        throw Exception(
          'Gagal memuat data dashboard: ${response["message"] ?? "Tidak diketahui"}',
        );
      }
    } catch (e) {
      print('❌ Error fetching dashboard data: $e');
      throw Exception('Terjadi kesalahan saat mengambil data dashboard.');
    }
  }
}
