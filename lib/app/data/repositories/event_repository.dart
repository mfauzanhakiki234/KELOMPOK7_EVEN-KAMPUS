import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../models/event_model.dart';
import '../providers/mock_event_data.dart';

/// Layanan reaktif terpusat untuk berbagi data Event & RSVP antar 3 role
/// (Admin, Penyelenggara Event, dan Pengguna).
class EventRepository extends GetxService {
  final RxList<EventModel> events = <EventModel>[].obs;
  final RxSet<String> registeredEventIds = <String>{}.obs;
  final RxMap<String, List<String>> eventParticipants =
      <String, List<String>>{}.obs;
  final RxMap<String, Uint8List> checkInPhotos = <String, Uint8List>{}.obs;

  @override
  void onInit() {
    super.onInit();
    resetToInitialData();
  }

  void resetToInitialData() {
    events.assignAll(MockEventData.events);
    registeredEventIds.clear();
    checkInPhotos.clear();
    eventParticipants.assignAll({
      'EVT-001': [
        'Alya Putri (2341010)',
        'Bima Pratama (2341015)',
        'Citra Lestari (2341022)',
      ],
      'EVT-002': [
        'Dimas Saputra (2341008)',
        'Eka Wijaya (2341031)',
      ],
      'EVT-003': [
        'Tim SmartUX (3 anggota)',
      ],
      'EVT-004': [
        'Fajar Nugroho (2341044)',
      ],
      'EVT-006': [
        'Gita Maharani (2341051)',
      ],
    });
  }

  List<EventModel> get approvedEvents =>
      events.where((e) => e.status == EventStatus.approved).toList();

  List<EventModel> get pendingEvents =>
      events.where((e) => e.status == EventStatus.pending).toList();

  List<EventModel> get rejectedEvents =>
      events.where((e) => e.status == EventStatus.rejected).toList();

  List<EventModel> eventsByOrganizer(String email) {
    final normalized = email.trim().toLowerCase();
    return events
        .where((e) => e.createdByEmail.toLowerCase() == normalized)
        .toList();
  }

  List<EventModel> get myRegisteredEvents =>
      events.where((e) => registeredEventIds.contains(e.id)).toList();

  bool isRegistered(String eventId) => registeredEventIds.contains(eventId);

  List<String> participantsFor(String eventId) =>
      eventParticipants[eventId] ?? const <String>[];

  Uint8List? checkInPhotoFor(String eventId) => checkInPhotos[eventId];

  void saveCheckInPhoto(String eventId, Uint8List bytes) {
    checkInPhotos[eventId] = bytes;
  }

  void clearCheckInPhoto(String eventId) {
    checkInPhotos.remove(eventId);
  }

  EventModel? findById(String id) {
    for (final item in events) {
      if (item.id == id) return item;
    }
    return null;
  }

  void toggleRegistration(EventModel event, String participantLabel) {
    final index = events.indexWhere((e) => e.id == event.id);
    if (index == -1) return;
    final current = events[index];

    if (registeredEventIds.contains(event.id)) {
      registeredEventIds.remove(event.id);
      events[index] = current.copyWith(
        terdaftar: (current.terdaftar - 1).clamp(0, current.kuota),
      );
      final list = List<String>.from(eventParticipants[event.id] ?? []);
      list.remove(participantLabel);
      eventParticipants[event.id] = list;
      Get.snackbar(
        'Pendaftaran Dibatalkan',
        'RSVP untuk "${current.nama}" telah dibatalkan.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } else {
      if (current.sisaKuota <= 0) {
        Get.snackbar(
          'Kuota Penuh',
          'Maaf, kuota peserta "${current.nama}" sudah penuh.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }
      registeredEventIds.add(event.id);
      events[index] = current.copyWith(terdaftar: current.terdaftar + 1);
      final list = List<String>.from(eventParticipants[event.id] ?? []);
      if (!list.contains(participantLabel)) {
        list.add(participantLabel);
      }
      eventParticipants[event.id] = list;
      Get.snackbar(
        'Pendaftaran Berhasil',
        'Kamu terdaftar pada "${current.nama}".',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void addEvent(EventModel newEvent) {
    events.insert(0, newEvent);
    eventParticipants[newEvent.id] = <String>[];
  }

  void updateStatus(String eventId, EventStatus newStatus) {
    final index = events.indexWhere((e) => e.id == eventId);
    if (index == -1) return;
    events[index] = events[index].copyWith(status: newStatus);
  }

  void deleteEvent(String eventId) {
    events.removeWhere((e) => e.id == eventId);
    registeredEventIds.remove(eventId);
    checkInPhotos.remove(eventId);
    eventParticipants.remove(eventId);
  }
}
