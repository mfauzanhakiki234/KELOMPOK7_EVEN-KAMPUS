import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../core/services/storage_service.dart';
import '../../core/widgets/event_poster_card.dart';
import '../../data/models/event_model.dart';
import '../../data/repositories/event_repository.dart';
import '../../routes/app_routes.dart';
import '../auth/auth_controller.dart';

/// Halaman Khusus Role 3: PENGGUNA / MAHASISWA.
/// Menggunakan palet Royal Navy, White Card, Mint Green, dan font Plus Jakarta Sans,
/// dilengkapi Shake-to-Refresh (sensors_plus), filter katalog, RSVP, dan navigasi GetX.
class UserHomePage extends StatefulWidget {
  const UserHomePage({super.key});

  @override
  State<UserHomePage> createState() => _UserHomePageState();
}

class _UserHomePageState extends State<UserHomePage> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _rsvpSectionKey = GlobalKey();
  final GlobalKey _catalogSectionKey = GlobalKey();
  final TextEditingController _searchController = TextEditingController();

  StreamSubscription<AccelerometerEvent>? _accelSubscription;
  DateTime? _lastShakeTime;

  String _selectedCategory = 'Semua Event';
  String _searchQuery = '';
  bool _onlyFree = false;
  int _activeNavIndex = 0;

  static const List<String> _categories = [
    'Semua Event',
    'Seminar',
    'Workshop',
    'Seni & Budaya',
    'Lomba',
    'UKM',
    'Sosial',
  ];

  @override
  void initState() {
    super.initState();
    _onlyFree = StorageService.onlyFreeEvents;
    _startAccelerometerListener();
  }

  void _startAccelerometerListener() {
    if (kIsWeb) return;
    try {
      _accelSubscription = accelerometerEventStream().listen(
        (event) {
          if (event.x.abs() > 16 || event.y.abs() > 16) {
            final now = DateTime.now();
            if (_lastShakeTime == null ||
                now.difference(_lastShakeTime!) > const Duration(seconds: 2)) {
              _lastShakeTime = now;
              if (!mounted) return;
              Get.find<EventRepository>().events.refresh();
              Get.snackbar(
                'Daftar Event Diperbarui',
                'Shake-to-Refresh mendeteksi guncangan perangkat.',
                snackPosition: SnackPosition.BOTTOM,
              );
            }
          }
        },
        onError: (_) {
          // Abaikan jika perangkat/emulator tidak mendukung sensor accelerometer.
        },
        cancelOnError: true,
      );
    } catch (_) {
      // Aman di lingkungan test atau platform tanpa sensor.
    }
  }

  @override
  void dispose() {
    _accelSubscription?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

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

  void _scrollToSection(GlobalKey key, int navIndex) {
    setState(() => _activeNavIndex = navIndex);
    final targetContext = key.currentContext;
    if (targetContext != null) {
      Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _openDetail(EventModel event) {
    Get.toNamed(
      AppRoutes.eventDetail,
      arguments: {
        'nama': event.nama,
        'deskripsi': event.deskripsi,
        'event': event,
      },
    );
  }

  List<EventModel> _filterEvents(List<EventModel> source) {
    final q = _searchQuery.trim().toLowerCase();
    return source.where((event) {
      final matchCategory = _selectedCategory == 'Semua Event' ||
          event.kategori == _selectedCategory;
      final matchFree = !_onlyFree || event.gratis;
      final matchQuery = q.isEmpty ||
          event.nama.toLowerCase().contains(q) ||
          event.penyelenggara.toLowerCase().contains(q) ||
          event.lokasi.toLowerCase().contains(q);
      return matchCategory && matchFree && matchQuery;
    }).toList();
  }

  Widget _buildTopNavbar(
    AuthController authController,
    bool isWide,
  ) {
    final userName = authController.userName.value.isEmpty
        ? 'Mahasiswa'
        : authController.userName.value;

    final logoWidget = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: DarkCatalogPalette.mint,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.school_rounded,
            color: DarkCatalogPalette.navyDeep,
            size: 20,
          ),
        ),
        const SizedBox(width: 10),
        const Text(
          'EventKampus',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );

    final navTabs = Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        _NavTabPill(
          label: 'Beranda',
          active: _activeNavIndex == 0,
          onTap: () {
            setState(() => _activeNavIndex = 0);
            _scrollController.animateTo(
              0,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          },
        ),
        _NavTabPill(
          label: 'Jelajahi Event',
          active: _activeNavIndex == 1,
          onTap: () => _scrollToSection(_catalogSectionKey, 1),
        ),
        _NavTabPill(
          label: 'Tiket / RSVP Saya',
          active: _activeNavIndex == 2,
          onTap: () => _scrollToSection(_rsvpSectionKey, 2),
        ),
        _NavTabPill(
          label: 'Daftar Event',
          active: false,
          onTap: () => Get.toNamed(AppRoutes.events),
        ),
      ],
    );

    final rightActions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isWide)
          Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(22),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withAlpha(45)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircleAvatar(
                  radius: 10,
                  backgroundColor: DarkCatalogPalette.mint,
                  child: Icon(
                    Icons.person,
                    size: 13,
                    color: DarkCatalogPalette.navyDeep,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$userName • Mahasiswa',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        IconButton(
          tooltip: 'Pengaturan',
          icon: const Icon(
            Icons.settings_outlined,
            color: Colors.white,
          ),
          onPressed: () => Get.toNamed(AppRoutes.settings),
        ),
        IconButton(
          tooltip: 'Keluar',
          icon: const Icon(
            Icons.logout_rounded,
            color: Color(0xFFCBD5E1),
          ),
          onPressed: () => _confirmLogout(authController),
        ),
      ],
    );

    return Container(
      decoration: BoxDecoration(
        color: DarkCatalogPalette.navyDeep,
        border: Border(
          bottom: BorderSide(color: Colors.white.withAlpha(24)),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: isWide
              ? Row(
                  children: [
                    logoWidget,
                    const SizedBox(width: 24),
                    Expanded(child: navTabs),
                    rightActions,
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [logoWidget, rightActions],
                    ),
                    const SizedBox(height: 10),
                    navTabs,
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildHeroSection(AuthController authController) {
    final userName = authController.userName.value.isEmpty
        ? 'Mahasiswa'
        : authController.userName.value;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [DarkCatalogPalette.navyDeep, DarkCatalogPalette.navyMid],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: DarkCatalogPalette.mint.withAlpha(35),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: DarkCatalogPalette.mint.withAlpha(110),
                  ),
                ),
                child: const Text(
                  'ROLE: PENGGUNA / MAHASISWA',
                  style: TextStyle(
                    color: DarkCatalogPalette.mint,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              Text(
                authController.userEmail.value,
                style: const TextStyle(
                  color: Color(0xFFCBD5E1),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Halo, $userName 👋',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Temukan seminar, workshop, lomba, dan kegiatan UKM terverifikasi di kampus.',
            style: TextStyle(
              color: Color(0xFFE2E8F0),
              fontSize: 14,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _searchQuery = value),
            style: const TextStyle(color: DarkCatalogPalette.heading),
            decoration: InputDecoration(
              hintText: 'Cari event, penyelenggara, atau lokasi...',
              hintStyle: const TextStyle(color: DarkCatalogPalette.muted),
              prefixIcon: const Icon(
                Icons.search,
                color: DarkCatalogPalette.amber,
              ),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(
                        Icons.close,
                        color: DarkCatalogPalette.muted,
                      ),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              filled: true,
              fillColor: Colors.white,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: DarkCatalogPalette.mint,
                  width: 2,
                ),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ..._categories.map((category) {
                final selected = _selectedCategory == category;
                return InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => setState(() => _selectedCategory = category),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? DarkCatalogPalette.mint
                          : Colors.white.withAlpha(22),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selected
                            ? DarkCatalogPalette.mint
                            : Colors.white.withAlpha(45),
                      ),
                    ),
                    child: Text(
                      category,
                      style: TextStyle(
                        color: selected
                            ? DarkCatalogPalette.navyDeep
                            : Colors.white,
                        fontSize: 12.5,
                        fontWeight:
                            selected ? FontWeight.w800 : FontWeight.w500,
                      ),
                    ),
                  ),
                );
              }),
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => setState(() => _onlyFree = !_onlyFree),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: _onlyFree
                        ? DarkCatalogPalette.emerald
                        : Colors.white.withAlpha(22),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _onlyFree
                          ? DarkCatalogPalette.emerald
                          : Colors.white.withAlpha(45),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _onlyFree
                            ? Icons.check_circle
                            : Icons.confirmation_num_outlined,
                        size: 14,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Tiket Gratis',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                          fontWeight:
                              _onlyFree ? FontWeight.w800 : FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMyRsvpSection(
    EventRepository repo,
    List<EventModel> myEvents,
  ) {
    return Container(
      key: _rsvpSectionKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.confirmation_num_rounded,
                color: DarkCatalogPalette.amber,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Event yang Saya Ikuti (${myEvents.length})',
                style: const TextStyle(
                  color: DarkCatalogPalette.heading,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (myEvents.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: DarkCatalogPalette.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: DarkCatalogPalette.border),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: DarkCatalogPalette.amber.withAlpha(22),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: DarkCatalogPalette.amber.withAlpha(70),
                      ),
                    ),
                    child: const Icon(
                      Icons.confirmation_num_outlined,
                      color: DarkCatalogPalette.amber,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Belum ada event yang didaftari',
                          style: TextStyle(
                            color: DarkCatalogPalette.heading,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Temukan kegiatan menarik pada katalog event di bawah lalu klik Daftar / RSVP untuk menyimpan tiketmu.',
                          style: TextStyle(
                            color: DarkCatalogPalette.muted,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  TextButton(
                    onPressed: () => _scrollToSection(_catalogSectionKey, 1),
                    child: const Text(
                      'Jelajahi →',
                      style: TextStyle(
                        color: DarkCatalogPalette.amber,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            SizedBox(
              height: 144,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: myEvents.length,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final event = myEvents[index];

                  return SizedBox(
                    width: 300,
                    child: InkWell(
                      onTap: () => _openDetail(event),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: DarkCatalogPalette.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: DarkCatalogPalette.emerald.withAlpha(130),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: DarkCatalogPalette.emerald
                                        .withAlpha(30),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Text(
                                    'TERDAFTAR ✓',
                                    style: TextStyle(
                                      color: DarkCatalogPalette.emerald,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  event.tanggal,
                                  style: const TextStyle(
                                    color: DarkCatalogPalette.muted,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              event.nama,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: DarkCatalogPalette.heading,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Row(
                              children: [
                                const Icon(
                                  Icons.schedule,
                                  size: 13,
                                  color: DarkCatalogPalette.amber,
                                ),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    '${event.waktu} • ${event.lokasi}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: DarkCatalogPalette.amber,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const Icon(
                                  Icons.chevron_right,
                                  color: DarkCatalogPalette.muted,
                                  size: 18,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCatalogGrid(
    AuthController authController,
    EventRepository repo,
    List<EventModel> events,
    double maxWidth,
  ) {
    final int columns = maxWidth >= 1040
        ? 3
        : maxWidth >= 650
            ? 2
            : 1;

    final participantLabel = authController.userName.value.isNotEmpty
        ? authController.userName.value
        : authController.userEmail.value;

    final rows = <Widget>[];
    for (int i = 0; i < events.length; i += columns) {
      final rowItems = events.sublist(
        i,
        (i + columns) > events.length ? events.length : (i + columns),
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
                    isRegistered: repo.isRegistered(event.id),
                    onDetail: () => _openDetail(event),
                    onRsvp: () {
                      repo.toggleRegistration(event, participantLabel);
                    },
                  ),
                ),
              );
            }),
          ),
        ),
      );
    }

    return Container(
      key: _catalogSectionKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.local_activity_rounded,
                    color: DarkCatalogPalette.amber,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Katalog Event Kampus',
                    style: TextStyle(
                      color: DarkCatalogPalette.heading,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: DarkCatalogPalette.surfaceElevated,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: DarkCatalogPalette.border),
                    ),
                    child: Text(
                      '${events.length} Event',
                      style: const TextStyle(
                        color: DarkCatalogPalette.amber,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              TextButton.icon(
                onPressed: () => Get.toNamed(AppRoutes.events),
                icon: const Icon(
                  Icons.open_in_new_rounded,
                  size: 16,
                  color: DarkCatalogPalette.amber,
                ),
                label: const Text(
                  'Buka Daftar Event',
                  style: TextStyle(
                    color: DarkCatalogPalette.amber,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (events.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: DarkCatalogPalette.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: DarkCatalogPalette.border),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.event_busy_outlined,
                    size: 46,
                    color: DarkCatalogPalette.muted,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Tidak ada event yang sesuai dengan filter pencarian.',
                    style: TextStyle(
                      color: DarkCatalogPalette.heading,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            ...rows,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final repo = Get.find<EventRepository>();

    return Scaffold(
      backgroundColor: DarkCatalogPalette.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 820;

            return Obx(() {
              final approvedEvents = repo.approvedEvents;
              final filteredEvents = _filterEvents(approvedEvents);
              final myEvents = repo.myRegisteredEvents;

              return Column(
                children: [
                  _buildTopNavbar(authController, isWide),
                  Expanded(
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 20,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1240),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildHeroSection(authController),
                              const SizedBox(height: 24),
                              _buildMyRsvpSection(repo, myEvents),
                              const SizedBox(height: 26),
                              _buildCatalogGrid(
                                authController,
                                repo,
                                filteredEvents,
                                constraints.maxWidth,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            });
          },
        ),
      ),
    );
  }
}

class _NavTabPill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavTabPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active
              ? DarkCatalogPalette.mint.withAlpha(38)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: active
                ? DarkCatalogPalette.mint.withAlpha(140)
                : Colors.transparent,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? DarkCatalogPalette.mint : Colors.white70,
            fontSize: 12.5,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
