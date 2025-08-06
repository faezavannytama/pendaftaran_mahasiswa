import 'package:flutter/foundation.dart';
import 'package:pendaftaran_mahasiswa/core/utils/storage_helper.dart';
import 'package:pendaftaran_mahasiswa/models/user.dart';
import '../core/api/api_client.dart';

class AuthProvider with ChangeNotifier {
  String? _token;
  String? _role;
  User? _user;

  String? get token => _token;
  String? get role => _role;
  User? get user => _user;

  /// ✅ Login menggunakan email & password
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final data = await ApiClient.post(
        "auth/login",
        {"email": email, "password": password},
        useAuth: false,
      );

      debugPrint("📥 Response Login: $data");

      if (data["access_token"] != null) {
        _token = data["access_token"];
        _role = data["user"]?["role"];
        _user = data["user"] != null ? User.fromJson(data["user"]) : null;

        await StorageHelper.saveToken(_token!);
        notifyListeners();

        return {
          "success": true,
          "message": "Login berhasil",
          "user": data["user"],
        };
      } else {
        return {
          "success": false,
          "message": data["message"] ?? "Token tidak ditemukan",
        };
      }
    } catch (e) {
      debugPrint("🔥 Error Login: $e");
      return {
        "success": false,
        "message": "Terjadi kesalahan saat login: ${e.toString()}",
      };
    }
  }

  /// ✅ Register user baru (dengan password_confirmation)
  Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    try {
      // Pastikan password_confirmation dikirim
      if (!data.containsKey('password_confirmation') &&
          data.containsKey('password')) {
        data['password_confirmation'] = data['password'];
      }

      final response = await ApiClient.post(
        "auth/register",
        data,
        useAuth: false,
      );

      debugPrint("📥 Response Register: $response");

      if (response["success"] == true) {
        return {
          "success": true,
          "message": response["message"] ?? "Registrasi berhasil",
        };
      } else {
        debugPrint(
            "❌ Register gagal: ${response["message"] ?? "Unknown error"}");
        return {
          "success": false,
          "message": response["message"] ?? "Register gagal",
          "errors": response["errors"] ?? {},
        };
      }
    } catch (e) {
      debugPrint("🔥 Error Register: $e");
      return {
        "success": false,
        "message": "Terjadi kesalahan saat registrasi: ${e.toString()}",
      };
    }
  }

  /// ✅ Logout user
  Future<void> logout() async {
    try {
      await ApiClient.post("auth/logout", {}, useAuth: true);
    } catch (e) {
      debugPrint("⚠️ Logout API error: $e");
    } finally {
      _token = null;
      _role = null;
      _user = null;
      await StorageHelper.clearToken();
      notifyListeners();
    }
  }
}
