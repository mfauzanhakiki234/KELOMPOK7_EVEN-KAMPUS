import '../models/event_model.dart';

/// Data dummy awal untuk tahap T10–T11 (sebelum integrasi SQLite & Cloud).
/// Mencakup event disetujui dan pengajuan menunggu verifikasi Admin.
class MockEventData {
  MockEventData._();

  static const List<EventModel> events = [
    EventModel(
      id: 'EVT-001',
      nama: 'Seminar Nasional AI & Sistem Informasi',
      deskripsi:
          'Membahas pemanfaatan kecerdasan buatan dalam transformasi digital '
          'organisasi dan peluang karier mahasiswa Sistem Informasi di era industri 5.0. '
          'Peserta mendapatkan e-sertifikat SKKM dan materi presentasi.',
      kategori: 'Seminar',
      tanggal: '18 Des 2026',
      waktu: '09.00 - 12.00 WIB',
      lokasi: 'Auditorium Gedung A Lt. 3',
      latitude: -7.5461,
      longitude: 112.2384,
      penyelenggara: 'Himpunan Mahasiswa Sistem Informasi (HIMSI)',
      createdByEmail: 'panitia@kampus.ac.id',
      kuota: 200,
      terdaftar: 158,
      gratis: true,
      harga: 'Gratis',
      status: EventStatus.approved,
    ),
    EventModel(
      id: 'EVT-002',
      nama: 'Workshop Flutter & GetX State Management',
      deskripsi:
          'Pelatihan praktik langsung membangun aplikasi mobile multi-screen '
          'menggunakan Flutter, GetX routing, bindings, dan penyimpanan lokal GetStorage. '
          'Cocok untuk mahasiswa yang sedang mempersiapkan proyek akhir.',
      kategori: 'Workshop',
      tanggal: '20 Des 2026',
      waktu: '13.00 - 16.30 WIB',
      lokasi: 'Lab Komputer Terpadu 2',
      latitude: -7.5455,
      longitude: 112.2391,
      penyelenggara: 'Komunitas Mobile Dev Kampus',
      createdByEmail: 'panitia@kampus.ac.id',
      kuota: 60,
      terdaftar: 52,
      gratis: false,
      harga: 'Rp 25.000',
      status: EventStatus.approved,
    ),
    EventModel(
      id: 'EVT-003',
      nama: 'UI/UX Design Challenge: Smart Campus',
      deskripsi:
          'Kompetisi desain antarmuka aplikasi solusi kehidupan kampus untuk '
          'tim beranggotakan 2-3 mahasiswa. Pemenang berkesempatan mendapatkan '
          'dana pembinaan dan mentoring dari praktisi industri.',
      kategori: 'Lomba',
      tanggal: '23 Des 2026',
      waktu: '08.30 - 15.00 WIB',
      lokasi: 'Aula Fakultas Ilmu Komputer',
      latitude: -7.5468,
      longitude: 112.2379,
      penyelenggara: 'Lab Desain Interaksi',
      createdByEmail: 'ukm.desain@kampus.ac.id',
      kuota: 90,
      terdaftar: 64,
      gratis: false,
      harga: 'Rp 35.000 / tim',
      status: EventStatus.approved,
    ),
    EventModel(
      id: 'EVT-004',
      nama: 'Pentas Seni & Teater Kampus: Jejak Waktu',
      deskripsi:
          'Pementasan seni pertunjukan mahasiswa yang memadukan teater tradisi, '
          'musik akustik, dan tata panggung modern. Terbuka gratis untuk seluruh '
          'civitas akademika dan tamu undangan kampus.',
      kategori: 'Seni & Budaya',
      tanggal: '27 Des 2026',
      waktu: '19.30 - 21.30 WIB',
      lokasi: 'Gedung Kesenian Kampus',
      latitude: -7.5472,
      longitude: 112.2368,
      penyelenggara: 'UKM Seni & Teater Mahasiswa',
      createdByEmail: 'bem@kampus.ac.id',
      kuota: 350,
      terdaftar: 215,
      gratis: true,
      harga: 'Gratis',
      status: EventStatus.approved,
    ),
    EventModel(
      id: 'EVT-005',
      nama: 'Tech Talk: Keamanan Aplikasi Web & API',
      deskripsi:
          'Diskusi interaktif mengenai praktik terbaik mengamankan REST API, '
          'autentikasi berbasis token, serta pencegahan celah keamanan umum '
          'pada aplikasi kampus dan startup.',
      kategori: 'Seminar',
      tanggal: '30 Des 2026',
      waktu: '15.00 - 17.30 WIB',
      lokasi: 'Ruang Teater Gedung B',
      penyelenggara: 'Cyber Security Study Club',
      createdByEmail: 'panitia@kampus.ac.id',
      kuota: 120,
      terdaftar: 97,
      gratis: true,
      harga: 'Gratis',
      status: EventStatus.pending,
    ),
    EventModel(
      id: 'EVT-006',
      nama: 'Aksi Donor Darah & Bakti Sosial Kampus',
      deskripsi:
          'Kegiatan sosial rutin bekerja sama dengan PMI kota setempat. '
          'Terbuka untuk seluruh mahasiswa, dosen, dan tenaga kependidikan '
          'yang memenuhi syarat kesehatan donor.',
      kategori: 'Sosial',
      tanggal: '04 Jan 2027',
      waktu: '08.00 - 13.00 WIB',
      lokasi: 'Poliklinik & Lobby Gedung C',
      latitude: -7.5449,
      longitude: 112.2398,
      penyelenggara: 'KSR PMI Unit Kampus',
      createdByEmail: 'ksr@kampus.ac.id',
      kuota: 150,
      terdaftar: 88,
      gratis: true,
      harga: 'Gratis',
      status: EventStatus.approved,
    ),
    EventModel(
      id: 'EVT-007',
      nama: 'Pelatihan Public Speaking & MC Kampus',
      deskripsi:
          'Sesi praktik berbicara di depan umum dan memandu acara resmi kampus '
          'bersama pembicara alumni. Membutuhkan persetujuan ruang aula dari Admin.',
      kategori: 'Workshop',
      tanggal: '08 Jan 2027',
      waktu: '10.00 - 14.00 WIB',
      lokasi: 'Ruang Seminar Gedung D',
      penyelenggara: 'UKM Protokoler & MC',
      createdByEmail: 'panitia@kampus.ac.id',
      kuota: 80,
      terdaftar: 0,
      gratis: true,
      harga: 'Gratis',
      status: EventStatus.pending,
    ),
  ];
}
