import 'api_client.dart';

class JurusanApi {
  /// ✅ Ambil semua jurusan
  static Future<List<dynamic>> getJurusans() async {
    final response = await ApiClient.get("jurusans");

    if (response["success"] == true || response.containsKey("data")) {
      // Coba ambil dari "data" jika tersedia
      return response["data"] as List<dynamic>;
    } else {
      throw Exception(
          "❌ Gagal memuat jurusan: ${response["message"] ?? "Tidak diketahui"}");
    }
  }
}
