import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/widgets/event_banner_image.dart';
import '../../data/models/event_model.dart';
import '../../data/models/user_role.dart';
import '../../data/repositories/event_repository.dart';
import '../../routes/app_routes.dart';
import '../auth/auth_controller.dart';

/// Dashboard khusus Role 1: ADMIN KAMPUS.
/// Fokus pada verifikasi pengajuan event, monitoring statistik, dan pengelolaan sistem.
class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  void _confirmLogout(AuthController authController) {
    Get.defaultDialog(
      title: 'Konfirmasi Logout',
      middleText: 'Keluar dari sesi Admin Kampus?',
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
        title: const Text('Dashboard Admin'),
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed(AppRoutes.createEvent),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Event'),
      ),
      body: Obx(() {
        final allEvents = repo.events;
        final pending = repo.pendingEvents;
        final approved = repo.approvedEvents;
        final totalParticipants = allEvents.fold<int>(
          0,
          (sum, item) => sum + item.terdaftar,
        );

        final organizerStats = <String, int>{};
        for (final e in allEvents) {
          organizerStats[e.penyelenggara] =
              (organizerStats[e.penyelenggara] ?? 0) + 1;
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    UserRole.admin.badgeColor,
                    colorScheme.primary,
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
                          color: Colors.white.withAlpha(40),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          UserRole.admin.icon,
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
                                'ROLE: ADMIN KAMPUS',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              authController.userName.value.isEmpty
                                  ? 'Administrator'
                                  : authController.userName.value,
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
                  const Text(
                    'Panel kendali verifikasi pengajuan event organisasi, '
                    'moderasi konten, dan pemantauan peserta kampus.',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: () => Get.toNamed(AppRoutes.createEvent),
                        icon: const Icon(Icons.add_circle_outline),
                        label: const Text('Tambah Event Baru'),
                      ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white70),
                        ),
                        onPressed: () => Get.toNamed(AppRoutes.events),
                        icon: const Icon(Icons.fact_check_outlined),
                        label: const Text('Kelola Semua Event'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.7,
              children: [
                _StatCard(
                  label: 'Total Event',
                  value: '${allEvents.length}',
                  icon: Icons.event_note_rounded,
                  color: colorScheme.primary,
                ),
                _StatCard(
                  label: 'Perlu Verifikasi',
                  value: '${pending.length}',
                  icon: Icons.pending_actions_rounded,
                  color: Colors.orange.shade700,
                ),
                _StatCard(
                  label: 'Event Disetujui',
                  value: '${approved.length}',
                  icon: Icons.verified_rounded,
                  color: Colors.green.shade700,
                ),
                _StatCard(
                  label: 'Total Peserta',
                  value: '$totalParticipants',
                  icon: Icons.groups_rounded,
                  color: Colors.indigo,
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Antrean Verifikasi Event (${pending.length})',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (pending.isEmpty)
              Card(
                elevation: 0,
                color: Colors.green.withAlpha(20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const ListTile(
                  leading: Icon(Icons.check_circle_outline, color: Colors.green),
                  title: Text('Semua pengajuan event telah diverifikasi'),
                  subtitle: Text(
                    'Tidak ada event yang menunggu persetujuan saat ini.',
                  ),
                ),
              )
            else
              ...pending.map(
                (event) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _PendingEventCard(
                    event: event,
                    onApprove: () {
                      repo.updateStatus(event.id, EventStatus.approved);
                      Get.snackbar(
                        'Event Disetujui',
                        '"${event.nama}" kini tampil untuk Pengguna.',
                        snackPosition: SnackPosition.BOTTOM,
                      );
                    },
                    onReject: () {
                      repo.updateStatus(event.id, EventStatus.rejected);
                      Get.snackbar(
                        'Event Ditolak',
                        '"${event.nama}" ditandai ditolak.',
                        snackPosition: SnackPosition.BOTTOM,
                      );
                    },
                    onDetail: () => Get.toNamed(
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
            const SizedBox(height: 16),
            Text(
              'Organisasi Penyelenggara Aktif',
              style: theme.textTheme.titleMedium?.copyWith(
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
                children: organizerStats.entries.map((entry) {
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: colorScheme.primaryContainer,
                      child: Icon(
                        Icons.apartment_rounded,
                        color: colorScheme.primary,
                        size: 20,
                      ),
                    ),
                    title: Text(entry.key),
                    trailing: Chip(
                      label: Text('${entry.value} event'),
                      visualDensity: VisualDensity.compact,
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: color.withAlpha(22),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 22),
                const Spacer(),
                Text(
                  value,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PendingEventCard extends StatelessWidget {
  final EventModel event;
  final VoidCallback onApprove;
  final VoidCallback onReject;
  final VoidCallback onDetail;

  const _PendingEventCard({
    required this.event,
    required this.onApprove,
    required this.onReject,
    required this.onDetail,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.orange.withAlpha(120)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (event.hasBanner) ...[
              EventBannerImage(
                bannerBytes: event.bannerBytes,
                bannerUrl: event.bannerUrl,
                maxHeight: 260,
              ),
              const SizedBox(height: 12),
            ],
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange.withAlpha(35),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    event.status.label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: Colors.orange.shade800,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: onDetail,
                  child: const Text('Lihat Detail'),
                ),
              ],
            ),
            Text(
              event.nama,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Penyelenggara: ${event.penyelenggara}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              '${event.tanggal} • ${event.lokasi}',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onReject,
                    icon: const Icon(Icons.close, size: 18),
                    label: const Text('Tolak'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.green.shade700,
                    ),
                    onPressed: onApprove,
                    icon: const Icon(Icons.check, size: 18),
                    label: const Text('Setujui'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
