import 'package:get/get.dart';

import '../../core/services/storage_service.dart';
import '../../data/models/event_model.dart';
import '../../data/models/user_role.dart';
import '../../data/repositories/event_repository.dart';
import '../../routes/app_routes.dart';
import '../auth/auth_controller.dart';

/// Controller untuk halaman Daftar Event Kampus (terhubung dengan [EventRepository]).
class EventListController extends GetxController {
  final EventRepository _repository = Get.find<EventRepository>();
  final AuthController _authController = Get.find<AuthController>();

  final RxString selectedCategory = 'Semua'.obs;
  final RxString selectedStatus = 'Semua'.obs;
  final RxString searchQuery = ''.obs;
  final RxBool onlyFree = false.obs;

  final List<String> categories = const [
    'Semua',
    'Seminar',
    'Workshop',
    'Seni & Budaya',
    'Lomba',
    'UKM',
    'Sosial',
  ];

  final List<String> statusFilters = const [
    'Semua',
    'Disetujui',
    'Menunggu',
    'Ditolak',
  ];

  UserRole get currentRole => _authController.userRole.value;

  @override
  void onInit() {
    super.onInit();
    onlyFree.value = StorageService.onlyFreeEvents;
  }

  List<EventModel> get filteredEvents {
    final query = searchQuery.value.trim().toLowerCase();
    final role = currentRole;

    return _repository.events.where((event) {
      // Pengguna biasa hanya melihat event yang sudah disetujui Admin.
      if (role == UserRole.pengguna && event.status != EventStatus.approved) {
        return false;
      }

      if (role != UserRole.pengguna && selectedStatus.value != 'Semua') {
        final matchStatus = (selectedStatus.value == 'Disetujui' &&
                event.status == EventStatus.approved) ||
            (selectedStatus.value == 'Menunggu' &&
                event.status == EventStatus.pending) ||
            (selectedStatus.value == 'Ditolak' &&
                event.status == EventStatus.rejected);
        if (!matchStatus) return false;
      }

      final matchesCategory = selectedCategory.value == 'Semua' ||
          event.kategori == selectedCategory.value;
      final matchesFree = !onlyFree.value || event.gratis;
      final matchesQuery = query.isEmpty ||
          event.nama.toLowerCase().contains(query) ||
          event.penyelenggara.toLowerCase().contains(query) ||
          event.lokasi.toLowerCase().contains(query);
      return matchesCategory && matchesFree && matchesQuery;
    }).toList();
  }

  void setCategory(String category) => selectedCategory.value = category;

  void setStatusFilter(String status) => selectedStatus.value = status;

  void setSearchQuery(String value) => searchQuery.value = value;

  void toggleOnlyFree(bool value) => onlyFree.value = value;

  bool isRegistered(String eventId) => _repository.isRegistered(eventId);

  void toggleRegistration(EventModel event) {
    final label = _authController.userName.value.isNotEmpty
        ? _authController.userName.value
        : _authController.userEmail.value;
    _repository.toggleRegistration(event, label);
  }

  /// Pindah ke halaman Detail Event sambil mengirim data item lewat `arguments`.
  void openEventDetail(EventModel event) {
    Get.toNamed(
      AppRoutes.eventDetail,
      arguments: {
        'nama': event.nama,
        'deskripsi': event.deskripsi,
        'event': event,
      },
    );
  }
}
