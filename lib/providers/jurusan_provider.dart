import '../core/api/api_client.dart';
import '../models/jurusan.dart';

class JurusanProvider {
  Future<List<Jurusan>> fetchJurusans() async {
    try {
      final response = await ApiClient.get('jurusans', useAuth: true);

      if (response["success"] == true || response.containsKey("data")) {
        List<dynamic> jurusanList = response["data"];
        return jurusanList.map((item) => Jurusan.fromJson(item)).toList();
      } else {
        throw Exception(
          'Gagal memuat daftar jurusan: ${response["message"] ?? "Unknown error"}',
        );
      }
    } catch (e) {
      print('❌ Error in fetchJurusans: $e');
      throw Exception('Terjadi kesalahan saat mengambil data jurusan.');
    }
  }
}
