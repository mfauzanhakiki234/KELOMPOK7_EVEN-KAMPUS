import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../auth/auth_controller.dart';
import 'settings_controller.dart';

/// Halaman Pengaturan Aplikasi — menyimpan preferensi memakai GetStorage
/// dan menampilkan informasi akun, role, & token terenkripsi FlutterSecureStorage.
class SettingsPage extends GetView<SettingsController> {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final authController = Get.find<AuthController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Akun, Role & Keamanan (Secure Storage)',
            style: theme.textTheme.titleSmall?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: colorScheme.outlineVariant),
            ),
            child: Obx(() {
              final role = authController.userRole.value;
              return Column(
                children: [
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: role.badgeColor.withAlpha(35),
                      child: Icon(role.icon, color: role.badgeColor),
                    ),
                    title: Text(
                      authController.userName.value.isEmpty
                          ? 'Pengguna EventKampus'
                          : authController.userName.value,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(authController.userEmail.value),
                    trailing: Chip(
                      label: Text(role.shortLabel),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.security_outlined),
                    title: const Text('Token Tersimpan (Terenkripsi)'),
                    subtitle: Text(
                      'flutter_secure_storage: ${authController.maskedToken}',
                    ),
                    trailing: TextButton(
                      onPressed: authController.verifyBearerRequest,
                      child: const Text('Uji Bearer'),
                    ),
                  ),
                ],
              );
            }),
          ),
          const SizedBox(height: 20),
          Text(
            'Tampilan & Preferensi (GetStorage)',
            style: theme.textTheme.titleSmall?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: colorScheme.outlineVariant),
            ),
            child: Column(
              children: [
                Obx(
                  () => SwitchListTile.adaptive(
                    secondary: Icon(
                      controller.isDarkMode.value
                          ? Icons.dark_mode
                          : Icons.light_mode_outlined,
                    ),
                    title: const Text('Mode Gelap'),
                    subtitle: Text(
                      controller.isDarkMode.value
                          ? 'Aktif (tersimpan di GetStorage)'
                          : 'Nonaktif (tersimpan di GetStorage)',
                    ),
                    value: controller.isDarkMode.value,
                    onChanged: controller.toggleDarkMode,
                  ),
                ),
                const Divider(height: 1),
                Obx(
                  () => SwitchListTile.adaptive(
                    secondary: const Icon(Icons.notifications_active_outlined),
                    title: const Text('Notifikasi Pengingat Event'),
                    subtitle: const Text(
                      'Ingatkan H-1 sebelum event kampus dimulai',
                    ),
                    value: controller.eventReminder.value,
                    onChanged: controller.toggleEventReminder,
                  ),
                ),
                const Divider(height: 1),
                Obx(
                  () => SwitchListTile.adaptive(
                    secondary: const Icon(Icons.confirmation_num_outlined),
                    title: const Text('Default Event Gratis'),
                    subtitle: const Text(
                      'Aktifkan filter event gratis saat membuka Daftar Event',
                    ),
                    value: controller.onlyFreeEvents.value,
                    onChanged: controller.toggleOnlyFreeEvents,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer.withAlpha(110),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.storage_rounded, color: colorScheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pemisahan Penyimpanan Lokal',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Preferensi UI (Mode Gelap) disimpan dengan GetStorage, '
                        'sedangkan token login dan role disimpan terenkripsi dengan '
                        'flutter_secure_storage.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: controller.resetPreferences,
            icon: const Icon(Icons.restore),
            label: const Text('Reset Pengaturan ke Default'),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.error,
              foregroundColor: colorScheme.onError,
            ),
            onPressed: authController.logout,
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Keluar (Logout)'),
          ),
        ],
      ),
    );
  }
}
