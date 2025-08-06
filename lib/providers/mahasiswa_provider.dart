import 'package:flutter/foundation.dart';
import 'dart:io';
import '../models/mahasiswa.dart';
import '../models/jurusan.dart';
import '../models/prodi.dart';
import '../core/api/mahasiswa_api.dart';
import '../core/api/jurusan_api.dart';
import '../core/api/prodi_api.dart';

class MahasiswaProvider with ChangeNotifier {
  List<Mahasiswa> _mahasiswaList = [];
  List<Jurusan> _jurusans = [];
  List<Prodi> _prodis = [];

  Mahasiswa? _currentMahasiswa;
  bool _isLoading = false;
  String _errorMessage = '';

  List<Mahasiswa> get mahasiswaList => _mahasiswaList;
  List<Jurusan> get jurusans => _jurusans;
  List<Prodi> get prodis => _prodis;
  Mahasiswa? get currentMahasiswa => _currentMahasiswa;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setErrorMessage(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearErrorMessage() {
    _errorMessage = '';
  }

  Future<void> fetchMahasiswas() async {
    _setLoading(true);
    _clearErrorMessage();
    try {
      final response = await MahasiswaApi.getMahasiswas();
      _mahasiswaList = response.map((e) => Mahasiswa.fromJson(e)).toList();
    } catch (e) {
      debugPrint("❌ fetchMahasiswas error: $e");
      _setErrorMessage('Gagal memuat data mahasiswa.');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> fetchJurusanProdi() async {
    _setLoading(true);
    _clearErrorMessage();
    try {
      final jurusanResponse = await JurusanApi.getJurusans();
      final prodiResponse = await ProdiApi.getProdis();
      _jurusans = jurusanResponse.map((e) => Jurusan.fromJson(e)).toList();
      _prodis = prodiResponse.map((e) => Prodi.fromJson(e)).toList();
    } catch (e) {
      debugPrint("❌ fetchJurusanProdi error: $e");
      _setErrorMessage('Gagal memuat data jurusan/prodi.');
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> registerMahasiswa(Map<String, dynamic> data,
      {File? fotoFile}) async {
    _setLoading(true);
    _clearErrorMessage();
    try {
      final result = await MahasiswaApi.registerMahasiswa(data, fotoFile);
      if (result != null) {
        _currentMahasiswa = Mahasiswa.fromJson(result);
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("❌ registerMahasiswa error: $e");
      _setErrorMessage(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateMahasiswaStatus(int id, String newStatus) async {
    _setLoading(true);
    _clearErrorMessage();

    if (!['pending', 'approved', 'rejected'].contains(newStatus)) {
      _setErrorMessage('Status tidak valid.');
      _setLoading(false);
      return false;
    }

    try {
      final updated =
          await MahasiswaApi.updateMahasiswa(id, {'status': newStatus});
      debugPrint("✅ Response update: $updated");

      if (updated != null) {
        final index = _mahasiswaList.indexWhere((m) => m.id == id);
        if (index != -1) {
          _mahasiswaList[index] = Mahasiswa.fromJson(updated);
          notifyListeners();
        }
        return true;
      } else {
        _setErrorMessage('Gagal memperbarui status.');
        return false;
      }
    } catch (e) {
      debugPrint("❌ updateMahasiswaStatus error: $e");
      _setErrorMessage(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> deleteMahasiswa(int id) async {
    _setLoading(true);
    _clearErrorMessage();
    try {
      final success = await MahasiswaApi.deleteMahasiswa(id);
      if (success) {
        _mahasiswaList.removeWhere((m) => m.id == id);
        notifyListeners();
        return true;
      } else {
        _setErrorMessage('Gagal menghapus mahasiswa.');
        return false;
      }
    } catch (e) {
      debugPrint("❌ deleteMahasiswa error: $e");
      _setErrorMessage(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> fetchDashboardData() async {
    _setLoading(true);
    _clearErrorMessage();
    try {
      final data = await MahasiswaApi.getMahasiswaDashboardData();
      if (data != null) {
        _currentMahasiswa = Mahasiswa.fromJson(data);
      } else {
        _currentMahasiswa = null;
        throw Exception('Data mahasiswa tidak ditemukan.');
      }
    } catch (e) {
      debugPrint("❌ fetchDashboardData error: $e");
      _setErrorMessage(e.toString());
      _currentMahasiswa = null;
    } finally {
      _setLoading(false);
      notifyListeners();
    }
  }

  Future<void> fetchMahasiswaProfile() async {
    await fetchDashboardData();
  }

  Future<bool> updateMahasiswaProfile(Map<String, dynamic> updatedData) async {
    _setLoading(true);
    _clearErrorMessage();
    try {
      final updated = await MahasiswaApi.updateMahasiswaProfile(updatedData);
      if (updated != null) {
        _currentMahasiswa = Mahasiswa.fromJson(updated);
        notifyListeners();
        return true;
      } else {
        _setErrorMessage("Gagal memperbarui profil.");
        return false;
      }
    } catch (e) {
      debugPrint("❌ updateMahasiswaProfile error: $e");
      _setErrorMessage(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }
}
