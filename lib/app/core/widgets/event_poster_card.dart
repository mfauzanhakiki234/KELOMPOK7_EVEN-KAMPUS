import 'package:flutter/material.dart';

import '../../data/models/event_model.dart';
import 'event_banner_image.dart';

/// Palet warna EventKampus terinspirasi tampilan Royal Navy, White Card, & Mint Green.
class DarkCatalogPalette {
  DarkCatalogPalette._();

  static const Color background = Color(0xFFF7F9FC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceElevated = Color(0xFFF1F5F9);
  static const Color navyDeep = Color(0xFF0B1437);
  static const Color navyMid = Color(0xFF162C85);
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderStrong = Color(0xFFCBD5E1);
  static const Color amber = Color(0xFF1D39B8); // Royal Blue utama
  static const Color amberDark = Color(0xFF162C85); // Deep Blue
  static const Color mint = Color(0xFF34D399); // Mint highlight
  static const Color heading = Color(0xFF0F172A);
  static const Color muted = Color(0xFF64748B);
  static const Color emerald = Color(0xFF10B981);
}

/// Kartu katalog event bergaya kartu bersih dengan header poster navy/foto.
class EventPosterCard extends StatefulWidget {
  final EventModel event;
  final bool isRegistered;
  final bool showStatusBadge;
  final VoidCallback onDetail;
  final VoidCallback onRsvp;

  const EventPosterCard({
    super.key,
    required this.event,
    required this.isRegistered,
    this.showStatusBadge = false,
    required this.onDetail,
    required this.onRsvp,
  });

  @override
  State<EventPosterCard> createState() => _EventPosterCardState();
}

class _EventPosterCardState extends State<EventPosterCard> {
  bool _isHovered = false;

  IconData _iconForCategory(String category) {
    switch (category) {
      case 'Seminar':
        return Icons.mic_external_on_rounded;
      case 'Workshop':
        return Icons.code_rounded;
      case 'Seni & Budaya':
        return Icons.theater_comedy_rounded;
      case 'Lomba':
        return Icons.emoji_events_rounded;
      case 'Sosial':
        return Icons.volunteer_activism_rounded;
      case 'UKM':
      default:
        return Icons.groups_rounded;
    }
  }

  List<Color> _posterGradientForCategory(String category) {
    switch (category) {
      case 'Seni & Budaya':
        return const [Color(0xFF1E1B4B), Color(0xFF312E81)];
      case 'Workshop':
        return const [Color(0xFF0F172A), Color(0xFF1E3A8A)];
      case 'Lomba':
        return const [Color(0xFF0B1437), Color(0xFF1D39B8)];
      case 'Sosial':
        return const [Color(0xFF064E3B), Color(0xFF0F766E)];
      case 'Seminar':
      default:
        return const [Color(0xFF0B1437), Color(0xFF162C85)];
    }
  }

  Widget _buildPosterHeader(EventModel event) {
    final gradientColors = _posterGradientForCategory(event.kategori);

    return Stack(
      children: [
        if (event.hasBanner)
          EventBannerImage(
            bannerBytes: event.bannerBytes,
            bannerUrl: event.bannerUrl,
            maxHeight: 280,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
          )
        else
          Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: gradientColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(15)),
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -24,
                  bottom: -24,
                  child: Icon(
                    _iconForCategory(event.kategori),
                    size: 145,
                    color: DarkCatalogPalette.mint.withAlpha(32),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 48, 18, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: DarkCatalogPalette.mint.withAlpha(38),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: DarkCatalogPalette.mint.withAlpha(110),
                          ),
                        ),
                        child: Text(
                          event.kategori.toUpperCase(),
                          style: const TextStyle(
                            color: DarkCatalogPalette.mint,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        event.nama,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${event.sisaKuota} kursi tersisa dari ${event.kuota}',
                        style: const TextStyle(
                          color: Color(0xFFCBD5E1),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        if (widget.showStatusBadge)
          Positioned(
            top: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.black.withAlpha(180),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: event.status.color.withAlpha(180)),
              ),
              child: Text(
                event.status.label.toUpperCase(),
                style: TextStyle(
                  color: event.status.color,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          ),
        Positioned(
          top: 12,
          right: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
            decoration: BoxDecoration(
              color: event.gratis
                  ? DarkCatalogPalette.emerald
                  : DarkCatalogPalette.navyDeep.withAlpha(235),
              borderRadius: BorderRadius.circular(20),
              border: event.gratis
                  ? null
                  : Border.all(color: Colors.white.withAlpha(80)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(45),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              event.gratis
                  ? 'TIKET GRATIS'
                  : 'BERBAYAR • ${event.harga.toUpperCase()}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMetaPill({
    required IconData icon,
    required String text,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: DarkCatalogPalette.surfaceElevated,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: DarkCatalogPalette.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: DarkCatalogPalette.amber),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: DarkCatalogPalette.heading,
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: DarkCatalogPalette.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _isHovered
                ? DarkCatalogPalette.amber.withAlpha(150)
                : DarkCatalogPalette.border,
          ),
          boxShadow: _isHovered
              ? [
                  BoxShadow(
                    color: DarkCatalogPalette.amber.withAlpha(24),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withAlpha(14),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: widget.onDetail,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(15)),
              child: _buildPosterHeader(event),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildMetaPill(
                        icon: Icons.location_on_outlined,
                        text: event.lokasi.toUpperCase(),
                      ),
                      _buildMetaPill(
                        icon: Icons.calendar_today_outlined,
                        text: '${event.tanggal} • ${event.waktu}',
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  InkWell(
                    onTap: widget.onDetail,
                    child: Text(
                      event.nama,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: DarkCatalogPalette.heading,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'PENYELENGGARA: ${event.penyelenggara.toUpperCase()}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: DarkCatalogPalette.amber,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.7,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    event.deskripsi,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: DarkCatalogPalette.muted,
                      fontSize: 13,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: DarkCatalogPalette.heading,
                          side: const BorderSide(
                            color: DarkCatalogPalette.borderStrong,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: widget.onDetail,
                        child: const Text(
                          'Detail Event',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: widget.isRegistered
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
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                            onPressed: widget.onRsvp,
                            child: Text(
                              widget.isRegistered
                                  ? 'Terdaftar ✓'
                                  : 'Daftar / RSVP →',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
