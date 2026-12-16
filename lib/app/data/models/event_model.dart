import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Status persetujuan event oleh Admin Kampus.
enum EventStatus {
  approved,
  pending,
  rejected;

  String get label {
    switch (this) {
      case EventStatus.approved:
        return 'Disetujui';
      case EventStatus.pending:
        return 'Menunggu Verifikasi';
      case EventStatus.rejected:
        return 'Ditolak';
    }
  }

  Color get color {
    switch (this) {
      case EventStatus.approved:
        return Colors.green;
      case EventStatus.pending:
        return Colors.orange;
      case EventStatus.rejected:
        return Colors.red;
    }
  }

  static EventStatus fromKey(String? value) {
    switch (value?.toLowerCase()) {
      case 'pending':
        return EventStatus.pending;
      case 'rejected':
        return EventStatus.rejected;
      case 'approved':
      default:
        return EventStatus.approved;
    }
  }
}

/// Model data untuk setiap item Event Kampus.
/// Mendukung status persetujuan (Admin), kepemilikan (Penyelenggara),
/// banner foto (URL Google/Web maupun file lokal), jadwal sesi, dan RSVP (Pengguna).
class EventModel {
  final String id;
  final String nama;
  final String deskripsi;
  final String kategori;
  final String tanggal;
  final String waktu;
  final String lokasi;
  final double? latitude;
  final double? longitude;
  final String penyelenggara;
  final String createdByEmail;
  final int kuota;
  final int terdaftar;
  final bool gratis;
  final String harga;
  final EventStatus status;
  final String? bannerUrl;
  final Uint8List? bannerBytes;

  const EventModel({
    required this.id,
    required this.nama,
    required this.deskripsi,
    required this.kategori,
    required this.tanggal,
    required this.waktu,
    required this.lokasi,
    this.latitude,
    this.longitude,
    required this.penyelenggara,
    this.createdByEmail = 'panitia@kampus.ac.id',
    required this.kuota,
    required this.terdaftar,
    required this.gratis,
    required this.harga,
    this.status = EventStatus.approved,
    this.bannerUrl,
    this.bannerBytes,
  });

  int get sisaKuota => (kuota - terdaftar).clamp(0, kuota);

  bool get hasBanner =>
      bannerBytes != null ||
      (bannerUrl != null && bannerUrl!.trim().isNotEmpty);

  EventModel copyWith({
    String? id,
    String? nama,
    String? deskripsi,
    String? kategori,
    String? tanggal,
    String? waktu,
    String? lokasi,
    double? latitude,
    double? longitude,
    String? penyelenggara,
    String? createdByEmail,
    int? kuota,
    int? terdaftar,
    bool? gratis,
    String? harga,
    EventStatus? status,
    String? bannerUrl,
    Uint8List? bannerBytes,
  }) {
    return EventModel(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      deskripsi: deskripsi ?? this.deskripsi,
      kategori: kategori ?? this.kategori,
      tanggal: tanggal ?? this.tanggal,
      waktu: waktu ?? this.waktu,
      lokasi: lokasi ?? this.lokasi,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      penyelenggara: penyelenggara ?? this.penyelenggara,
      createdByEmail: createdByEmail ?? this.createdByEmail,
      kuota: kuota ?? this.kuota,
      terdaftar: terdaftar ?? this.terdaftar,
      gratis: gratis ?? this.gratis,
      harga: harga ?? this.harga,
      status: status ?? this.status,
      bannerUrl: bannerUrl ?? this.bannerUrl,
      bannerBytes: bannerBytes ?? this.bannerBytes,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'deskripsi': deskripsi,
      'kategori': kategori,
      'tanggal': tanggal,
      'waktu': waktu,
      'lokasi': lokasi,
      'latitude': latitude,
      'longitude': longitude,
      'penyelenggara': penyelenggara,
      'createdByEmail': createdByEmail,
      'kuota': kuota,
      'terdaftar': terdaftar,
      'gratis': gratis,
      'harga': harga,
      'status': status.name,
      'bannerUrl': bannerUrl,
    };
  }

  factory EventModel.fromMap(Map<String, dynamic> map) {
    return EventModel(
      id: map['id']?.toString() ?? '',
      nama: map['nama']?.toString() ?? 'Event Kampus',
      deskripsi: map['deskripsi']?.toString() ?? '',
      kategori: map['kategori']?.toString() ?? 'Umum',
      tanggal: map['tanggal']?.toString() ?? '-',
      waktu: map['waktu']?.toString() ?? '-',
      lokasi: map['lokasi']?.toString() ?? '-',
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      penyelenggara: map['penyelenggara']?.toString() ?? '-',
      createdByEmail:
          map['createdByEmail']?.toString() ?? 'panitia@kampus.ac.id',
      kuota: (map['kuota'] as num?)?.toInt() ?? 0,
      terdaftar: (map['terdaftar'] as num?)?.toInt() ?? 0,
      gratis: map['gratis'] as bool? ?? true,
      harga: map['harga']?.toString() ?? 'Gratis',
      status: EventStatus.fromKey(map['status']?.toString()),
      bannerUrl: map['bannerUrl']?.toString(),
    );
  }
}
