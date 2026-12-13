import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';

/// Layanan penyimpanan lokal sederhana berbasis [GetStorage]
/// untuk menyimpan preferensi pengguna agar persisten saat aplikasi ditutup.
class StorageService {
  StorageService._();

  static final GetStorage _box = GetStorage();

  static const String keyDarkMode = 'is_dark_mode';
  static const String keyEventReminder = 'event_reminder';
  static const String keyOnlyFreeEvents = 'only_free_events';

  static Future<void> init() async {
    await GetStorage.init();
  }

  static bool get isDarkMode => _box.read<bool>(keyDarkMode) ?? false;

  static Future<void> saveDarkMode(bool value) async {
    await _box.write(keyDarkMode, value);
  }

  static ThemeMode get themeMode =>
      isDarkMode ? ThemeMode.dark : ThemeMode.light;

  static bool get eventReminder => _box.read<bool>(keyEventReminder) ?? true;

  static Future<void> saveEventReminder(bool value) async {
    await _box.write(keyEventReminder, value);
  }

  static bool get onlyFreeEvents => _box.read<bool>(keyOnlyFreeEvents) ?? false;

  static Future<void> saveOnlyFreeEvents(bool value) async {
    await _box.write(keyOnlyFreeEvents, value);
  }

  static Future<void> resetPreferences() async {
    await _box.write(keyDarkMode, false);
    await _box.write(keyEventReminder, true);
    await _box.write(keyOnlyFreeEvents, false);
  }
}
