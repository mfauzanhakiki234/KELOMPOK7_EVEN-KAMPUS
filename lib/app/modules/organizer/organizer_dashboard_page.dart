import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/widgets/event_banner_image.dart';
import '../../data/models/event_model.dart';
import '../../data/models/user_role.dart';
import '../../data/repositories/event_repository.dart';
import '../../routes/app_routes.dart';
import '../auth/auth_controller.dart';

/// Dashboard khusus Role 2: PENYELENGGARA EVENT (UKM / Himpunan / Panitia).
/// Fokus pada pengajuan event baru, monitoring kuota pendaftar, dan status verifikasi.
class OrganizerDashboardPage extends StatelessWidget {
  const OrganizerDashboardPage({super.key});

  void _confirmLogout(AuthController authController) {
    Get.defaultDialog(
      title: 'Konfirmasi Logout',
      middleText: 'Keluar dari sesi Penyelenggara Event?',
      textConfirm: 'Keluar',
      textCancel: 'Batal',
      onConfirm: () {
        Get.back();
        authController.logout();
      },
    );
  }

  void _showParticipantsSheet(
    BuildContext context,
    EventModel event,
    List<String> participants,
  ) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pendaftar: ${event.nama}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                '${event.terdaftar}/${event.kuota} kuota terisi',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              if (participants.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text('Belum ada pendaftar tercatat.'),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: participants.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1),
                    itemBuilder: (context, index) {
                      return ListTile(
                        dense: true,
                        leading: CircleAvatar(
                          radius: 14,
                          child: Text('${index + 1}'),
                        ),
                        title: Text(participants[index]),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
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
        title: const Text('Dashboard Penyelenggara'),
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
        label: const Text('Buat Event'),
      ),
      body: Obx(() {
        final email = authController.userEmail.value;
        // Tampilkan event milik email login; jika akun reqres.in, sertakan contoh panitia
        final myEvents = repo.events.where((e) {
          if (email == 'eve.holt@reqres.in') {
            return e.createdByEmail == 'panitia@kampus.ac.id' ||
                e.createdByEmail == email;
          }
          return e.createdByEmail.toLowerCase() == email.toLowerCase();
        }).toList();

        final approvedCount =
            myEvents.where((e) => e.status == EventStatus.approved).length;
        final pendingCount =
            myEvents.where((e) => e.status == EventStatus.pending).length;
        final totalRegistrants = myEvents.fold<int>(
          0,
          (sum, e) => sum + e.terdaftar,
        );

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    UserRole.penyelenggara.badgeColor,
                    Colors.deepOrange.shade600,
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
                          UserRole.penyelenggara.icon,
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
                                'ROLE: PENYELENGGARA EVENT',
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
                                  ? 'Panitia Kampus'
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
                    'Ajukan event organisasi Anda, pantau status persetujuan '
                    'Admin, dan kelola kuota peserta yang mendaftar.',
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
                        label: const Text('Ajukan Event Baru'),
                      ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white70),
                        ),
                        onPressed: () => Get.toNamed(AppRoutes.events),
                        icon: const Icon(Icons.list_alt_rounded),
                        label: const Text('Semua Event'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _MiniMetric(
                    title: 'Event Saya',
                    value: '${myEvents.length}',
                    color: UserRole.penyelenggara.badgeColor,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MiniMetric(
                    title: 'Disetujui',
                    value: '$approvedCount',
                    color: Colors.green.shade700,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MiniMetric(
                    title: 'Pending',
                    value: '$pendingCount',
                    color: Colors.orange.shade800,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MiniMetric(
                    title: 'Pendaftar',
                    value: '$totalRegistrants',
                    color: colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Event yang Anda Kelola (${myEvents.length})',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            if (myEvents.isEmpty)
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: colorScheme.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Icon(Icons.event_available_outlined, size: 40),
                      const SizedBox(height: 8),
                      const Text('Belum ada event yang Anda buat.'),
                      const SizedBox(height: 10),
                      FilledButton.icon(
                        onPressed: () => Get.toNamed(AppRoutes.createEvent),
                        icon: const Icon(Icons.add),
                        label: const Text('Buat Event Pertama'),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...myEvents.map((event) {
                final progress = event.kuota > 0
                    ? (event.terdaftar / event.kuota).clamp(0.0, 1.0)
                    : 0.0;
                final participants = repo.participantsFor(event.id);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: colorScheme.outlineVariant),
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
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: event.status.color.withAlpha(30),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  event.status.label,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: event.status.color,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Chip(
                                label: Text(event.kategori),
                                visualDensity: VisualDensity.compact,
                              ),
                              const Spacer(),
                              IconButton(
                                tooltip: 'Hapus Event',
                                icon: Icon(
                                  Icons.delete_outline,
                                  color: colorScheme.error,
                                ),
                                onPressed: () {
                                  repo.deleteEvent(event.id);
                                  Get.snackbar(
                                    'Event Dihapus',
                                    '"${event.nama}" telah dihapus.',
                                    snackPosition: SnackPosition.BOTTOM,
                                  );
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            event.nama,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${event.tanggal} • ${event.lokasi}',
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Kuota Pendaftar',
                                style: theme.textTheme.labelSmall,
                              ),
                              Text(
                                '${event.terdaftar}/${event.kuota}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          LinearProgressIndicator(
                            value: progress,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => _showParticipantsSheet(
                                    context,
                                    event,
                                    participants,
                                  ),
                                  icon: const Icon(Icons.people_outline,
                                      size: 18),
                                  label: const Text('Peserta'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: FilledButton.tonalIcon(
                                  onPressed: () => Get.toNamed(
                                    AppRoutes.eventDetail,
                                    arguments: {
                                      'nama': event.nama,
                                      'deskripsi': event.deskripsi,
                                      'event': event,
                                    },
                                  ),
                                  icon: const Icon(Icons.open_in_new, size: 18),
                                  label: const Text('Detail'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
          ],
        );
      }),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const _MiniMetric({
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withAlpha(22),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}
