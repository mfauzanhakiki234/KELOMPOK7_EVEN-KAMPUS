import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/event_model.dart';
import '../../data/models/user_role.dart';
import '../../data/repositories/event_repository.dart';
import '../auth/auth_controller.dart';

/// Halaman Detail Item — menampilkan detail event dan aksi sesuai Role aktif
/// (Admin: verifikasi/hapus, Penyelenggara: pantau peserta/hapus, Pengguna: RSVP).
class EventDetailPage extends StatelessWidget {
  const EventDetailPage({super.key});

  EventModel _resolveEventFromArguments(dynamic args) {
    if (args is EventModel) {
      return args;
    }
    if (args is Map<String, dynamic>) {
      final attached = args['event'];
      if (attached is EventModel) {
        return attached;
      }
      return EventModel(
        id: args['id']?.toString() ?? 'EVT-CUSTOM',
        nama: args['nama']?.toString() ?? 'Detail Event Kampus',
        deskripsi: args['deskripsi']?.toString() ??
            'Tidak ada deskripsi event yang dikirim.',
        kategori: args['kategori']?.toString() ?? 'Umum',
        tanggal: args['tanggal']?.toString() ?? '-',
        waktu: args['waktu']?.toString() ?? '-',
        lokasi: args['lokasi']?.toString() ?? '-',
        penyelenggara: args['penyelenggara']?.toString() ?? 'Panitia Kampus',
        kuota: (args['kuota'] as num?)?.toInt() ?? 100,
        terdaftar: (args['terdaftar'] as num?)?.toInt() ?? 0,
        gratis: args['gratis'] as bool? ?? true,
        harga: args['harga']?.toString() ?? 'Gratis',
      );
    }
    return const EventModel(
      id: 'EVT-DEFAULT',
      nama: 'Detail Event Kampus',
      deskripsi: 'Data event tidak ditemukan pada arguments navigasi.',
      kategori: 'Informasi',
      tanggal: '-',
      waktu: '-',
      lokasi: '-',
      penyelenggara: '-',
      kuota: 0,
      terdaftar: 0,
      gratis: true,
      harga: 'Gratis',
    );
  }

  @override
  Widget build(BuildContext context) {
    final initialEvent = _resolveEventFromArguments(Get.arguments);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final repo = Get.find<EventRepository>();
    final authController = Get.find<AuthController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Event'),
      ),
      body: Obx(() {
        final event = repo.findById(initialEvent.id) ?? initialEvent;
        final role = authController.userRole.value;
        final registered = repo.isRegistered(event.id);
        final participants = repo.participantsFor(event.id);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      colorScheme.primaryContainer,
                      colorScheme.secondaryContainer,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        Chip(
                          label: Text(event.kategori),
                          visualDensity: VisualDensity.compact,
                        ),
                        Chip(
                          label: Text(event.harga),
                          visualDensity: VisualDensity.compact,
                        ),
                        if (role != UserRole.pengguna)
                          Chip(
                            label: Text(event.status.label),
                            visualDensity: VisualDensity.compact,
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      event.nama,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Diselenggarakan oleh ${event.penyelenggara}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _InfoTile(
                icon: Icons.calendar_month_outlined,
                label: 'Tanggal & Waktu',
                value: '${event.tanggal} • ${event.waktu}',
              ),
              _InfoTile(
                icon: Icons.location_on_outlined,
                label: 'Lokasi Pelaksanaan',
                value: event.lokasi,
              ),
              _InfoTile(
                icon: Icons.groups_outlined,
                label: 'Kuota Peserta',
                value:
                    '${event.terdaftar}/${event.kuota} terdaftar (sisa ${event.sisaKuota} kursi)',
              ),
              const SizedBox(height: 16),
              Text(
                'Deskripsi Event',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withAlpha(16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  event.deskripsi,
                  style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                ),
              ),
              const SizedBox(height: 20),
              if (role == UserRole.admin) ...[
                Text(
                  'Aksi Verifikasi Admin',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.green.shade700,
                        ),
                        onPressed: () {
                          repo.updateStatus(event.id, EventStatus.approved);
                          Get.snackbar(
                            'Disetujui',
                            '"${event.nama}" disetujui.',
                            snackPosition: SnackPosition.BOTTOM,
                          );
                        },
                        icon: const Icon(Icons.check_circle_outline),
                        label: const Text('Setujui'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          repo.updateStatus(event.id, EventStatus.rejected);
                          Get.snackbar(
                            'Ditolak',
                            '"${event.nama}" ditolak.',
                            snackPosition: SnackPosition.BOTTOM,
                          );
                        },
                        icon: const Icon(Icons.cancel_outlined),
                        label: const Text('Tolak'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: colorScheme.error,
                    ),
                    onPressed: () {
                      repo.deleteEvent(event.id);
                      Get.back();
                      Get.snackbar(
                        'Event Dihapus',
                        '"${event.nama}" dihapus oleh Admin.',
                        snackPosition: SnackPosition.BOTTOM,
                      );
                    },
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Hapus Event dari Sistem'),
                  ),
                ),
              ] else if (role == UserRole.penyelenggara) ...[
                Text(
                  'Daftar Pendaftar (${participants.length} tercatat)',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                if (participants.isEmpty)
                  const Text('Belum ada peserta terdaftar.')
                else
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: colorScheme.outlineVariant),
                    ),
                    child: Column(
                      children: participants
                          .map(
                            (p) => ListTile(
                              dense: true,
                              leading: const Icon(Icons.person_outline),
                              title: Text(p),
                            ),
                          )
                          .toList(),
                    ),
                  ),
              ] else ...[
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      final label = authController.userName.value.isNotEmpty
                          ? authController.userName.value
                          : authController.userEmail.value;
                      repo.toggleRegistration(event, label);
                    },
                    icon: Icon(
                      registered
                          ? Icons.check_circle_outline
                          : Icons.how_to_reg_outlined,
                    ),
                    label: Text(
                      registered
                          ? 'Terdaftar (Tap untuk Batalkan RSVP)'
                          : 'Daftar / RSVP Event Ini',
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => Get.back(),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Kembali'),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: colorScheme.primary.withAlpha(24),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: colorScheme.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
