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
/// Mendukung status persetujuan (Admin), kepemilikan (Penyelenggara), dan RSVP (Pengguna).
class EventModel {
  final String id;
  final String nama;
  final String deskripsi;
  final String kategori;
  final String tanggal;
  final String waktu;
  final String lokasi;
  final String penyelenggara;
  final String createdByEmail;
  final int kuota;
  final int terdaftar;
  final bool gratis;
  final String harga;
  final EventStatus status;

  const EventModel({
    required this.id,
    required this.nama,
    required this.deskripsi,
    required this.kategori,
    required this.tanggal,
    required this.waktu,
    required this.lokasi,
    required this.penyelenggara,
    this.createdByEmail = 'panitia@kampus.ac.id',
    required this.kuota,
    required this.terdaftar,
    required this.gratis,
    required this.harga,
    this.status = EventStatus.approved,
  });

  int get sisaKuota => (kuota - terdaftar).clamp(0, kuota);

  EventModel copyWith({
    String? id,
    String? nama,
    String? deskripsi,
    String? kategori,
    String? tanggal,
    String? waktu,
    String? lokasi,
    String? penyelenggara,
    String? createdByEmail,
    int? kuota,
    int? terdaftar,
    bool? gratis,
    String? harga,
    EventStatus? status,
  }) {
    return EventModel(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      deskripsi: deskripsi ?? this.deskripsi,
      kategori: kategori ?? this.kategori,
      tanggal: tanggal ?? this.tanggal,
      waktu: waktu ?? this.waktu,
      lokasi: lokasi ?? this.lokasi,
      penyelenggara: penyelenggara ?? this.penyelenggara,
      createdByEmail: createdByEmail ?? this.createdByEmail,
      kuota: kuota ?? this.kuota,
      terdaftar: terdaftar ?? this.terdaftar,
      gratis: gratis ?? this.gratis,
      harga: harga ?? this.harga,
      status: status ?? this.status,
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
      'penyelenggara': penyelenggara,
      'createdByEmail': createdByEmail,
      'kuota': kuota,
      'terdaftar': terdaftar,
      'gratis': gratis,
      'harga': harga,
      'status': status.name,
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
      penyelenggara: map['penyelenggara']?.toString() ?? '-',
      createdByEmail:
          map['createdByEmail']?.toString() ?? 'panitia@kampus.ac.id',
      kuota: (map['kuota'] as num?)?.toInt() ?? 0,
      terdaftar: (map['terdaftar'] as num?)?.toInt() ?? 0,
      gratis: map['gratis'] as bool? ?? true,
      harga: map['harga']?.toString() ?? 'Gratis',
      status: EventStatus.fromKey(map['status']?.toString()),
    );
  }
}
