import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../data/models/user_role.dart';

/// Layanan penyimpanan terenkripsi menggunakan [FlutterSecureStorage].
/// Menyimpan token autentikasi, identitas, dan role pengguna secara aman.
class SecureStorageService {
  SecureStorageService._();

  static const FlutterSecureStorage _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static const String _keyToken = 'token';
  static const String _keyUserEmail = 'user_email';
  static const String _keyUserName = 'user_name';
  static const String _keyUserRole = 'user_role';
  static const String _keyApiKey = 'reqres_api_key';

  static Future<void> saveSession({
    required String token,
    required String email,
    required UserRole role,
    String? name,
  }) async {
    await _storage.write(key: _keyToken, value: token);
    await _storage.write(key: _keyUserEmail, value: email);
    await _storage.write(key: _keyUserRole, value: role.key);
    if (name != null && name.isNotEmpty) {
      await _storage.write(key: _keyUserName, value: name);
    }
  }

  static Future<String?> readToken() => _storage.read(key: _keyToken);

  static Future<String?> readUserEmail() => _storage.read(key: _keyUserEmail);

  static Future<String?> readUserName() => _storage.read(key: _keyUserName);

  static Future<UserRole> readUserRole() async {
    final raw = await _storage.read(key: _keyUserRole);
    return UserRole.fromKey(raw);
  }

  static Future<void> saveApiKey(String apiKey) async {
    if (apiKey.trim().isEmpty) {
      await _storage.delete(key: _keyApiKey);
    } else {
      await _storage.write(key: _keyApiKey, value: apiKey.trim());
    }
  }

  static Future<String?> readApiKey() => _storage.read(key: _keyApiKey);

  static Future<void> clearSession() async {
    await _storage.delete(key: _keyToken);
    await _storage.delete(key: _keyUserEmail);
    await _storage.delete(key: _keyUserName);
    await _storage.delete(key: _keyUserRole);
  }
}
