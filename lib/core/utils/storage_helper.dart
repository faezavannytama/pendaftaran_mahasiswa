import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StorageHelper {
  static const _storage = FlutterSecureStorage();
  static const String _tokenKey = 'jwt_token';

  /// ✅ Simpan token
  static Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  /// ✅ Ambil token
  static Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  /// ✅ Hapus token
  static Future<void> clearToken() async {
    await _storage.delete(key: _tokenKey);
  }
}
