import 'api_client.dart';

class ProdiApi {
  /// ✅ Ambil semua prodi
  static Future<List<dynamic>> getProdis() async {
    final response = await ApiClient.get("prodis");

    if (response["success"] == true || response.containsKey("data")) {
      return response["data"] as List<dynamic>;
    } else {
      throw Exception(
          "❌ Gagal memuat data prodi: ${response["message"] ?? "Unknown error"}");
    }
  }
}
