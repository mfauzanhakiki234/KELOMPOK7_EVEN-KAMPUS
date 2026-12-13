# EventKampus — Info & Pendaftaran Event Kampus

Proyek Akhir Mobile Programming (Tema 7: **EventKampus**) — menggabungkan **Pertemuan 10 (Navigasi GetX)**, **Pertemuan 11 (Authentication & Security)**, dan **Sistem 3 Role** dengan tampilan khusus masing-masing.

## Pembagian 3 Role & Tampilan Khusus

1. **Admin Kampus (`/admin-home`)**
   - Dashboard ungu khas Admin dengan KPI: **Total Event**, **Perlu Verifikasi**, **Event Disetujui**, dan **Total Peserta**.
   - **Antrean Verifikasi Event**: menyetujui atau menolak pengajuan event baru dari penyelenggara.
   - **Direktori Organisasi Penyelenggara** dan akses **Kelola Semua Event** (filter status & hapus event).

2. **Penyelenggara Event (`/organizer-home`, `/create-event`)**
   - Dashboard oranye khas Panitia dengan ringkasan: **Event Saya**, **Disetujui**, **Pending**, dan **Pendaftar**.
   - Form **Ajukan Event Baru** (event baru berstatus *Menunggu Verifikasi* hingga disetujui Admin).
   - Progress bar kuota pendaftar, daftar **Peserta**, dan hapus event.

3. **Pengguna / Mahasiswa (`/user-home`)**
   - Dashboard biru khas Mahasiswa dengan bagian **Event yang Saya Ikuti** (daftar RSVP aktif) dan **Sorotan Event Terdekat**.
   - **Daftar Event** hanya menampilkan event yang sudah disetujui Admin, serta tombol **Daftar / RSVP** di Detail Event.

## Akun Uji Cepat (Mode Simulasi Lokal)
Nyalakan **Mode Simulasi Lokal** pada panel *Konfigurasi API Key / Mode Simulasi* di halaman Login, lalu pilih role:
- **Admin**: `admin@kampus.ac.id` / `admin123`
- **Penyelenggara**: `panitia@kampus.ac.id` / `panitia123`
- **Pengguna**: `eve.holt@reqres.in` / `cityslicka`

*(Untuk pengujian REST API `reqres.in` langsung, matikan Mode Simulasi Lokal dan gunakan `eve.holt@reqres.in` / `cityslicka` dengan role pilihan Anda.)*

## Cara Menjalankan

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```
