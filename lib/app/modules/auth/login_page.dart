import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/user_role.dart';
import '../../routes/app_routes.dart';
import 'auth_controller.dart';

/// Halaman Login dengan pilihan 3 Role (Admin, Penyelenggara Event, Pengguna),
/// validasi Form, REST API reqres.in, dan Secure Storage.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  late final TextEditingController _apiKeyController;
  bool _obscurePassword = true;
  UserRole _selectedRole = UserRole.pengguna;

  AuthController get _authController => Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    _apiKeyController = TextEditingController(
      text: _authController.apiKey.value,
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _apiKeyController.dispose();
    super.dispose();
  }

  void _fillDemoCredentials() {
    if (_authController.useLocalSimulation.value) {
      switch (_selectedRole) {
        case UserRole.admin:
          _emailController.text = 'admin@kampus.ac.id';
          _passwordController.text = 'admin123';
          break;
        case UserRole.penyelenggara:
          _emailController.text = 'panitia@kampus.ac.id';
          _passwordController.text = 'panitia123';
          break;
        case UserRole.pengguna:
          _emailController.text = 'eve.holt@reqres.in';
          _passwordController.text = 'cityslicka';
          break;
      }
    } else {
      _emailController.text = 'eve.holt@reqres.in';
      _passwordController.text = 'cityslicka';
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      _authController.login(
        _emailController.text,
        _passwordController.text,
        selectedRole: _selectedRole,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          _selectedRole.badgeColor,
                          colorScheme.tertiary,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          _selectedRole.icon,
                          color: Colors.white,
                          size: 36,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Masuk ke EventKampus',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _selectedRole.description,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: BorderSide(color: colorScheme.outlineVariant),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Pilih Role Akun',
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: UserRole.values.map((role) {
                                final isSelected = _selectedRole == role;
                                return ChoiceChip(
                                  avatar: Icon(role.icon, size: 16),
                                  label: Text(role.shortLabel),
                                  selected: isSelected,
                                  onSelected: (_) {
                                    setState(() {
                                      _selectedRole = role;
                                    });
                                  },
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                labelText: 'Email',
                                hintText: 'eve.holt@reqres.in',
                                prefixIcon: Icon(Icons.email_outlined),
                                border: OutlineInputBorder(),
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Email wajib diisi';
                                }
                                if (!v.contains('@') || !v.contains('.')) {
                                  return 'Email tidak valid';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              decoration: InputDecoration(
                                labelText: 'Password',
                                prefixIcon: const Icon(Icons.lock_outline),
                                border: const OutlineInputBorder(),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  },
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.length < 6) {
                                  return 'Minimal 6 karakter';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 10),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                onPressed: _fillDemoCredentials,
                                icon: const Icon(Icons.auto_fix_high, size: 18),
                                label: Text(
                                  'Isi Akun Uji (${_selectedRole.shortLabel})',
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Obx(
                              () => FilledButton.icon(
                                onPressed: _authController.isLoading.value
                                    ? null
                                    : _submit,
                                icon: _authController.isLoading.value
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(Icons.login_rounded),
                                label: Text(
                                  _authController.isLoading.value
                                      ? 'Memverifikasi...'
                                      : 'Masuk sebagai ${_selectedRole.shortLabel}',
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                const Text('Belum punya akun?'),
                                TextButton(
                                  onPressed: () =>
                                      Get.toNamed(AppRoutes.register),
                                  child: const Text('Daftar di sini'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    elevation: 0,
                    color: colorScheme.primary.withAlpha(14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: ExpansionTile(
                      shape: const Border(),
                      leading: Icon(
                        Icons.vpn_key_outlined,
                        color: colorScheme.primary,
                      ),
                      title: Text(
                        'Konfigurasi API Key / Mode Simulasi',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      children: [
                        TextField(
                          controller: _apiKeyController,
                          onChanged: _authController.updateApiKey,
                          decoration: const InputDecoration(
                            labelText: 'x-api-key reqres.in (opsional)',
                            hintText: 'Tempel API key dari reqres.in jika diminta',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Obx(
                          () => SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Mode Simulasi Lokal'),
                            subtitle: const Text(
                              'Admin: admin@kampus.ac.id / admin123\n'
                              'Penyelenggara: panitia@kampus.ac.id / panitia123\n'
                              'Pengguna: eve.holt@reqres.in / cityslicka',
                            ),
                            value: _authController.useLocalSimulation.value,
                            onChanged: _authController.toggleLocalSimulation,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
