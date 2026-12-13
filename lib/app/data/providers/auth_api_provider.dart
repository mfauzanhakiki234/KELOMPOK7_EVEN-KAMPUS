import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiKeyRequiredException implements Exception {
  final String message;
  const ApiKeyRequiredException(this.message);

  @override
  String toString() => message;
}

/// Provider REST API untuk autentikasi menggunakan endpoint latihan reqres.in.
class AuthApiProvider {
  AuthApiProvider({http.Client? client}) : _client = client ?? http.Client();

  static const String _baseUrl = 'https://reqres.in/api';
  final http.Client _client;

  Map<String, String> _buildHeaders({String? apiKey, String? bearerToken}) {
    return {
      'Content-Type': 'application/json',
      if (apiKey != null && apiKey.trim().isNotEmpty) 'x-api-key': apiKey.trim(),
      if (bearerToken != null && bearerToken.trim().isNotEmpty)
        'Authorization': 'Bearer ${bearerToken.trim()}',
    };
  }

  /// Login ke REST API (`POST https://reqres.in/api/login`) dan mengembalikan token.
  Future<String> loginApi(
    String email,
    String password, {
    String? apiKey,
  }) async {
    final response = await _client
        .post(
          Uri.parse('$_baseUrl/login'),
          headers: _buildHeaders(apiKey: apiKey),
          body: jsonEncode({
            'email': email.trim(),
            'password': password,
          }),
        )
        .timeout(const Duration(seconds: 12));

    final Map<String, dynamic> data = response.body.isNotEmpty
        ? jsonDecode(response.body) as Map<String, dynamic>
        : <String, dynamic>{};

    if (response.statusCode == 200 && data['token'] != null) {
      return data['token'].toString();
    }

    final errorText = data['error']?.toString() ?? 'Login gagal';
    if (response.statusCode == 401 ||
        errorText.toLowerCase().contains('api key')) {
      throw ApiKeyRequiredException(
        'Server reqres.in meminta x-api-key ($errorText). '
        'Masukkan API Key reqres.in atau aktifkan Mode Simulasi Lokal.',
      );
    }

    throw Exception(errorText);
  }

  /// Register ke REST API (`POST https://reqres.in/api/register`) dan mengembalikan token.
  Future<String> registerApi(
    String email,
    String password, {
    String? apiKey,
  }) async {
    final response = await _client
        .post(
          Uri.parse('$_baseUrl/register'),
          headers: _buildHeaders(apiKey: apiKey),
          body: jsonEncode({
            'email': email.trim(),
            'password': password,
          }),
        )
        .timeout(const Duration(seconds: 12));

    final Map<String, dynamic> data = response.body.isNotEmpty
        ? jsonDecode(response.body) as Map<String, dynamic>
        : <String, dynamic>{};

    if (response.statusCode == 200 && data['token'] != null) {
      return data['token'].toString();
    }

    final errorText = data['error']?.toString() ?? 'Registrasi gagal';
    if (response.statusCode == 401 ||
        errorText.toLowerCase().contains('api key')) {
      throw ApiKeyRequiredException(
        'Server reqres.in meminta x-api-key ($errorText). '
        'Masukkan API Key reqres.in atau aktifkan Mode Simulasi Lokal.',
      );
    }

    throw Exception(errorText);
  }

  /// Contoh request terproteksi menyertakan header `Authorization: Bearer <token>`.
  Future<Map<String, dynamic>?> fetchProtectedProfile(
    String token, {
    String? apiKey,
  }) async {
    final response = await _client
        .get(
          Uri.parse('$_baseUrl/users/4'),
          headers: _buildHeaders(apiKey: apiKey, bearerToken: token),
        )
        .timeout(const Duration(seconds: 12));

    if (response.statusCode == 200 && response.body.isNotEmpty) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    return null;
  }
}
