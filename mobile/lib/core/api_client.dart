
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import '../storage/token_storage.dart';

class ApiClient {
  final TokenStorage tokenStorage = TokenStorage();

  Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body, {
    bool authenticated = false,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    if (authenticated) {
      final token = await tokenStorage.getToken();

      if (token == null || token.isEmpty) {
        throw Exception('Token autentikasi tidak ditemukan.');
      }

      headers['Authorization'] = 'Bearer $token';
    }

    final response = await http
        .post(
          Uri.parse('${ApiConfig.baseUrl}/$endpoint'),
          headers: headers,
          body: jsonEncode(body),
        )
        .timeout(ApiConfig.timeout);

    final Map<String, dynamic> data =
        response.body.isNotEmpty
            ? jsonDecode(response.body) as Map<String, dynamic>
            : {};

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      throw Exception(
        data['message'] ?? 'Terjadi kesalahan pada server.',
      );
    }

    return data;
  }

  Future<Map<String, dynamic>> get(
    String endpoint, {
    bool authenticated = false,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
    };

    if (authenticated) {
      final token = await tokenStorage.getToken();

      if (token == null || token.isEmpty) {
        throw Exception('Token autentikasi tidak ditemukan.');
      }

      headers['Authorization'] = 'Bearer $token';
    }

    final response = await http
        .get(
          Uri.parse('${ApiConfig.baseUrl}/$endpoint'),
          headers: headers,
        )
        .timeout(ApiConfig.timeout);

    final Map<String, dynamic> data =
        response.body.isNotEmpty
            ? jsonDecode(response.body) as Map<String, dynamic>
            : {};

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      throw Exception(
        data['message'] ?? 'Gagal mengambil data.',
      );
    }

    return data;
  }
}
