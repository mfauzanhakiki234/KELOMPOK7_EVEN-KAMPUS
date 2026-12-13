import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/user_role.dart';
import '../../data/repositories/event_repository.dart';
import '../../routes/app_routes.dart';
import '../auth/auth_controller.dart';

/// Dashboard khusus Role 3: PENGGUNA (Mahasiswa / Peserta).
/// Fokus pada eksplorasi event terverifikasi, RSVP, dan daftar event diikuti.
class UserHomePage extends StatelessWidget {
  const UserHomePage({super.key});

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
    final authController = Get.find<AuthController>();
    final repo = Get.find<EventRepository>();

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
      body: Obx(() {
        final approvedEvents = repo.approvedEvents;
        final myEvents = repo.myRegisteredEvents;
        final featuredEvent =
            approvedEvents.isNotEmpty ? approvedEvents.first : null;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    UserRole.pengguna.badgeColor,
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
                        child: Icon(
                          UserRole.pengguna.icon,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withAlpha(45),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'ROLE: PENGGUNA / MAHASISWA',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Halo, ${authController.userName.value.isEmpty ? 'Mahasiswa' : authController.userName.value}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Temukan seminar, workshop, lomba, dan kegiatan UKM terverifikasi '
                    'di kampus dalam satu aplikasi.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withAlpha(235),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.tonalIcon(
                    onPressed: () => Get.toNamed(AppRoutes.events),
                    icon: const Icon(Icons.explore_outlined),
                    label: const Text('Jelajahi Daftar Event'),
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
                    subtitle: '${approvedEvents.length} event tersedia',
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
              'Event yang Saya Ikuti (${myEvents.length})',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            if (myEvents.isEmpty)
              Card(
                elevation: 0,
                color: colorScheme.primary.withAlpha(14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  leading: Icon(
                    Icons.confirmation_num_outlined,
                    color: colorScheme.primary,
                  ),
                  title: const Text('Belum ada event yang didaftari'),
                  subtitle: const Text(
                    'Buka Daftar Event lalu lakukan RSVP pada kegiatan favoritmu.',
                  ),
                ),
              )
            else
              ...myEvents.map(
                (event) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: Colors.green.withAlpha(120)),
                    ),
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFFD1FAE5),
                        child: Icon(Icons.check, color: Colors.green),
                      ),
                      title: Text(
                        event.nama,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text('${event.tanggal} • ${event.lokasi}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Get.toNamed(
                        AppRoutes.eventDetail,
                        arguments: {
                          'nama': event.nama,
                          'deskripsi': event.deskripsi,
                          'event': event,
                        },
                      ),
                    ),
                  ),
                ),
              ),
            if (featuredEvent != null) ...[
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
                    child: Icon(
                      Icons.campaign_outlined,
                      color: colorScheme.primary,
                    ),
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
                  trailing:
                      const Icon(Icons.arrow_forward_ios_rounded, size: 16),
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
            ],
          ],
        );
      }),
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
