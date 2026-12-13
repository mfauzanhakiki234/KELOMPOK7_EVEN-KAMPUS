import 'dart:convert';

import 'package:get/get.dart';

import '../../core/services/secure_storage_service.dart';
import '../../data/models/user_role.dart';
import '../../data/providers/auth_api_provider.dart';
import '../../routes/app_routes.dart';

/// Controller autentikasi terpusat dengan dukungan 3 role:
/// Admin, Penyelenggara Event, dan Pengguna.
class AuthController extends GetxController {
  AuthController({AuthApiProvider? apiProvider})
      : _apiProvider = apiProvider ?? AuthApiProvider();

  final AuthApiProvider _apiProvider;

  final RxBool isLoggedIn = false.obs;
  final RxBool isLoading = false.obs;
  final RxBool useLocalSimulation = false.obs;
  final RxString userEmail = ''.obs;
  final RxString userName = ''.obs;
  final RxString token = ''.obs;
  final RxString apiKey = ''.obs;
  final Rx<UserRole> userRole = UserRole.pengguna.obs;

  /// Akun simulasi lokal untuk masing-masing role.
  final Map<String, Map<String, String>> _localDemoUsers = {
    'admin@kampus.ac.id': {
      'password': 'admin123',
      'name': 'Admin Kemahasiswaan',
      'role': 'admin',
    },
    'panitia@kampus.ac.id': {
      'password': 'panitia123',
      'name': 'Panitia HIMSI',
      'role': 'penyelenggara',
    },
    'eve.holt@reqres.in': {
      'password': 'cityslicka',
      'name': 'Eve Holt (Mahasiswa SI)',
      'role': 'pengguna',
    },
  };

  String get homeRouteForRole {
    switch (userRole.value) {
      case UserRole.admin:
        return AppRoutes.adminHome;
      case UserRole.penyelenggara:
        return AppRoutes.organizerHome;
      case UserRole.pengguna:
        return AppRoutes.userHome;
    }
  }

  /// Mengecek token & role tersimpan di Secure Storage saat aplikasi dimulai.
  Future<void> checkSession() async {
    final savedToken = await SecureStorageService.readToken();
    final savedEmail = await SecureStorageService.readUserEmail();
    final savedName = await SecureStorageService.readUserName();
    final savedRole = await SecureStorageService.readUserRole();
    final savedApiKey = await SecureStorageService.readApiKey();

    apiKey.value = savedApiKey ?? '';
    if (savedToken != null && savedToken.isNotEmpty) {
      token.value = savedToken;
      userEmail.value = savedEmail ?? 'mahasiswa@kampus.ac.id';
      userName.value = savedName ?? _deriveNameFromEmail(userEmail.value);
      userRole.value = savedRole;
      isLoggedIn.value = true;
    } else {
      isLoggedIn.value = false;
    }
  }

  Future<void> updateApiKey(String value) async {
    apiKey.value = value.trim();
    await SecureStorageService.saveApiKey(apiKey.value);
  }

  void toggleLocalSimulation(bool value) {
    useLocalSimulation.value = value;
  }

  String get maskedToken {
    final raw = token.value;
    if (raw.isEmpty) return '-';
    if (raw.length <= 8) return '••••••••';
    return '${raw.substring(0, 4)}••••${raw.substring(raw.length - 4)}';
  }

  String _deriveNameFromEmail(String email) {
    final prefix = email.split('@').first;
    if (prefix.isEmpty) return 'Mahasiswa';
    return prefix
        .split(RegExp(r'[._-]+'))
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
        .join(' ');
  }

  String _createSampleJwt(String email, String name, UserRole role) {
    final header = base64Url.encode(utf8.encode('{"alg":"HS256","typ":"JWT"}'));
    final payload = base64Url.encode(
      utf8.encode(
        jsonEncode({
          'sub': email,
          'name': name,
          'role': role.key,
          'iat': DateTime.now().millisecondsSinceEpoch ~/ 1000,
        }),
      ),
    );
    return '$header.$payload.eventkampus_demo_sig';
  }

  Future<void> login(
    String email,
    String password, {
    UserRole selectedRole = UserRole.pengguna,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    isLoading.value = true;
    try {
      String receivedToken;
      String resolvedName = _deriveNameFromEmail(normalizedEmail);
      UserRole resolvedRole = selectedRole;

      if (useLocalSimulation.value) {
        final record = _localDemoUsers[normalizedEmail];
        if (record == null || record['password'] != password) {
          throw Exception('Email atau password simulasi tidak cocok.');
        }
        resolvedName = record['name'] ?? resolvedName;
        // Untuk akun uji reqres.in di simulasi, izinkan mengikuti role pilihan UI
        resolvedRole = normalizedEmail == 'eve.holt@reqres.in'
            ? selectedRole
            : UserRole.fromKey(record['role']);
        receivedToken =
            _createSampleJwt(normalizedEmail, resolvedName, resolvedRole);
      } else {
        receivedToken = await _apiProvider.loginApi(
          normalizedEmail,
          password,
          apiKey: apiKey.value,
        );
      }

      await SecureStorageService.saveSession(
        token: receivedToken,
        email: normalizedEmail,
        role: resolvedRole,
        name: resolvedName,
      );

      token.value = receivedToken;
      userEmail.value = normalizedEmail;
      userName.value = resolvedName;
      userRole.value = resolvedRole;
      isLoggedIn.value = true;

      Get.offAllNamed(homeRouteForRole);
      Get.snackbar(
        'Login Berhasil (${resolvedRole.shortLabel})',
        'Selamat datang, $resolvedName!',
        snackPosition: SnackPosition.BOTTOM,
      );
    } on ApiKeyRequiredException catch (e) {
      Get.snackbar(
        'API Key reqres.in Diperlukan',
        e.message,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 5),
      );
    } catch (e) {
      Get.snackbar(
        'Login Gagal',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    UserRole role = UserRole.pengguna,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final trimmedName = name.trim();
    isLoading.value = true;
    try {
      String receivedToken;

      if (useLocalSimulation.value) {
        _localDemoUsers[normalizedEmail] = {
          'password': password,
          'name': trimmedName,
          'role': role.key,
        };
        receivedToken = _createSampleJwt(normalizedEmail, trimmedName, role);
      } else {
        receivedToken = await _apiProvider.registerApi(
          normalizedEmail,
          password,
          apiKey: apiKey.value,
        );
      }

      await SecureStorageService.saveSession(
        token: receivedToken,
        email: normalizedEmail,
        role: role,
        name: trimmedName,
      );

      token.value = receivedToken;
      userEmail.value = normalizedEmail;
      userName.value = trimmedName;
      userRole.value = role;
      isLoggedIn.value = true;

      Get.offAllNamed(homeRouteForRole);
      Get.snackbar(
        'Registrasi Berhasil (${role.shortLabel})',
        'Akun $trimmedName siap digunakan.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } on ApiKeyRequiredException catch (e) {
      Get.snackbar(
        'API Key reqres.in Diperlukan',
        e.message,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 5),
      );
    } catch (e) {
      Get.snackbar(
        'Registrasi Gagal',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> verifyBearerRequest() async {
    if (token.value.isEmpty) return;
    if (useLocalSimulation.value) {
      Get.snackbar(
        'Header Bearer Siap',
        'Role ${userRole.value.shortLabel} • Authorization: Bearer $maskedToken',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    try {
      final profile = await _apiProvider.fetchProtectedProfile(
        token.value,
        apiKey: apiKey.value,
      );
      if (profile != null) {
        Get.snackbar(
          'Token Valid (Bearer)',
          'Request terautentikasi ke reqres.in berhasil.',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        Get.snackbar(
          'Respons Server',
          'Header Bearer terkirim, namun server tidak mengembalikan profil.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Gagal Menguji Token',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> logout() async {
    await SecureStorageService.clearSession();
    token.value = '';
    userEmail.value = '';
    userName.value = '';
    userRole.value = UserRole.pengguna;
    isLoggedIn.value = false;
    Get.offAllNamed(AppRoutes.login);
    Get.snackbar(
      'Logout Berhasil',
      'Sesi Anda telah dihapus dari Secure Storage.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
