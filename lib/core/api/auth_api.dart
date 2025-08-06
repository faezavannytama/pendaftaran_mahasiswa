import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../utils/storage_helper.dart';

class ApiClient {
  static const String baseUrl = "http://192.168.110.33:8000/api";

  /// ✅ Header untuk JSON request
  static Future<Map<String, String>> _headers(bool useAuth) async {
    String? token = useAuth ? await StorageHelper.getToken() : null;
    return {
      "Content-Type": "application/json",
      "Accept": "application/json",
      if (token != null) "Authorization": "Bearer $token",
    };
  }

  /// ✅ Header untuk multipart (tidak ada Content-Type JSON)
  static Future<Map<String, String>> _multipartHeaders(bool useAuth) async {
    String? token = useAuth ? await StorageHelper.getToken() : null;
    return {
      "Accept": "application/json",
      if (token != null) "Authorization": "Bearer $token",
    };
  }

  // =================================================================
  // 📌 JSON REQUEST – langsung return Map<String, dynamic>
  // =================================================================

  static Future<Map<String, dynamic>> get(
    String endpoint, {
    bool useAuth = true,
  }) async {
    final headers = await _headers(useAuth);
    final response =
        await http.get(Uri.parse("$baseUrl/$endpoint"), headers: headers);

    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body, {
    bool useAuth = true,
  }) async {
    final headers = await _headers(useAuth);
    final response = await http.post(
      Uri.parse("$baseUrl/$endpoint"),
      headers: headers,
      body: jsonEncode(body),
    );

    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> put(
    String endpoint,
    Map<String, dynamic> body, {
    bool useAuth = true,
  }) async {
    final headers = await _headers(useAuth);
    final response = await http.put(
      Uri.parse("$baseUrl/$endpoint"),
      headers: headers,
      body: jsonEncode(body),
    );

    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> delete(
    String endpoint, {
    bool useAuth = true,
  }) async {
    final headers = await _headers(useAuth);
    final response =
        await http.delete(Uri.parse("$baseUrl/$endpoint"), headers: headers);

    return _handleResponse(response);
  }

  // =================================================================
  // 📌 MULTIPART REQUEST (tetap return raw Response karena kompleks)
  // =================================================================

  static Future<http.Response> multipartPost(
    String endpoint,
    Map<String, dynamic> fields,
    String fileKey,
    File file,
  ) async {
    var request = http.MultipartRequest(
      'POST',
      Uri.parse("$baseUrl/$endpoint"),
    );
    request.headers.addAll(await _multipartHeaders(true));

    fields.forEach((key, value) {
      request.fields[key] = value.toString();
    });

    request.files.add(await http.MultipartFile.fromPath(fileKey, file.path));

    var streamedResponse = await request.send();
    return await http.Response.fromStream(streamedResponse);
  }

  static Future<http.Response> multipartPut(
    String endpoint,
    Map<String, dynamic> fields,
    String fileKey,
    File file,
  ) async {
    var request = http.MultipartRequest(
      'POST',
      Uri.parse("$baseUrl/$endpoint"),
    );
    request.headers.addAll(await _multipartHeaders(true));

    fields.forEach((key, value) {
      request.fields[key] = value.toString();
    });

    request.files.add(await http.MultipartFile.fromPath(fileKey, file.path));
    request.fields['_method'] = 'PUT'; // Laravel butuh ini

    var streamedResponse = await request.send();
    return await http.Response.fromStream(streamedResponse);
  }

  // =================================================================
  // 📌 Helper untuk handle JSON response
  // =================================================================
  static Map<String, dynamic> _handleResponse(http.Response response) {
    try {
      final data = jsonDecode(response.body);

      // ✅ Kalau bukan Map (misal List), bungkus biar konsisten
      if (data is Map<String, dynamic>) {
        return data;
      } else {
        return {"data": data};
      }
    } catch (e) {
      return {
        "success": false,
        "message": "Response bukan JSON",
        "raw": response.body
      };
    }
  }
}
