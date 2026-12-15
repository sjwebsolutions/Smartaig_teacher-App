import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:teacher_app_attendance/api_service/dashboard_service.dart';
import 'package:teacher_app_attendance/models/dashboard_model.dart';

import '../api_service/attendance_scanner_service.dart';
import '../services/storage_services.dart';

class DashboardController extends GetxController {
  final AttendanceServices _attendanceServices = AttendanceServices();
  final DashboardServices _dashboardServices = DashboardServices();
  
  final isLoading = false.obs;
  final isInitialLoading = true.obs;
  final dashboard = Rxn<DashboardTeacherModel>();
  final hasError = false.obs;
  final errorMessage = ''.obs;

  final localProfileImagePath = ''.obs;

  var lastMarkedTime = Rxn<DateTime>();
  var clockInTime = Rxn<DateTime>();
  var clockOutTime = Rxn<DateTime>();

  var attendanceStatus = "Clock In".obs;
  var isMarked = false.obs;
  
  @override
  void onInit() {
    super.onInit();
    _handleInitialLoading();
  }

  Future<void> _handleInitialLoading() async {
    try {
      final savedPath = await StorageService.getProfileImagePath();
      if (savedPath != null && savedPath.isNotEmpty && File(savedPath).existsSync()) {
        localProfileImagePath.value = savedPath;
        if (Get.context != null) {
          precacheImage(
            FileImage(File(savedPath)),
            Get.context!,
            onError: (e, s) => debugPrint("Local profile image precache notice: $e"),
          ).catchError((_) {});
        }
      }
    } catch (e) {
      print("Error loading local profile image path: $e");
    }

    try {
      final cachedJson = await StorageService.getDashboardData();
      if (cachedJson != null && cachedJson.isNotEmpty) {
        final cachedModel = DashboardTeacherModel.fromJson(json.decode(cachedJson));
        if (cachedModel.data != null) {
          _processDashboardData(cachedModel);
          isInitialLoading.value = false;
        }
      }
    } catch (e) {
      print("Error loading cached dashboard: $e");
    }

    try {
      await fetchDashboard(showLoading: false);
    } catch (e) {
      print("Initial Loading Error: $e");
    } finally {
      isInitialLoading.value = false;
    }
  }

  void _processDashboardData(DashboardTeacherModel result) {
    dashboard.value = result;

    if (result.data?.todayAttendance != null) {
      final attendance = result.data!.todayAttendance!;
      
      if (attendance.clockIn != null && attendance.clockIn!.isNotEmpty) {
        clockInTime.value = DateTime.tryParse(attendance.clockIn!);
      } else {
        clockInTime.value = null;
      }

      if (attendance.clockOut != null && attendance.clockOut!.isNotEmpty) {
        clockOutTime.value = DateTime.tryParse(attendance.clockOut!);
      } else {
        clockOutTime.value = null;
      }

      isMarked.value = clockInTime.value != null && clockOutTime.value == null;
      lastMarkedTime.value = clockInTime.value;
      attendanceStatus.value = isMarked.value ? "Clock Out" : "Clock In";
      
      print("[${DateTime.now().toIso8601String()}] Dashboard Processed: In=${attendance.clockIn}, Out=${attendance.clockOut}, isMarked=${isMarked.value}");
    } else {
      isMarked.value = false;
      clockInTime.value = null;
      clockOutTime.value = null;
      attendanceStatus.value = "Clock In";
    }

    clockInTime.refresh();
    clockOutTime.refresh();
    isMarked.refresh();

    final teacherImage = result.data?.teacher?.image;
    if (teacherImage != null && teacherImage.isNotEmpty) {
      _cacheProfileImageLocally(teacherImage);
    }
  }

  Future<void> _cacheProfileImageLocally(String imageUrl) async {
    try {
      final savedUrl = await StorageService.getProfileImageUrl();
      final savedPath = await StorageService.getProfileImagePath();

      if (savedUrl == imageUrl && savedPath != null && savedPath.isNotEmpty && File(savedPath).existsSync()) {
        if (localProfileImagePath.value != savedPath) {
          localProfileImagePath.value = savedPath;
        }
        if (Get.context != null) {
          precacheImage(
            FileImage(File(savedPath)),
            Get.context!,
            onError: (e, s) => debugPrint("Local profile image precache notice: $e"),
          ).catchError((_) {});
        }
        return;
      }

      final dir = await getApplicationDocumentsDirectory();
      final filePath = '${dir.path}/teacher_profile_cache.jpg';

      final dio = Dio();
      final response = await dio.download(imageUrl, filePath);

      if (response.statusCode == 200 && File(filePath).existsSync()) {
        await StorageService.saveProfileImageUrl(imageUrl);
        await StorageService.saveProfileImagePath(filePath);
        localProfileImagePath.value = filePath;
        if (Get.context != null) {
          precacheImage(
            FileImage(File(filePath)),
            Get.context!,
            onError: (e, s) => debugPrint("Downloaded profile image precache notice: $e"),
          ).catchError((_) {});
        }
      }
    } catch (e) {
      print("Error caching profile image locally: $e");
      if (Get.context != null) {
        precacheImage(
          CachedNetworkImageProvider(imageUrl),
          Get.context!,
          onError: (e, s) => debugPrint("Network profile image precache notice: $e"),
        ).catchError((_) {});
      }
    }
  }

  @override
  void onClose() {
    super.onClose();
  }

  Future<void> fetchDashboard({bool showLoading = true}) async {
    try {
      if (showLoading) isLoading.value = true;
      
      final result = await _dashboardServices.getDashboard();
      
      if (result.success == true && result.data != null) {
        hasError.value = false;
        errorMessage.value = '';
        _processDashboardData(result);
        try {
          await StorageService.saveDashboardData(json.encode(result.toJson()));
        } catch (e) {
          print("Error saving dashboard to cache: $e");
        }
      } else {
        hasError.value = true;
        errorMessage.value = "Server Error. Please try again later.";
      }
      
    } catch (e) {
      hasError.value = true;
      errorMessage.value = "Network or Server Error. Please check your connection.";
      print("Fetch Dashboard Error: $e");
    } finally {
      if (showLoading) isLoading.value = false;
    }
  }

  void updateAttendanceStatus() {
    final now = DateTime.now();
    lastMarkedTime.value = now;
    
    // Status update logic based on current marked state
    if (!isMarked.value) {
      // Transitioning to Present (Clock In)
      isMarked.value = true;
      clockInTime.value = now;
      clockOutTime.value = null; // Reset clock out on new clock in
      attendanceStatus.value = "Clock Out";
    } else {
      // Transitioning to Clock Out
      isMarked.value = false;
      clockOutTime.value = now;
      attendanceStatus.value = "Clock In";
    }
    
    // Notify observers explicitly
    clockInTime.refresh();
    clockOutTime.refresh();
    isMarked.refresh();
    
    // After local update, fetch from server after 2 seconds to sync data correctly
    Future.delayed(const Duration(seconds: 2), () {
      fetchDashboard(showLoading: false);
    });
  }

  void markAttendance() {
    updateAttendanceStatus();
  }

  bool get canClockOut {
    if (!isMarked.value || clockInTime.value == null) return true;
    final now = DateTime.now();
    final difference = now.difference(clockInTime.value!);
    return difference.inMinutes >= 5;
  }

  int get minutesRemainingUntilClockOut {
    if (!isMarked.value || clockInTime.value == null) return 0;
    final now = DateTime.now();
    final difference = now.difference(clockInTime.value!);
    final remaining = 5 - difference.inMinutes;
    return remaining > 0 ? remaining : 0;
  }

  void handleScannerTap() {
    final data = dashboard.value?.data;
    final attendance = data?.todayAttendance;
    final status = attendance?.status?.toLowerCase();
    final statusCode = attendance?.statusCode?.toUpperCase();
    final statusLabel = attendance?.statusLabel;
    final todayHoliday = data?.todayHoliday;
    final isWeeklyOff = data?.isWeeklyOff == true;

    final now = DateTime.now();
    final isSunday = now.weekday == DateTime.sunday;
    final dayName = DateFormat('EEEE').format(now).toLowerCase();
    final weeklyOffDays = data?.attendanceSettings?.weeklyOffDays?.map((d) => d.toLowerCase()).toList() ?? [];

    final isWeeklyOffDay = isWeeklyOff || isSunday || weeklyOffDays.contains(dayName);

    final isHoliday = isWeeklyOffDay ||
        status == "holiday" ||
        status == "weekly_off" ||
        statusCode == "H" ||
        statusCode == "WO" ||
        (statusLabel != null && (statusLabel.toLowerCase().contains("holiday") || statusLabel.toLowerCase().contains("weekly off") || statusLabel.toLowerCase().contains("sunday"))) ||
        (todayHoliday != null && todayHoliday.toString().isNotEmpty && todayHoliday != false);

    if (isHoliday) {
      Get.snackbar(
        isWeeklyOffDay ? "Weekly Off" : "Holiday",
        isWeeklyOffDay
            ? "Today is Sunday (Weekly Off). QR scanning is disabled."
            : "Today is a school holiday. QR scanning is disabled.",
        backgroundColor: const Color(0xFF0284C7),
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        margin: const EdgeInsets.all(12),
        borderRadius: 12,
        duration: const Duration(seconds: 3),
      );
      return;
    }

    if (isMarked.value) {
      if (canClockOut) {
        Get.toNamed('/scanner', preventDuplicates: true);
      } else {
        Get.snackbar(
          "Wait",
          "You can Clock-Out after $minutesRemainingUntilClockOut minutes",
          backgroundColor: const Color(0xFFEF4444), // Red
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
          margin: const EdgeInsets.all(12),
          borderRadius: 12,
          duration: const Duration(seconds: 3),
        );
      }
    } else {
      // Not marked, allow Clock-In
      Get.toNamed('/scanner', preventDuplicates: true);
    }
  }

  Future<void> resetAttendanceForTesting() async {
    try {
      isLoading.value = true;
      final success = await _attendanceServices.deleteTodayAttendance();

      if (success) {
        isMarked.value = false;
        lastMarkedTime.value = null;
        clockInTime.value = null;
        clockOutTime.value = null;
        attendanceStatus.value = "Clock In";

        Get.snackbar("Success", "Attendance deleted successfully");
      }
    } catch (e) {
      Get.snackbar("Error", e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
