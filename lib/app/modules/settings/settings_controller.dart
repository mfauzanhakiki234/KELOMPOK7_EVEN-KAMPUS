import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/services/storage_service.dart';

/// Controller halaman Pengaturan yang menyimpan preferensi ke [GetStorage].
class SettingsController extends GetxController {
  final RxBool isDarkMode = false.obs;
  final RxBool eventReminder = true.obs;
  final RxBool onlyFreeEvents = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadPreferences();
  }

  void loadPreferences() {
    isDarkMode.value = StorageService.isDarkMode;
    eventReminder.value = StorageService.eventReminder;
    onlyFreeEvents.value = StorageService.onlyFreeEvents;
  }

  Future<void> toggleDarkMode(bool value) async {
    isDarkMode.value = value;
    await StorageService.saveDarkMode(value);
    Get.changeThemeMode(value ? ThemeMode.dark : ThemeMode.light);
  }

  Future<void> toggleEventReminder(bool value) async {
    eventReminder.value = value;
    await StorageService.saveEventReminder(value);
  }

  Future<void> toggleOnlyFreeEvents(bool value) async {
    onlyFreeEvents.value = value;
    await StorageService.saveOnlyFreeEvents(value);
  }

  Future<void> resetPreferences() async {
    await StorageService.resetPreferences();
    loadPreferences();
    Get.changeThemeMode(ThemeMode.light);
    Get.snackbar(
      'Pengaturan Direset',
      'Semua preferensi dikembalikan ke setelan awal.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
