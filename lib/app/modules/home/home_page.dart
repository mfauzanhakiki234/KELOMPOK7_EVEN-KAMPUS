import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/providers/mock_event_data.dart';
import '../../routes/app_routes.dart';
import '../auth/auth_controller.dart';

/// Halaman 1: Home — Beranda EventKampus & pusat navigasi GetX.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _confirmLogout(AuthController authController) {
    Get.defaultDialog(
      title: 'Konfirmasi Logout',
      middleText: 'Yakin ingin keluar dan menghapus sesi token?',
      textConfirm: 'Keluar',
      textCancel: 'Batal',
      onConfirm: () {
        Get.back();
        authController.logout();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final featuredEvent = MockEventData.events.first;
    final authController = Get.find<AuthController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('EventKampus'),
        actions: [
          IconButton(
            tooltip: 'Pengaturan',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Get.toNamed(AppRoutes.settings),
          ),
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => _confirmLogout(authController),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  colorScheme.primary,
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
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(45),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.school_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Obx(
                        () => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Halo, ${authController.userName.value.isEmpty ? 'Mahasiswa' : authController.userName.value}',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                            const Text(
                              'Portal EventKampus',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Temukan seminar, workshop, lomba, dan kegiatan UKM terbaru '
                  'di kampus dalam satu aplikasi.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withAlpha(235),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.tonalIcon(
                  onPressed: () => Get.toNamed(AppRoutes.events),
                  icon: const Icon(Icons.explore_outlined),
                  label: const Text('Lihat Semua Event'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Menu Utama',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _QuickMenuCard(
                  icon: Icons.event_note_rounded,
                  title: 'Daftar Event',
                  subtitle: '${MockEventData.events.length} event tersedia',
                  color: colorScheme.primaryContainer,
                  onTap: () => Get.toNamed(AppRoutes.events),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickMenuCard(
                  icon: Icons.tune_rounded,
                  title: 'Pengaturan',
                  subtitle: 'Tema & keamanan',
                  color: colorScheme.secondaryContainer,
                  onTap: () => Get.toNamed(AppRoutes.settings),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Sorotan Event Terdekat',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: colorScheme.outlineVariant),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                backgroundColor: colorScheme.primaryContainer,
                child: Icon(Icons.campaign_outlined, color: colorScheme.primary),
              ),
              title: Text(
                featuredEvent.nama,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  '${featuredEvent.tanggal} • ${featuredEvent.lokasi}',
                ),
              ),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
              onTap: () => Get.toNamed(
                AppRoutes.eventDetail,
                arguments: {
                  'nama': featuredEvent.nama,
                  'deskripsi': featuredEvent.deskripsi,
                  'event': featuredEvent,
                },
              ),
            ),
          ),
          const SizedBox(height: 20),
          Card(
            elevation: 0,
            color: colorScheme.primary.withAlpha(18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.verified_user_outlined,
                          color: colorScheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        'Progress Proyek Akhir (T10 & T11)',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Obx(
                    () => Text(
                      'Navigasi GetX (T10) & Autentikasi + Secure Storage + '
                      'AuthMiddleware (T11) aktif. Sesi: ${authController.userEmail.value}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickMenuCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _QuickMenuCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: color.withAlpha(150),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 28),
              const SizedBox(height: 12),
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(subtitle, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
