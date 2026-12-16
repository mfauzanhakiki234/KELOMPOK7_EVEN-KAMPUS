import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/widgets/event_banner_image.dart';
import '../../core/widgets/event_poster_card.dart';
import '../../data/models/event_model.dart';
import '../../data/models/user_role.dart';
import '../../data/repositories/event_repository.dart';
import '../auth/auth_controller.dart';

/// Halaman Detail Item — menampilkan detail event dan aksi sesuai Role aktif
/// (Admin: verifikasi/hapus, Penyelenggara: pantau peserta, Pengguna: RSVP).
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
    final isUserRole = authController.userRole.value == UserRole.pengguna;

    return Scaffold(
      backgroundColor: isUserRole ? DarkCatalogPalette.background : null,
      appBar: AppBar(
        backgroundColor: isUserRole ? DarkCatalogPalette.surface : null,
        foregroundColor: isUserRole ? DarkCatalogPalette.heading : null,
        title: const Text('Detail Event'),
      ),
      body: Obx(() {
        final event = repo.findById(initialEvent.id) ?? initialEvent;
        final role = authController.userRole.value;
        final registered = repo.isRegistered(event.id);
        final participants = repo.participantsFor(event.id);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (event.hasBanner) ...[
                    EventBannerImage(
                      bannerBytes: event.bannerBytes,
                      bannerUrl: event.bannerUrl,
                      maxHeight: 520,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    const SizedBox(height: 16),
                  ],
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: isUserRole
                          ? const LinearGradient(
                              colors: [
                                DarkCatalogPalette.surface,
                                DarkCatalogPalette.surfaceElevated,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : LinearGradient(
                              colors: [
                                colorScheme.primaryContainer,
                                colorScheme.secondaryContainer,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                      borderRadius: BorderRadius.circular(20),
                      border: isUserRole
                          ? Border.all(
                              color: DarkCatalogPalette.amber.withAlpha(80),
                            )
                          : null,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            _HeaderBadge(
                              text: event.kategori,
                              isDarkUser: isUserRole,
                              highlight: false,
                            ),
                            _HeaderBadge(
                              text: event.gratis
                                  ? 'TIKET GRATIS'
                                  : event.harga,
                              isDarkUser: isUserRole,
                              highlight: true,
                            ),
                            if (role != UserRole.pengguna)
                              _HeaderBadge(
                                text: event.status.label,
                                isDarkUser: false,
                                highlight: false,
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          event.nama,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: isUserRole
                                ? DarkCatalogPalette.heading
                                : colorScheme.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'PENYELENGGARA: ${event.penyelenggara.toUpperCase()}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: isUserRole
                                ? DarkCatalogPalette.amber
                                : colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                            letterSpacing: 0.5,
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
                    isDarkUser: isUserRole,
                  ),
                  _InfoTile(
                    icon: Icons.location_on_outlined,
                    label: 'Lokasi Pelaksanaan',
                    value: event.lokasi,
                    isDarkUser: isUserRole,
                  ),
                  _InfoTile(
                    icon: Icons.groups_outlined,
                    label: 'Kuota Peserta',
                    value:
                        '${event.terdaftar}/${event.kuota} terdaftar (sisa ${event.sisaKuota} kursi)',
                    isDarkUser: isUserRole,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Deskripsi Event',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isUserRole ? DarkCatalogPalette.heading : null,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isUserRole
                          ? DarkCatalogPalette.surface
                          : colorScheme.primary.withAlpha(16),
                      borderRadius: BorderRadius.circular(14),
                      border: isUserRole
                          ? Border.all(color: DarkCatalogPalette.border)
                          : null,
                    ),
                    child: Text(
                      event.deskripsi,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        height: 1.5,
                        color: isUserRole ? DarkCatalogPalette.muted : null,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (role == UserRole.pengguna) ...[
                    SizedBox(
                      width: double.infinity,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: registered
                              ? const LinearGradient(
                                  colors: [
                                    DarkCatalogPalette.emerald,
                                    Color(0xFF059669),
                                  ],
                                )
                              : const LinearGradient(
                                  colors: [
                                    DarkCatalogPalette.amber,
                                    DarkCatalogPalette.amberDark,
                                  ],
                                ),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            foregroundColor: DarkCatalogPalette.background,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: () {
                            final label =
                                authController.userName.value.isNotEmpty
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
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                    ),
                  ] else if (role == UserRole.admin) ...[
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
                              repo.updateStatus(
                                  event.id, EventStatus.approved);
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
                              repo.updateStatus(
                                  event.id, EventStatus.rejected);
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
                  ] else ...[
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
                  ],
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: isUserRole
                          ? OutlinedButton.styleFrom(
                              foregroundColor: DarkCatalogPalette.heading,
                              side: const BorderSide(
                                color: DarkCatalogPalette.borderStrong,
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            )
                          : null,
                      onPressed: () => Get.back(),
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Kembali'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _HeaderBadge extends StatelessWidget {
  final String text;
  final bool isDarkUser;
  final bool highlight;

  const _HeaderBadge({
    required this.text,
    required this.isDarkUser,
    required this.highlight,
  });

  @override
  Widget build(BuildContext context) {
    if (!isDarkUser) {
      return Chip(
        label: Text(text),
        visualDensity: VisualDensity.compact,
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        gradient: highlight
            ? const LinearGradient(
                colors: [
                  DarkCatalogPalette.amber,
                  DarkCatalogPalette.amberDark,
                ],
              )
            : null,
        color: highlight ? null : DarkCatalogPalette.surfaceElevated,
        borderRadius: BorderRadius.circular(20),
        border: highlight
            ? null
            : Border.all(color: DarkCatalogPalette.borderStrong),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: highlight
              ? DarkCatalogPalette.background
              : DarkCatalogPalette.heading,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isDarkUser;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    this.isDarkUser = false,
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
              color: isDarkUser
                  ? DarkCatalogPalette.surfaceElevated
                  : colorScheme.primary.withAlpha(24),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: isDarkUser
                  ? DarkCatalogPalette.amber
                  : colorScheme.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: isDarkUser
                        ? DarkCatalogPalette.muted
                        : colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isDarkUser ? DarkCatalogPalette.heading : null,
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
