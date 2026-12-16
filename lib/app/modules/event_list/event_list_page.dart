import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/widgets/event_banner_image.dart';
import '../../core/widgets/event_poster_card.dart';
import '../../data/models/event_model.dart';
import '../../data/models/user_role.dart';
import '../../routes/app_routes.dart';
import 'event_list_controller.dart';

/// Halaman List Item — Daftar Event Kampus.
/// Menggunakan [EventListBinding] yang terdaftar pada GetPage.
class EventListPage extends GetView<EventListController> {
  const EventListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final role = controller.currentRole;
    if (role == UserRole.pengguna) {
      return _buildDarkCatalogScaffold(context);
    }
    return _buildManagementScaffold(context, role);
  }

  /// Tampilan katalog dark-mode modern khusus Role Pengguna.
  Widget _buildDarkCatalogScaffold(BuildContext context) {
    return Scaffold(
      backgroundColor: DarkCatalogPalette.background,
      appBar: AppBar(
        backgroundColor: DarkCatalogPalette.surface,
        foregroundColor: DarkCatalogPalette.heading,
        title: const Text(
          'Daftar Event Kampus',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Pengaturan',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Get.toNamed(AppRoutes.settings),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final int columns = constraints.maxWidth >= 1040
              ? 3
              : constraints.maxWidth >= 650
                  ? 2
                  : 1;

          return Column(
            children: [
              Material(
                color: DarkCatalogPalette.surface,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1240),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          onChanged: controller.setSearchQuery,
                          style: const TextStyle(
                            color: DarkCatalogPalette.heading,
                          ),
                          decoration: InputDecoration(
                            hintText:
                                'Cari event, penyelenggara, atau lokasi...',
                            hintStyle: const TextStyle(
                              color: DarkCatalogPalette.muted,
                            ),
                            prefixIcon: const Icon(
                              Icons.search,
                              color: DarkCatalogPalette.amber,
                            ),
                            filled: true,
                            fillColor: DarkCatalogPalette.background,
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                color: DarkCatalogPalette.border,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                color: DarkCatalogPalette.amber,
                              ),
                            ),
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 38,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: controller.categories.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              final category = controller.categories[index];
                              return Obx(() {
                                final selected =
                                    controller.selectedCategory.value ==
                                        category;
                                return InkWell(
                                  borderRadius: BorderRadius.circular(20),
                                  onTap: () => controller.setCategory(category),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: selected
                                          ? const LinearGradient(
                                              colors: [
                                                DarkCatalogPalette.amber,
                                                DarkCatalogPalette.amberDark,
                                              ],
                                            )
                                          : null,
                                      color: selected
                                          ? null
                                          : DarkCatalogPalette.surfaceElevated,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: selected
                                            ? DarkCatalogPalette.amber
                                            : DarkCatalogPalette.border,
                                      ),
                                    ),
                                    child: Text(
                                      category,
                                      style: TextStyle(
                                        color: selected
                                            ? DarkCatalogPalette.background
                                            : DarkCatalogPalette.heading,
                                        fontSize: 12,
                                        fontWeight: selected
                                            ? FontWeight.w800
                                            : FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                );
                              });
                            },
                          ),
                        ),
                        Obx(
                          () => SwitchListTile.adaptive(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            activeThumbColor: DarkCatalogPalette.amber,
                            title: const Text(
                              'Tampilkan hanya event gratis',
                              style: TextStyle(
                                color: DarkCatalogPalette.muted,
                                fontSize: 13,
                              ),
                            ),
                            value: controller.onlyFree.value,
                            onChanged: controller.toggleOnlyFree,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
              const Divider(height: 1, color: DarkCatalogPalette.border),
              Expanded(
                child: Obx(() {
                  final events = controller.filteredEvents;
                  if (events.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.event_busy_outlined,
                              size: 56,
                              color: DarkCatalogPalette.muted,
                            ),
                            SizedBox(height: 12),
                            Text(
                              'Tidak ada event yang cocok dengan filter.',
                              style: TextStyle(
                                color: DarkCatalogPalette.heading,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final rows = <Widget>[];
                  for (int i = 0; i < events.length; i += columns) {
                    final rowItems = events.sublist(
                      i,
                      (i + columns) > events.length
                          ? events.length
                          : (i + columns),
                    );
                    rows.add(
                      Padding(
                        padding: const EdgeInsets.only(bottom: 18),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: List.generate(columns, (colIndex) {
                            if (colIndex >= rowItems.length) {
                              return const Expanded(child: SizedBox.shrink());
                            }
                            final event = rowItems[colIndex];
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: colIndex < columns - 1 ? 16 : 0,
                                ),
                                child: EventPosterCard(
                                  event: event,
                                  isRegistered:
                                      controller.isRegistered(event.id),
                                  onDetail: () =>
                                      controller.openEventDetail(event),
                                  onRsvp: () =>
                                      controller.toggleRegistration(event),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    );
                  }

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1240),
                        child: Column(children: rows),
                      ),
                    ),
                  );
                }),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Tampilan manajemen daftar event untuk Role Admin & Penyelenggara.
  Widget _buildManagementScaffold(BuildContext context, UserRole role) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          role == UserRole.admin
              ? 'Kelola Semua Event'
              : 'Daftar Event Kampus',
        ),
        actions: [
          IconButton(
            tooltip: 'Pengaturan',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Get.toNamed(AppRoutes.settings),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed(AppRoutes.createEvent),
        icon: const Icon(Icons.add),
        label: Text(role == UserRole.admin ? 'Tambah Event' : 'Buat Event'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              onChanged: controller.setSearchQuery,
              decoration: InputDecoration(
                hintText: 'Cari event, penyelenggara, atau lokasi...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: colorScheme.primary.withAlpha(18),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          SizedBox(
            height: 46,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: controller.categories.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = controller.categories[index];
                return Obx(() {
                  final selected =
                      controller.selectedCategory.value == category;
                  return ChoiceChip(
                    label: Text(category),
                    selected: selected,
                    onSelected: (_) => controller.setCategory(category),
                  );
                });
              },
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: controller.statusFilters.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final status = controller.statusFilters[index];
                return Obx(() {
                  final selected = controller.selectedStatus.value == status;
                  return FilterChip(
                    label: Text('Status: $status'),
                    selected: selected,
                    onSelected: (_) => controller.setStatusFilter(status),
                  );
                });
              },
            ),
          ),
          Obx(
            () => SwitchListTile.adaptive(
              dense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              title: const Text('Tampilkan hanya event gratis'),
              value: controller.onlyFree.value,
              onChanged: controller.toggleOnlyFree,
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: Obx(() {
              final events = controller.filteredEvents;
              if (events.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.event_busy_outlined,
                          size: 56,
                          color: colorScheme.outline,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Tidak ada event yang cocok dengan filter.',
                          style: Theme.of(context).textTheme.titleMedium,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 84),
                itemCount: events.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final event = events[index];
                  return _EventCard(
                    event: event,
                    isRegistered: controller.isRegistered(event.id),
                    onTap: () => controller.openEventDetail(event),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  final EventModel event;
  final bool isRegistered;
  final VoidCallback onTap;

  const _EventCard({
    required this.event,
    required this.isRegistered,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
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
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      event.kategori,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: event.gratis
                          ? Colors.green.withAlpha(32)
                          : colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      event.harga,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: event.gratis
                            ? Colors.green.shade700
                            : colorScheme.onSecondaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: event.status.color.withAlpha(30),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      event.status.label,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: event.status.color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (isRegistered)
                    Icon(
                      Icons.check_circle,
                      color: Colors.green.shade600,
                      size: 20,
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                event.nama,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                event.deskripsi,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 15,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(event.tanggal, style: theme.textTheme.bodySmall),
                  const SizedBox(width: 16),
                  Icon(
                    Icons.location_on_outlined,
                    size: 15,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      event.lokasi,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
