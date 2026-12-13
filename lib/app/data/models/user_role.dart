import 'package:flutter/material.dart';

/// Definisi 3 peran (role) utama pada aplikasi EventKampus.
enum UserRole {
  admin,
  penyelenggara,
  pengguna;

  String get key => name;

  String get label {
    switch (this) {
      case UserRole.admin:
        return 'Admin Kampus';
      case UserRole.penyelenggara:
        return 'Penyelenggara Event';
      case UserRole.pengguna:
        return 'Pengguna';
    }
  }

  String get shortLabel {
    switch (this) {
      case UserRole.admin:
        return 'Admin';
      case UserRole.penyelenggara:
        return 'Penyelenggara';
      case UserRole.pengguna:
        return 'Pengguna';
    }
  }

  String get description {
    switch (this) {
      case UserRole.admin:
        return 'Verifikasi pengajuan event, kelola seluruh event & pantau pengguna.';
      case UserRole.penyelenggara:
        return 'Buat event baru, pantau persetujuan admin & lihat pendaftar.';
      case UserRole.pengguna:
        return 'Jelajahi event kampus, lakukan RSVP & kelola jadwal diikuti.';
    }
  }

  IconData get icon {
    switch (this) {
      case UserRole.admin:
        return Icons.admin_panel_settings_rounded;
      case UserRole.penyelenggara:
        return Icons.campaign_rounded;
      case UserRole.pengguna:
        return Icons.school_rounded;
    }
  }

  Color get badgeColor {
    switch (this) {
      case UserRole.admin:
        return const Color(0xFF5B21B6);
      case UserRole.penyelenggara:
        return const Color(0xFFD97706);
      case UserRole.pengguna:
        return const Color(0xFF1D4ED8);
    }
  }

  static UserRole fromKey(String? raw) {
    switch (raw?.toLowerCase()) {
      case 'admin':
        return UserRole.admin;
      case 'penyelenggara':
        return UserRole.penyelenggara;
      case 'pengguna':
      default:
        return UserRole.pengguna;
    }
  }
}
