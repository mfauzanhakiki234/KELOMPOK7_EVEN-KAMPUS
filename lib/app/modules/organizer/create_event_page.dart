import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/services/device_feature_service.dart';
import '../../core/widgets/event_banner_image.dart';
import '../../data/models/event_model.dart';
import '../../data/models/user_role.dart';
import '../../data/repositories/event_repository.dart';
import '../auth/auth_controller.dart';

enum _BannerSource { linkGoogle, fileLokal }

/// Halaman Tambah / Ajukan Event untuk Role Admin maupun Penyelenggara Event.
/// Terintegrasi dengan fitur device Pertemuan 12: Kamera/Galeri (permission_handler)
/// serta Lokasi GPS & Reverse Geocoding (geolocator + geocoding).
class CreateEventPage extends StatefulWidget {
  const CreateEventPage({super.key});

  @override
  State<CreateEventPage> createState() => _CreateEventPageState();
}

class _CreateEventPageState extends State<CreateEventPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _penyelenggaraController = TextEditingController();
  final _tanggalController = TextEditingController(text: '15 Jan 2027');
  final _waktuController = TextEditingController(text: '09.00 - 12.00 WIB');
  final _lokasiController = TextEditingController();
  final _kuotaController = TextEditingController(text: '100');
  final _hargaController = TextEditingController(text: 'Rp 20.000');
  final _deskripsiController = TextEditingController();
  final _bannerUrlController = TextEditingController();

  String _kategori = 'Seminar';
  bool _gratis = true;
  bool _publishDirectly = true;
  bool _isFetchingLocation = false;
  double? _latitude;
  double? _longitude;

  _BannerSource _bannerSource = _BannerSource.linkGoogle;
  String? _appliedBannerUrl;
  Uint8List? _bannerBytes;
  String? _pickedFileName;

  static const List<String> _categories = [
    'Seminar',
    'Workshop',
    'Seni & Budaya',
    'Lomba',
    'UKM',
    'Sosial',
  ];

  AuthController get _authController => Get.find<AuthController>();
  bool get _isAdmin => _authController.userRole.value == UserRole.admin;

  @override
  void initState() {
    super.initState();
    _penyelenggaraController.text = _authController.userName.value.isEmpty
        ? (_isAdmin ? 'Kemahasiswaan Kampus' : 'Panitia Kampus')
        : _authController.userName.value;
  }

  @override
  void dispose() {
    _namaController.dispose();
    _penyelenggaraController.dispose();
    _tanggalController.dispose();
    _waktuController.dispose();
    _lokasiController.dispose();
    _kuotaController.dispose();
    _hargaController.dispose();
    _deskripsiController.dispose();
    _bannerUrlController.dispose();
    super.dispose();
  }

  Future<void> _pickLocalImage(ImageSource source) async {
    final result = await DeviceFeatureService.pickPhoto(source: source);
    if (result == null || !mounted) return;
    setState(() {
      _bannerBytes = result.bytes;
      _pickedFileName = result.fileName;
      _appliedBannerUrl = null;
    });
  }

  Future<void> _fillCurrentGpsLocation() async {
    setState(() => _isFetchingLocation = true);
    try {
      final result =
          await DeviceFeatureService.getCurrentLocationWithAddress();
      if (result == null || !mounted) return;
      setState(() {
        _latitude = result.latitude;
        _longitude = result.longitude;
        _lokasiController.text = result.address;
      });
      Get.snackbar(
        'Lokasi GPS Didapatkan',
        result.address,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      if (mounted) {
        setState(() => _isFetchingLocation = false);
      }
    }
  }

  void _applyBannerUrl() {
    final raw = _bannerUrlController.text.trim();
    if (raw.isEmpty) {
      setState(() {
        _appliedBannerUrl = null;
      });
      return;
    }
    final uri = Uri.tryParse(raw);
    if (uri == null || !(uri.isScheme('http') || uri.isScheme('https'))) {
      Get.snackbar(
        'Link Tidak Valid',
        'Masukkan URL gambar yang diawali http:// atau https://',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    setState(() {
      _appliedBannerUrl = raw;
      _bannerBytes = null;
      _pickedFileName = null;
    });
  }

  void _clearBanner() {
    setState(() {
      _bannerBytes = null;
      _pickedFileName = null;
      _appliedBannerUrl = null;
      _bannerUrlController.clear();
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    String? finalUrl = _appliedBannerUrl;
    if (_bannerBytes == null &&
        _bannerSource == _BannerSource.linkGoogle &&
        _bannerUrlController.text.trim().isNotEmpty) {
      finalUrl = _bannerUrlController.text.trim();
    }

    final repo = Get.find<EventRepository>();
    final kuota = int.tryParse(_kuotaController.text.trim()) ?? 100;
    final status = (_isAdmin && _publishDirectly)
        ? EventStatus.approved
        : EventStatus.pending;

    final newEvent = EventModel(
      id: 'EVT-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
      nama: _namaController.text.trim(),
      deskripsi: _deskripsiController.text.trim(),
      kategori: _kategori,
      tanggal: _tanggalController.text.trim(),
      waktu: _waktuController.text.trim(),
      lokasi: _lokasiController.text.trim(),
      latitude: _latitude,
      longitude: _longitude,
      penyelenggara: _penyelenggaraController.text.trim(),
      createdByEmail: _authController.userEmail.value.isEmpty
          ? 'panitia@kampus.ac.id'
          : _authController.userEmail.value,
      kuota: kuota,
      terdaftar: 0,
      gratis: _gratis,
      harga: _gratis ? 'Gratis' : _hargaController.text.trim(),
      status: status,
      bannerUrl: finalUrl,
      bannerBytes: _bannerBytes,
    );

    repo.addEvent(newEvent);
    Get.back();
    Get.snackbar(
      status == EventStatus.approved
          ? 'Event Dipublikasikan'
          : 'Pengajuan Event Terkirim',
      status == EventStatus.approved
          ? '"${newEvent.nama}" langsung tampil untuk Pengguna.'
          : '"${newEvent.nama}" menunggu verifikasi Admin Kampus.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasAnyBanner =
        _bannerBytes != null || (_appliedBannerUrl?.isNotEmpty ?? false);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isAdmin ? 'Tambah Event Baru' : 'Ajukan Event Baru'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Banner Event (Opsional)',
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
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    EventBannerImage(
                      bannerBytes: _bannerBytes,
                      bannerUrl: _appliedBannerUrl,
                      maxHeight: 340,
                      placeholderHeight: 165,
                      showPlaceholder: true,
                    ),
                    if (_pickedFileName != null || hasAnyBanner) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            _bannerBytes != null
                                ? Icons.insert_drive_file_outlined
                                : Icons.link,
                            size: 16,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _bannerBytes != null
                                  ? 'File lokal: ${_pickedFileName ?? 'gambar'}'
                                  : 'Sumber URL: $_appliedBannerUrl',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _clearBanner,
                            icon: const Icon(Icons.close, size: 16),
                            label: const Text('Hapus'),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ChoiceChip(
                          avatar: const Icon(Icons.link, size: 16),
                          label: const Text('Link Google / URL'),
                          selected: _bannerSource == _BannerSource.linkGoogle,
                          onSelected: (_) {
                            setState(() {
                              _bannerSource = _BannerSource.linkGoogle;
                            });
                          },
                        ),
                        ChoiceChip(
                          avatar: const Icon(Icons.folder_open, size: 16),
                          label: const Text('File Lokal / Kamera'),
                          selected: _bannerSource == _BannerSource.fileLokal,
                          onSelected: (_) {
                            setState(() {
                              _bannerSource = _BannerSource.fileLokal;
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (_bannerSource == _BannerSource.linkGoogle) ...[
                      TextFormField(
                        controller: _bannerUrlController,
                        keyboardType: TextInputType.url,
                        decoration: InputDecoration(
                          labelText: 'Link Foto Banner (Google / URL)',
                          hintText: 'https://... atau link share Google Drive',
                          prefixIcon: const Icon(Icons.public),
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            tooltip: 'Pratinjau Link',
                            icon: const Icon(Icons.preview_rounded),
                            onPressed: _applyBannerUrl,
                          ),
                        ),
                        validator: (v) {
                          final trimmed = v?.trim() ?? '';
                          if (trimmed.isEmpty) return null;
                          final uri = Uri.tryParse(trimmed);
                          if (uri == null ||
                              !(uri.isScheme('http') ||
                                  uri.isScheme('https'))) {
                            return 'URL harus diawali http:// atau https://';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Mendukung link gambar langsung maupun link share Google Drive (akses publik).',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton.tonal(
                            onPressed: _applyBannerUrl,
                            child: const Text('Pratinjau'),
                          ),
                        ],
                      ),
                    ] else ...[
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          FilledButton.tonalIcon(
                            onPressed: () =>
                                _pickLocalImage(ImageSource.gallery),
                            icon: const Icon(Icons.photo_library_outlined),
                            label: const Text('Pilih File / Galeri'),
                          ),
                          if (!kIsWeb)
                            OutlinedButton.icon(
                              onPressed: () =>
                                  _pickLocalImage(ImageSource.camera),
                              icon: const Icon(Icons.camera_alt_outlined),
                              label: const Text('Kamera'),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Informasi Event',
              style: theme.textTheme.titleSmall?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _namaController,
              decoration: const InputDecoration(
                labelText: 'Nama Event',
                hintText: 'Contoh: Seminar Teknologi Cloud Kampus',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().length < 4) ? 'Minimal 4 karakter' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _penyelenggaraController,
              decoration: const InputDecoration(
                labelText: 'Nama Penyelenggara / Organisasi',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _kategori,
              decoration: const InputDecoration(
                labelText: 'Kategori',
                border: OutlineInputBorder(),
              ),
              items: _categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _kategori = v);
              },
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _tanggalController,
                    decoration: const InputDecoration(
                      labelText: 'Tanggal',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _waktuController,
                    decoration: const InputDecoration(
                      labelText: 'Waktu',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _lokasiController,
              decoration: const InputDecoration(
                labelText: 'Lokasi Pelaksanaan',
                hintText: 'Contoh: Auditorium Gedung A atau isi via GPS',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Lokasi wajib diisi' : null,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed:
                      _isFetchingLocation ? null : _fillCurrentGpsLocation,
                  icon: _isFetchingLocation
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location_rounded, size: 18),
                  label: Text(
                    _isFetchingLocation
                        ? 'Mengambil GPS...'
                        : 'Ambil Lokasi Sekarang (GPS)',
                  ),
                ),
                if (_latitude != null && _longitude != null)
                  Chip(
                    avatar: const Icon(Icons.pin_drop_outlined, size: 16),
                    label: Text(
                      '${_latitude!.toStringAsFixed(4)}, ${_longitude!.toStringAsFixed(4)}',
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _kuotaController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Kuota Peserta',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                final numVal = int.tryParse(v ?? '');
                if (numVal == null || numVal <= 0) {
                  return 'Masukkan angka kuota yang valid';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Event Gratis'),
              value: _gratis,
              onChanged: (val) => setState(() => _gratis = val),
            ),
            if (!_gratis) ...[
              TextFormField(
                controller: _hargaController,
                decoration: const InputDecoration(
                  labelText: 'Biaya Pendaftaran',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 14),
            ],
            if (_isAdmin)
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('Langsung Setujui & Publikasikan'),
                subtitle: const Text(
                  'Event langsung tampil di halaman Pengguna tanpa antre verifikasi',
                ),
                value: _publishDirectly,
                onChanged: (val) => setState(() => _publishDirectly = val),
              ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _deskripsiController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Deskripsi Event',
                hintText: 'Jelaskan agenda, pembicara, dan benefit peserta...',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().length < 10)
                  ? 'Deskripsi minimal 10 karakter'
                  : null,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _submit,
              icon: Icon(_isAdmin ? Icons.publish_rounded : Icons.send_rounded),
              label: Text(
                _isAdmin ? 'Publikasikan Event' : 'Kirim Pengajuan Event',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
