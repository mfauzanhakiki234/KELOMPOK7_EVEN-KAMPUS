import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class PickedPhotoResult {
  final Uint8List bytes;
  final String fileName;
  final String filePath;

  const PickedPhotoResult({
    required this.bytes,
    required this.fileName,
    required this.filePath,
  });
}

class DeviceLocationResult {
  final double latitude;
  final double longitude;
  final String address;

  const DeviceLocationResult({
    required this.latitude,
    required this.longitude,
    required this.address,
  });
}

/// Layanan fitur perangkat (Kamera, Galeri, Permission, GPS, dan Reverse Geocoding).
class DeviceFeatureService {
  DeviceFeatureService._();

  static final ImagePicker _picker = ImagePicker();

  static bool get _isMobilePlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// Meminta izin kamera menggunakan [permission_handler].
  static Future<bool> requestCameraPermission() async {
    if (!_isMobilePlatform) return true;

    final status = await Permission.camera.request();
    if (status.isGranted) return true;

    if (status.isPermanentlyDenied) {
      Get.snackbar(
        'Izin Kamera Ditolak Permanen',
        'Aktifkan izin kamera melalui Pengaturan aplikasi.',
        snackPosition: SnackPosition.BOTTOM,
        mainButton: TextButton(
          onPressed: openAppSettings,
          child: const Text('Buka Pengaturan'),
        ),
      );
      return false;
    }

    Get.snackbar(
      'Izin Kamera Ditolak',
      'Aplikasi membutuhkan izin kamera untuk mengambil foto.',
      snackPosition: SnackPosition.BOTTOM,
    );
    return false;
  }

  /// Memastikan layanan GPS aktif dan izin lokasi diberikan.
  static Future<bool> requestLocationPermission() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      Get.snackbar(
        'GPS Mati',
        'Aktifkan layanan lokasi (GPS) pada perangkat terlebih dahulu.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }

    if (_isMobilePlatform) {
      final status = await Permission.locationWhenInUse.request();
      if (status.isPermanentlyDenied) {
        Get.snackbar(
          'Izin Lokasi Ditolak Permanen',
          'Aktifkan izin lokasi di Pengaturan agar fitur GPS dapat berjalan.',
          snackPosition: SnackPosition.BOTTOM,
          mainButton: TextButton(
            onPressed: openAppSettings,
            child: const Text('Buka Pengaturan'),
          ),
        );
        return false;
      }
      if (!status.isGranted) {
        Get.snackbar(
          'Izin Lokasi Ditolak',
          'Aplikasi membutuhkan akses lokasi untuk mendeteksi posisi Anda.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return false;
      }
      return true;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      Get.snackbar(
        'Izin Lokasi Ditolak',
        'Izinkan akses lokasi pada browser/perangkat Anda.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
    return true;
  }

  /// Mengambil foto dari kamera atau galeri/file lokal dengan pengecekan izin.
  static Future<PickedPhotoResult?> pickPhoto({
    required ImageSource source,
  }) async {
    if (source == ImageSource.camera) {
      final granted = await requestCameraPermission();
      if (!granted) return null;
    }

    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (file == null) return null;
      final bytes = await file.readAsBytes();
      return PickedPhotoResult(
        bytes: bytes,
        fileName: file.name,
        filePath: file.path,
      );
    } catch (e) {
      Get.snackbar(
        'Gagal Mengambil Foto',
        'Perangkat tidak mendukung atau batal mengambil gambar: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      return null;
    }
  }

  /// Mendapatkan koordinat GPS saat ini dan mengubahnya ke alamat (reverse geocoding).
  static Future<DeviceLocationResult?> getCurrentLocationWithAddress() async {
    final granted = await requestLocationPermission();
    if (!granted) return null;

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 12),
        ),
      );

      final address = await coordinatesToAddress(
        position.latitude,
        position.longitude,
      );

      return DeviceLocationResult(
        latitude: position.latitude,
        longitude: position.longitude,
        address: address,
      );
    } catch (e) {
      Get.snackbar(
        'Gagal Mengambil Lokasi',
        'Tidak dapat membaca koordinat GPS saat ini: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      return null;
    }
  }

  /// Mengubah koordinat latitude & longitude menjadi alamat yang mudah dibaca.
  static Future<String> coordinatesToAddress(double lat, double lng) async {
    try {
      final placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final parts = <String>[
          if ((place.street ?? '').trim().isNotEmpty) place.street!.trim(),
          if ((place.subLocality ?? '').trim().isNotEmpty)
            place.subLocality!.trim(),
          if ((place.locality ?? '').trim().isNotEmpty) place.locality!.trim(),
          if ((place.administrativeArea ?? '').trim().isNotEmpty)
            place.administrativeArea!.trim(),
        ];
        if (parts.isNotEmpty) {
          return parts.join(', ');
        }
      }
    } catch (_) {
      // Fallback rapi jika reverse geocoding tidak tersedia (mis. Web/Desktop/offline).
    }
    return 'Lokasi GPS (${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)})';
  }

  /// Menghitung jarak (dalam kilometer) antara dua koordinat.
  static double calculateDistanceKm(
    double startLat,
    double startLng,
    double endLat,
    double endLng,
  ) {
    final meters = Geolocator.distanceBetween(
      startLat,
      startLng,
      endLat,
      endLng,
    );
    return meters / 1000.0;
  }
}
