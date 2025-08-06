import '../core/api/api_client.dart';
import '../models/prodi.dart';

class ProdiProvider {
  /// ✅ Ambil semua Prodi
  Future<List<Prodi>> fetchProdis() async {
    try {
      final response = await ApiClient.get('prodis', useAuth: true);

      if (response["success"] == true || response.containsKey("data")) {
        final List<dynamic> data = response["data"];
        return data.map((item) => Prodi.fromJson(item)).toList();
      } else {
        throw Exception(
            'Gagal memuat daftar prodi: ${response["message"] ?? "Unknown error"}');
      }
    } catch (e) {
      print('❌ Error in fetchProdis: $e');
      throw Exception('Terjadi kesalahan saat mengambil data prodi.');
    }
  }

  /// ✅ Ambil prodi berdasarkan jurusan_id
  Future<List<Prodi>> fetchProdisByJurusan(int jurusanId) async {
    try {
      final response =
          await ApiClient.get('jurusans/$jurusanId/prodis', useAuth: true);

      if (response["success"] == true || response.containsKey("data")) {
        final List<dynamic> data = response["data"];
        return data.map((item) => Prodi.fromJson(item)).toList();
      } else {
        throw Exception(
            'Gagal memuat prodi berdasarkan jurusan: ${response["message"] ?? "Unknown error"}');
      }
    } catch (e) {
      print('❌ Error in fetchProdisByJurusan: $e');
      throw Exception(
          'Terjadi kesalahan saat mengambil data prodi berdasarkan jurusan.');
    }
  }
}
