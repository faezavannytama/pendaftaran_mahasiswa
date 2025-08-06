import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:http/http.dart' as http;
import '../utils/storage_helper.dart';

class ApiClient {
  static const String baseUrl = "http://192.168.110.33:8000/api";
  static const Duration _timeout = Duration(seconds: 10);

  // 🔐 Header JSON
  static Future<Map<String, String>> _headers(bool useAuth) async {
    final token = useAuth ? await StorageHelper.getToken() : null;
    return {
      "Content-Type": "application/json",
      "Accept": "application/json",
      if (token != null) "Authorization": "Bearer $token",
    };
  }

  // 🔐 Header Multipart
  static Future<Map<String, String>> _multipartHeaders(bool useAuth) async {
    final token = useAuth ? await StorageHelper.getToken() : null;
    return {
      "Accept": "application/json",
      if (token != null) "Authorization": "Bearer $token",
    };
  }

  // ================================================================
  // 📌 JSON REQUESTS – Return Map<String, dynamic>
  // ================================================================

  static Future<Map<String, dynamic>> get(
    String endpoint, {
    bool useAuth = true,
  }) async {
    final headers = await _headers(useAuth);
    try {
      final response = await http
          .get(Uri.parse("$baseUrl/$endpoint"), headers: headers)
          .timeout(_timeout);
      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  static Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body, {
    bool useAuth = true,
  }) async {
    final headers = await _headers(useAuth);
    try {
      final response = await http
          .post(Uri.parse("$baseUrl/$endpoint"),
              headers: headers, body: jsonEncode(body))
          .timeout(_timeout);
      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  static Future<Map<String, dynamic>> put(
    String endpoint,
    Map<String, dynamic> body, {
    bool useAuth = true,
  }) async {
    final headers = await _headers(useAuth);
    try {
      final response = await http
          .put(Uri.parse("$baseUrl/$endpoint"),
              headers: headers, body: jsonEncode(body))
          .timeout(_timeout);
      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  static Future<Map<String, dynamic>> delete(
    String endpoint, {
    bool useAuth = true,
  }) async {
    final headers = await _headers(useAuth);
    try {
      final response = await http
          .delete(Uri.parse("$baseUrl/$endpoint"), headers: headers)
          .timeout(_timeout);
      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  // ================================================================
  // 📌 MULTIPART REQUESTS – Return http.Response
  // ================================================================

  static Future<http.Response> multipartPost(
    String endpoint,
    Map<String, dynamic> fields,
    String fileKey,
    File file,
  ) async {
    final uri = Uri.parse("$baseUrl/$endpoint");
    final request = http.MultipartRequest('POST', uri);
    request.headers.addAll(await _multipartHeaders(true));
    fields.forEach((key, value) => request.fields[key] = value.toString());
    request.files.add(await http.MultipartFile.fromPath(fileKey, file.path));
    final streamedResponse = await request.send();
    return await http.Response.fromStream(streamedResponse);
  }

  static Future<http.Response> multipartPut(
    String endpoint,
    Map<String, dynamic> fields,
    String fileKey,
    File file,
  ) async {
    final uri = Uri.parse("$baseUrl/$endpoint");
    final request = http.MultipartRequest('POST', uri);
    request.headers.addAll(await _multipartHeaders(true));
    request.fields['_method'] = 'PUT';
    fields.forEach((key, value) => request.fields[key] = value.toString());
    request.files.add(await http.MultipartFile.fromPath(fileKey, file.path));
    final streamedResponse = await request.send();
    return await http.Response.fromStream(streamedResponse);
  }

  // ================================================================
  // 📌 JSON RESPONSE HANDLER
  // ================================================================

  static Map<String, dynamic> _handleResponse(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return decoded is Map<String, dynamic> ? decoded : {'data': decoded};
      }

      return {
        'success': false,
        'message': decoded['message'] ?? 'Terjadi kesalahan.',
        'errors': decoded['errors'] ?? {},
        'code': response.statusCode,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Format response tidak valid (bukan JSON)',
        'raw': response.body,
        'code': response.statusCode,
      };
    }
  }

  static Map<String, dynamic> _handleError(Object error) {
    String message;

    if (error is SocketException) {
      message = 'Tidak ada koneksi internet.';
    } else if (error is http.ClientException) {
      message = 'Gagal terhubung ke server.';
    } else if (error is TimeoutException) {
      message = 'Permintaan melebihi batas waktu.';
    } else {
      message = 'Kesalahan tidak diketahui: $error';
    }

    return {
      'success': false,
      'message': message,
    };
  }
}
