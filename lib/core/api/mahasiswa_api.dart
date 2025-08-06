import 'dart:io';
import 'dart:convert';
import 'api_client.dart';

class MahasiswaApi {
  // 🔧 Handler standar response dari backend
  static Map<String, dynamic> _handleResponse(Map<String, dynamic> response) {
    if (response["status"] == "error" || response["success"] == false) {
      if (response.containsKey('errors')) {
        final validationErrors = response['errors']
            .values
            .map((e) => e is List ? e[0] : e.toString())
            .join('\n');
        throw Exception(validationErrors);
      }
      throw Exception(response['message'] ?? 'Terjadi kesalahan.');
    }

    return response;
  }

  // ---------------- ADMIN / CRUD ----------------

  /// Ambil semua data mahasiswa (admin)
  static Future<List<dynamic>> getMahasiswas() async {
    final response = await ApiClient.get('mahasiswas', useAuth: true);
    return _handleResponse(response)['data'] ?? [];
  }

  /// Ambil mahasiswa yang sudah diverifikasi (admin)
  static Future<List<dynamic>> getVerifiedMahasiswas() async {
    final response =
        await ApiClient.get('mahasiswas/status/verified', useAuth: true);
    return _handleResponse(response)['data'] ?? [];
  }

  /// Tambah mahasiswa baru (oleh admin/user)
  static Future<Map<String, dynamic>?> createMahasiswa(
      Map<String, dynamic> data,
      [File? fotoFile]) async {
    Map<String, dynamic> response;

    if (fotoFile != null) {
      final raw =
          await ApiClient.multipartPost('mahasiswas', data, 'foto', fotoFile);
      response = jsonDecode(raw.body);
    } else {
      response = await ApiClient.post('mahasiswas', data);
    }

    return _handleResponse(response)['data'];
  }

  /// Update mahasiswa (oleh admin)
  static Future<Map<String, dynamic>?> updateMahasiswa(
    int id,
    Map<String, dynamic> data, [
    File? fotoFile,
  ]) async {
    Map<String, dynamic> response;

    if (fotoFile != null) {
      final raw = await ApiClient.multipartPut(
          'mahasiswas/$id', data, 'foto', fotoFile);
      response = jsonDecode(raw.body);
    } else {
      response = await ApiClient.put('mahasiswas/$id', data);
    }

    return _handleResponse(response)['data'];
  }

  /// Hapus mahasiswa (oleh admin)
  static Future<bool> deleteMahasiswa(int id) async {
    final response = await ApiClient.delete('mahasiswas/$id', useAuth: true);
    return _handleResponse(response)['message'] != null;
  }

  /// Get mahasiswa by ID (admin)
  static Future<Map<String, dynamic>?> getMahasiswaById(int id) async {
    final response = await ApiClient.get('mahasiswas/$id', useAuth: true);
    return _handleResponse(response)['data'];
  }

  // ---------------- USER / MAHASISWA ----------------

  /// Get profil mahasiswa login (dashboard/form)
  static Future<Map<String, dynamic>?> getMahasiswaDashboardData() async {
    final response = await ApiClient.get('mahasiswa/profile', useAuth: true);
    return _handleResponse(response)['data'];
  }

  /// Alias dari getMahasiswaDashboardData (biar eksplisit)
  static Future<Map<String, dynamic>?> getMahasiswaProfile() async {
    return await getMahasiswaDashboardData();
  }

  /// Registrasi mahasiswa (oleh user login)
  static Future<Map<String, dynamic>?> registerMahasiswa(
      Map<String, dynamic> data,
      [File? fotoFile]) async {
    return await createMahasiswa(data, fotoFile);
  }

  /// Update profil mahasiswa (oleh user login)
  static Future<Map<String, dynamic>?> updateMahasiswaProfile(
    Map<String, dynamic> data, [
    File? fotoFile,
  ]) async {
    Map<String, dynamic> response;

    if (fotoFile != null) {
      final raw = await ApiClient.multipartPut(
          'mahasiswa/profile', data, 'foto', fotoFile);
      response = jsonDecode(raw.body);
    } else {
      response = await ApiClient.put('mahasiswa/profile', data, useAuth: true);
    }

    return _handleResponse(response)['data'];
  }

  // ---------------- JURUSAN & PRODI ----------------

  static Future<List<dynamic>> getJurusans() async {
    final response = await ApiClient.get('jurusans');
    return _handleResponse(response)['data'] ?? [];
  }

  static Future<List<dynamic>> getProdis() async {
    final response = await ApiClient.get('prodis');
    return _handleResponse(response)['data'] ?? [];
  }

  static Future<List<dynamic>> getProdisByJurusan(int jurusanId) async {
    final response = await ApiClient.get('jurusans/$jurusanId/prodis');
    return _handleResponse(response)['data'] ?? [];
  }
}
