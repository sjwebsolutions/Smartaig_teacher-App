import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../api_service/event_service.dart';
import '../models/active_event_model.dart';
import '../models/event_pass_applications_model.dart';

class EventEntryController extends GetxController {
  final EventService _eventService = EventService();

  final isLoading = false.obs;
  final activeEvents = <ActiveEventItem>[].obs;
  final errorMessage = ''.obs;
  final isInlinePlaying = false.obs;

  // Selected event for Applications tab
  final selectedEvent = Rxn<ActiveEventItem>();

  // Pass Applications State
  final isLoadingApplications = false.obs;
  final passApplications = <EventPassApplicationItem>[].obs;
  final applicationsErrorMessage = ''.obs;
  final applicationsCurrentPage = 1.obs;
  final applicationsTotalCount = 0.obs;
  final applicationsTotalPages = 1.obs;
  final applicationsSearchQuery = ''.obs;
  final TextEditingController searchController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    fetchActiveEvents();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  Future<void> fetchActiveEvents() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final result = await _eventService.getActiveEvents();
      if (result.data != null && result.data!.isNotEmpty) {
        activeEvents.assignAll(result.data!);
        // Set default selected event if not already selected
        if (selectedEvent.value == null || !activeEvents.any((e) => e.id == selectedEvent.value?.id)) {
          selectedEvent.value = activeEvents.first;
        }
        if (selectedEvent.value?.id != null) {
          fetchPassApplications(eventId: selectedEvent.value!.id);
        }
      } else {
        activeEvents.clear();
        selectedEvent.value = null;
        passApplications.clear();
      }
    } catch (e) {
      errorMessage.value = e.toString();
      debugPrint("Error fetching active events: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void selectEvent(ActiveEventItem event) {
    if (selectedEvent.value?.id == event.id) return;
    selectedEvent.value = event;
    fetchPassApplications(eventId: event.id);
  }

  void clearSearch() {
    searchController.clear();
    applicationsSearchQuery.value = '';
    fetchPassApplications();
  }

  Future<void> fetchPassApplications({dynamic eventId, bool isRefresh = false}) async {
    final targetEventId = eventId ?? selectedEvent.value?.id;
    if (targetEventId == null) {
      passApplications.clear();
      return;
    }

    try {
      isLoadingApplications.value = true;
      applicationsErrorMessage.value = '';

      final query = applicationsSearchQuery.value.trim();

      final res = await _eventService.getEventPassApplications(
        eventId: targetEventId,
        page: 1,
        search: query.isNotEmpty ? query : null,
      );

      if (res.data != null) {
        passApplications.assignAll(res.data!);
      } else {
        passApplications.clear();
      }
      applicationsTotalCount.value = res.totalCount ?? passApplications.length;
      applicationsTotalPages.value = res.totalPages ?? 1;
    } catch (e) {
      applicationsErrorMessage.value = e.toString();
      debugPrint("Error fetching pass applications: $e");
    } finally {
      isLoadingApplications.value = false;
    }
  }

  List<EventPassApplicationItem> get filteredApplications => passApplications;

  final isUpdatingStatus = false.obs;

  Future<bool> updatePassStatus({
    required dynamic passId,
    required String action,
    String? remarks,
  }) async {
    try {
      isUpdatingStatus.value = true;
      final res = await _eventService.updatePassStatus(
        passId: passId,
        action: action,
        remarks: remarks,
      );

      final bool isSuccess = res['success'] == true;
      final String msg = res['message']?.toString() ??
          (action == 'approve' ? 'Pass approved successfully!' : 'Pass rejected successfully!');

      Get.snackbar(
        isSuccess ? "Success" : "Error",
        msg,
        snackPosition: SnackPosition.TOP,
        backgroundColor: isSuccess ? Colors.green.shade700 : Colors.red.shade600,
        colorText: Colors.white,
      );

      if (isSuccess) {
        await fetchPassApplications(isRefresh: true);
        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar(
        "Update Failed",
        e.toString(),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isUpdatingStatus.value = false;
    }
  }
}
