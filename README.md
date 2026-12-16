# EventKampus — Info & Pendaftaran Event Kampus

Proyek Akhir Mobile Programming (Tema 7: **EventKampus**) — mencakup **Pertemuan 10 (Navigasi GetX)**, **Pertemuan 11 (Authentication & Security + 3 Role)**, dan **Pertemuan 12 (Multimedia & Device Features)**.

## Fitur Terpasang

### Pertemuan 10 & 11 — Navigasi GetX, Autentikasi & 3 Role
- **Named Routes & Middleware**: `/login`, `/register`, `/admin-home`, `/organizer-home`, `/create-event`, `/user-home`, `/events` (`EventListBinding`), `/event-detail`, `/settings` (`SettingsBinding`).
- **Secure Storage & GetStorage**: Token & role di `FlutterSecureStorage`, preferensi tema (Mode Gelap) di `GetStorage`.
- **Palet Warna & Tipografi**: Royal Navy (`#0B1437` / `#162C85`), White Card (`#FFFFFF`), Mint Green (`#34D399` / `#10B981`), dan font **Plus Jakarta Sans** (`google_fonts`).

### Pertemuan 12 — Multimedia & Device Features
- **Permission Handling (`permission_handler`)**: Pengecekan izin kamera dan lokasi beserta penanganan saat izin ditolak/permanently denied, serta deklarasi izin di `android/app/src/main/AndroidManifest.xml`.
- **Kamera & Galeri (`image_picker`)**:
  - Admin & Penyelenggara dapat mengunggah **Banner Event** lewat Kamera, Galeri/File Lokal, maupun Link Google/URL.
  - Pengguna yang sudah RSVP dapat melakukan **Check-in Kehadiran Event** dengan foto dari Kamera atau Galeri di halaman Detail Event.
- **Lokasi GPS & Reverse Geocoding (`geolocator` + `geocoding`)**:
  - Admin & Penyelenggara dapat menekan **Ambil Lokasi Sekarang (GPS)** di form Tambah/Ajukan Event untuk mengisi alamat terbaca otomatis.
  - Pengguna dapat menekan **Cek Lokasi & Jarak Saya (GPS)** di Detail Event untuk melihat alamat pengguna dan jarak ke lokasi acara.
- **Sensor Perangkat (`sensors_plus`)**: Dukungan Shake-to-Refresh accelerometer pada halaman Pengguna (dibatalkan bersih di `dispose()`).

## Cara Menjalankan

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```
