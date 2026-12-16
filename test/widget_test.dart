import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:event_kampus/app/core/services/storage_service.dart';
import 'package:event_kampus/app/core/widgets/event_banner_image.dart';
import 'package:event_kampus/app/data/models/event_model.dart';
import 'package:event_kampus/app/data/repositories/event_repository.dart';
import 'package:event_kampus/app/modules/auth/auth_controller.dart';
import 'package:event_kampus/app/modules/organizer/create_event_page.dart';
import 'package:event_kampus/app/routes/app_routes.dart';
import 'package:event_kampus/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  final Map<String, String> secureStoreMemory = <String, String>{};

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('event_kampus_test_');

    const pathChannel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathChannel, (MethodCall methodCall) async {
      return tempDir.path;
    });

    const secureChannel =
        MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureChannel, (MethodCall call) async {
      final args = (call.arguments as Map?)?.cast<String, dynamic>() ?? {};
      final key = args['key']?.toString();
      switch (call.method) {
        case 'write':
          if (key != null && args['value'] != null) {
            secureStoreMemory[key] = args['value'].toString();
          }
          return null;
        case 'read':
          return key != null ? secureStoreMemory[key] : null;
        case 'delete':
          if (key != null) secureStoreMemory.remove(key);
          return null;
        case 'deleteAll':
          secureStoreMemory.clear();
          return null;
        case 'containsKey':
          return key != null && secureStoreMemory.containsKey(key);
        case 'readAll':
          return Map<String, String>.from(secureStoreMemory);
        default:
          return null;
      }
    });

    await StorageService.init();
  });

  tearDownAll(() async {
    try {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    } catch (_) {
      // Abaikan file lock GetStorage di Windows saat proses test selesai.
    }
  });

  tearDown(() {
    secureStoreMemory.clear();
    Get.reset();
  });

  testWidgets('Role Admin, Penyelenggara, dan Pengguna tampil sesuai kebutuhan',
      (tester) async {
    Get.put(EventRepository(), permanent: true);
    final authController = Get.put(AuthController(), permanent: true);
    authController.toggleLocalSimulation(true);
    await authController.checkSession();

    await tester.pumpWidget(
      const EventKampusApp(
        initialRoute: AppRoutes.login,
        useGoogleFonts: false,
      ),
    );
    await tester.pumpAndSettle();

    // --- 1. TEST ROLE ADMIN ---
    expect(find.text('Masuk ke EventKampus'), findsOneWidget);
    await tester.ensureVisible(find.text('Admin'));
    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Isi Akun Uji (Admin)'));
    await tester.tap(find.text('Isi Akun Uji (Admin)'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Masuk sebagai Admin'));
    await tester.tap(find.text('Masuk sebagai Admin'));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard Admin'), findsOneWidget);
    expect(find.text('ROLE: ADMIN KAMPUS'), findsOneWidget);
    expect(secureStoreMemory['user_role'], 'admin');
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    // RoleMiddleware menolak Admin mengakses halaman Penyelenggara
    Get.toNamed(AppRoutes.organizerHome);
    await tester.pumpAndSettle();
    expect(find.text('Dashboard Admin'), findsOneWidget);

    // Admin dapat membuka halaman Tambah Event Baru dengan menu banner foto & GPS
    await tester.tap(find.text('Tambah Event Baru'));
    await tester.pumpAndSettle();
    expect(find.text('Link Google / URL'), findsOneWidget);
    expect(find.text('File Lokal / Kamera'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Ambil Lokasi Sekarang (GPS)'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(CreateEventPage),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Ambil Lokasi Sekarang (GPS)'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    // Logout Admin
    await tester.tap(find.byTooltip('Keluar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('Masuk ke EventKampus'), findsOneWidget);

    // --- 2. TEST ROLE PENYELENGGARA EVENT ---
    await tester.ensureVisible(find.text('Penyelenggara'));
    await tester.tap(find.text('Penyelenggara'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Isi Akun Uji (Penyelenggara)'));
    await tester.tap(find.text('Isi Akun Uji (Penyelenggara)'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Masuk sebagai Penyelenggara'));
    await tester.tap(find.text('Masuk sebagai Penyelenggara'));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard Penyelenggara'), findsOneWidget);
    expect(find.text('ROLE: PENYELENGGARA EVENT'), findsOneWidget);
    expect(find.text('Ajukan Event Baru'), findsOneWidget);
    expect(secureStoreMemory['user_role'], 'penyelenggara');
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    // Buka form Ajukan Event Baru lalu kembali
    await tester.ensureVisible(find.text('Ajukan Event Baru'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajukan Event Baru'));
    await tester.pumpAndSettle();
    expect(find.text('Banner Event (Opsional)'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Kirim Pengajuan Event'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(CreateEventPage),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Kirim Pengajuan Event'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    // Logout Penyelenggara
    await tester.tap(find.byTooltip('Keluar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    // --- 3. TEST ROLE PENGGUNA ---
    await tester.ensureVisible(find.text('Pengguna'));
    await tester.tap(find.text('Pengguna'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Isi Akun Uji (Pengguna)'));
    await tester.tap(find.text('Isi Akun Uji (Pengguna)'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Masuk sebagai Pengguna'));
    await tester.tap(find.text('Masuk sebagai Pengguna'));
    await tester.pumpAndSettle();

    expect(find.text('ROLE: PENGGUNA / MAHASISWA'), findsOneWidget);
    expect(find.text('Event yang Saya Ikuti (0)'), findsOneWidget);
    expect(find.text('Katalog Event Kampus'), findsOneWidget);
    expect(secureStoreMemory['user_role'], 'pengguna');
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    // Pengguna membuka Daftar Event (hanya event approved) -> Detail -> Pengaturan
    await tester.ensureVisible(find.text('Daftar Event'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Daftar Event'));
    await tester.pumpAndSettle();
    expect(find.text('Daftar Event Kampus'), findsOneWidget);
    expect(find.text('TIKET GRATIS'), findsWidgets);

    final approvedEvent = Get.find<EventRepository>()
        .events
        .firstWhere((e) => e.status == EventStatus.approved);
    final eventTitleFinder = find.text(approvedEvent.nama).first;
    await tester.ensureVisible(eventTitleFinder);
    await tester.pumpAndSettle();
    await tester.tap(eventTitleFinder);
    await tester.pumpAndSettle();
    expect(find.text('Detail Event'), findsOneWidget);
    expect(find.text('Daftar / RSVP Event Ini'), findsOneWidget);
    expect(find.text('Cek Lokasi & Jarak Saya (GPS)'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Pengaturan'));
    await tester.pumpAndSettle();
    expect(find.text('Pengaturan'), findsOneWidget);
    expect(find.text('Pengguna'), findsOneWidget);
  });

  test('normalizeBannerUrl mengonversi link Google Drive dengan benar', () {
    const shareLink =
        'https://drive.google.com/file/d/1AbCdEfGhIjKlMnOpQr/view?usp=sharing';
    expect(
      normalizeBannerUrl(shareLink),
      'https://drive.google.com/uc?export=view&id=1AbCdEfGhIjKlMnOpQr',
    );
  });
}
