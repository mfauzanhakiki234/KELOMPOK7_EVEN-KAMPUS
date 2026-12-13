import 'package:get/get.dart';

import 'settings_controller.dart';

/// Binding untuk halaman Pengaturan.
class SettingsBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SettingsController>(() => SettingsController());
  }
}
