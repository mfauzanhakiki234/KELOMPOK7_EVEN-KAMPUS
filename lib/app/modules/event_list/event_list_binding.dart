import 'package:get/get.dart';

import 'event_list_controller.dart';

/// Binding khusus untuk halaman List Item (Daftar Event).
/// Didaftarkan melalui parameter `binding:` pada GetPage di AppPages.
class EventListBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EventListController>(() => EventListController());
  }
}
