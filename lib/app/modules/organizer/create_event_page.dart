import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/event_model.dart';
import '../../data/repositories/event_repository.dart';
import '../auth/auth_controller.dart';

/// Halaman khusus Penyelenggara Event untuk mengajukan event baru.
/// Event baru otomatis berstatus [EventStatus.pending] sampai disetujui Admin.
class CreateEventPage extends StatefulWidget {
  const CreateEventPage({super.key});

  @override
  State<CreateEventPage> createState() => _CreateEventPageState();
}

class _CreateEventPageState extends State<CreateEventPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _tanggalController = TextEditingController(text: '15 Jan 2027');
  final _waktuController = TextEditingController(text: '09.00 - 12.00 WIB');
  final _lokasiController = TextEditingController();
  final _kuotaController = TextEditingController(text: '100');
  final _hargaController = TextEditingController(text: 'Rp 20.000');
  final _deskripsiController = TextEditingController();

  String _kategori = 'Seminar';
  bool _gratis = true;

  static const List<String> _categories = [
    'Seminar',
    'Workshop',
    'Lomba',
    'UKM',
    'Sosial',
  ];

  @override
  void dispose() {
    _namaController.dispose();
    _tanggalController.dispose();
    _waktuController.dispose();
    _lokasiController.dispose();
    _kuotaController.dispose();
    _hargaController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final authController = Get.find<AuthController>();
    final repo = Get.find<EventRepository>();
    final kuota = int.tryParse(_kuotaController.text.trim()) ?? 100;

    final newEvent = EventModel(
      id: 'EVT-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
      nama: _namaController.text.trim(),
      deskripsi: _deskripsiController.text.trim(),
      kategori: _kategori,
      tanggal: _tanggalController.text.trim(),
      waktu: _waktuController.text.trim(),
      lokasi: _lokasiController.text.trim(),
      penyelenggara: authController.userName.value.isEmpty
          ? 'Panitia Kampus'
          : authController.userName.value,
      createdByEmail: authController.userEmail.value.isEmpty
          ? 'panitia@kampus.ac.id'
          : authController.userEmail.value,
      kuota: kuota,
      terdaftar: 0,
      gratis: _gratis,
      harga: _gratis ? 'Gratis' : _hargaController.text.trim(),
      status: EventStatus.pending,
    );

    repo.addEvent(newEvent);
    Get.back();
    Get.snackbar(
      'Pengajuan Event Terkirim',
      '"${newEvent.nama}" menunggu verifikasi Admin Kampus.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajukan Event Baru'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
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
                hintText: 'Contoh: Auditorium Gedung A',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Lokasi wajib diisi' : null,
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
              icon: const Icon(Icons.send_rounded),
              label: const Text('Kirim Pengajuan Event'),
            ),
          ],
        ),
      ),
    );
  }
}
