import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../api_service/event_service.dart';
import '../controller/event_controller.dart';
import '../models/event_pass_scan_response_model.dart';
import '../themes/appColors_&_styles/app_Colors.dart';
import '../themes/appColors_&_styles/text_styles.dart';
import '../themes/app_bar/app_top_bar.dart';

class EventPassDetailScreen extends StatefulWidget {
  const EventPassDetailScreen({super.key});

  @override
  State<EventPassDetailScreen> createState() => _EventPassDetailScreenState();
}

class _EventPassDetailScreenState extends State<EventPassDetailScreen> {
  EventPassScanResponseModel? response;
  List<EventAttendeeInfo> approvedAttendees = [];
  List<EventAttendeeInfo> rejectedAttendees = [];
  int checkedInCount = 0;
  int remainingCount = 0;
  final Set<int> _selectedForCheckIn = {};

  @override
  void initState() {
    super.initState();
    response = Get.arguments as EventPassScanResponseModel?;
    if (response?.data != null) {
      approvedAttendees = List.from(response!.data!.approvedAttendees ?? []);
      rejectedAttendees = List.from(response!.data!.rejectedAttendees ?? []);

      final pass = response!.data!.pass;
      final int initialApproved =
          approvedAttendees.isNotEmpty ? approvedAttendees.length : (pass?.totalAttendeesApproved ?? 0);
      final int initialCheckedIn =
          pass?.totalCheckedIn ?? approvedAttendees.where((a) => a.isCheckedIn == true).length;

      checkedInCount = initialCheckedIn;
      remainingCount = (pass?.totalRemaining != null && pass!.totalRemaining! >= 0)
          ? pass.totalRemaining!
          : (initialApproved - initialCheckedIn).clamp(0, 999);
    }
  }

  Future<void> _clockInApprovedAttendees() async {
    final passId = response?.data?.pass?.id;
    if (passId == null || approvedAttendees.isEmpty) {
      Get.snackbar("Error", "Invalid pass data", snackPosition: SnackPosition.TOP, backgroundColor: Colors.red.shade600, colorText: Colors.white);
      return;
    }

    final unCheckedInList = approvedAttendees.where((a) => a.isCheckedIn != true).toList();
    if (unCheckedInList.isEmpty) {
      Get.snackbar("Info", "All attendees are already checked in.", snackPosition: SnackPosition.TOP, backgroundColor: Colors.blue.shade700, colorText: Colors.white);
      return;
    }

    final selectedList = unCheckedInList.where((a) => a.id != null && _selectedForCheckIn.contains(a.id)).toList();

    if (selectedList.isEmpty) {
      Get.snackbar("Select Attendee", "Please check at least 1 attendee checkbox to mark attendance.", snackPosition: SnackPosition.TOP, backgroundColor: Colors.amber.shade800, colorText: Colors.white);
      return;
    }

    final attendeeIds = selectedList.map((a) => a.id).whereType<int>().toList();

    try {
      final controller = Get.isRegistered<EventController>()
          ? Get.find<EventController>()
          : Get.put(EventController());

      final res = await controller.checkInPass(
        passId: passId,
        attendeeIds: attendeeIds,
      );

      if (res != null && (res.success == true || res.data != null)) {
        final timeStr = res.data?.checkedInAt ?? "Just now";
        setState(() {
          for (var att in selectedList) {
            att.isCheckedIn = true;
            att.checkedInAt ??= timeStr;
            if (att.id != null) _selectedForCheckIn.remove(att.id!);
          }
          if (res.data?.totalCheckedIn != null) {
            checkedInCount = res.data!.totalCheckedIn!;
          } else {
            checkedInCount = approvedAttendees.where((a) => a.isCheckedIn == true).length;
          }
          remainingCount = (approvedAttendees.length - checkedInCount).clamp(0, 999);
        });

        Get.snackbar(
          "Check-In Successful",
          res.message ?? "${selectedList.length} attendee(s) checked in successfully!",
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green.shade700,
          colorText: Colors.white,
        );
      } else {
        throw res?.message ?? "Check-in failed";
      }
    } catch (e) {
      Get.snackbar(
        "Check-In Failed",
        e.toString(),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
      );
    }
  }

  void _openFullScreenImage(BuildContext context, String? imageUrl, String? title) {
    if (imageUrl == null || imageUrl.trim().isEmpty) return;

    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        child: Container(
          decoration: BoxDecoration(
            gradient: AppGradients.primary(
              begin: Alignment.topLeft,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              InteractiveViewer(
                minScale: 0.5,
                maxScale: 4.0,
                child: Center(
                  child: CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.contain,
                    placeholder: (context, url) => const Center(
                      child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2.5),
                    ),
                    errorWidget: (context, url, error) => const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.broken_image_rounded, color: Colors.white70, size: 64),
                        SizedBox(height: 8),
                        Text("Failed to load image", style: TextStyle(color: Colors.white70)),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: MediaQuery.of(context).padding.top + 12,
                left: 16,
                right: 16,
                child: SizedBox(
                  height: 40,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Centered Title
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 44),
                        child: Text(
                          title ?? "Photo Preview",
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      // Back Button on Far Left
                      Positioned(
                        left: 0,
                        child: InkWell(
                          onTap: () => Get.back(),
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.15),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.arrow_back_ios_new_rounded,
                                color: Color(0xFF1E293B),
                                size: 16,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      useSafeArea: false,
    );
  }

  Future<void> _updatePassStatus(String action) async {
    final passId = response?.data?.pass?.id;
    if (passId == null) {
      Get.snackbar(
        "Error",
        "Invalid pass ID",
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
      );
      return;
    }

    final remarksController = TextEditingController(
      text: action == 'approve' ? "Approved by Gate In-Charge" : "Rejected by Gate In-Charge",
    );

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    action == 'approve' ? Icons.check_circle_rounded : Icons.cancel_rounded,
                    color: action == 'approve' ? Colors.green.shade700 : Colors.red,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    action == 'approve' ? "Approve Pass" : "Reject Pass",
                    style: AppTextStyles.h2.copyWith(
                      fontSize: 16,
                      color: action == 'approve' ? Colors.green.shade700 : Colors.red,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                "Are you sure you want to $action pass #${response?.data?.pass?.passNumber ?? passId}?",
                style: const TextStyle(fontSize: 13, color: Colors.black87),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: remarksController,
                decoration: InputDecoration(
                  labelText: "Remarks",
                  hintText: "Enter remarks...",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
                style: const TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Get.back(),
                    child: const Text("CANCEL", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () async {
                      Get.back();
                      try {
                        final service = EventService();
                        final res = await service.updatePassStatus(
                          passId: passId,
                          action: action,
                          remarks: remarksController.text.trim(),
                        );
                        final bool isSuccess = res['success'] == true;
                        final msg = res['message']?.toString() ?? "Pass status updated successfully.";
                        Get.snackbar(
                          isSuccess ? "Success" : "Error",
                          msg,
                          snackPosition: SnackPosition.TOP,
                          backgroundColor: isSuccess ? Colors.green.shade700 : Colors.red.shade600,
                          colorText: Colors.white,
                        );
                        if (isSuccess) {
                          setState(() {
                            response?.data?.pass?.approvalStatus = action == 'approve' ? 'approved' : 'rejected';
                          });
                        }
                      } catch (e) {
                        Get.snackbar("Error", e.toString(), snackPosition: SnackPosition.TOP, backgroundColor: Colors.red.shade600, colorText: Colors.white);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: action == 'approve' ? Colors.green.shade700 : Colors.red,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text(
                      action.toUpperCase(),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (response == null || response?.data == null) {
      return Scaffold(
        appBar: const AppTopBar(title: "Pass Details", showBack: true),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.info_outline_rounded, size: 48, color: Colors.grey),
              const SizedBox(height: 12),
              const Text("No pass detail data available"),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Get.back(),
                child: const Text("Go Back"),
              ),
            ],
          ),
        ),
      );
    }

    final data = response!.data!;
    final pass = data.pass;
    final student = data.student;

    final bool isDuplicate = response!.isAlreadyCheckedIn == true ||
        (response!.warning != null && response!.warning!.isNotEmpty);

    void onOkPressed() {
      Get.back();
      if (Get.isRegistered<EventController>()) {
        Get.find<EventController>().resetScanResult();
      }
    }

    return Container(
      decoration: BoxDecoration(
        gradient: AppGradients.primary(
          begin: Alignment.topLeft,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppTopBar(
          title: "Pass Scan Result",
          backgroundColor: Colors.transparent,
          showBack: true,
          onBack: onOkPressed,
        ),
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // Scrollable Detail Content
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    if (Get.isRegistered<EventController>()) {
                      await Get.find<EventController>().fetchTodayScans();
                    }
                  },
                  color: AppColors.primary,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                      // 1. Pass Status Banner & Key Numbers
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isDuplicate ? const Color(0xFFFEF2F2) : const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDuplicate ? const Color(0xFFFCA5A5) : const Color(0xFFA7F3D0),
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: (isDuplicate ? Colors.red : Colors.green).withValues(alpha: 0.08),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(7),
                                  decoration: BoxDecoration(
                                    color: (isDuplicate ? Colors.red : Colors.green).withValues(alpha: 0.15),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    isDuplicate ? Icons.warning_amber_rounded : Icons.check_circle_rounded,
                                    size: 22,
                                    color: isDuplicate ? const Color(0xFFDC2626) : const Color(0xFF059669),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        isDuplicate ? "DUPLICATE / CHECKED-IN ALERT" : "PASS SCAN VERIFIED",
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w800,
                                          color: isDuplicate ? const Color(0xFF991B1B) : const Color(0xFF065F46),
                                          letterSpacing: 0.2,
                                        ),
                                      ),
                                      if (pass?.passNumber != null) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          "Pass No: #${pass!.passNumber!}",
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: isDuplicate ? const Color(0xFF7F1D1D) : const Color(0xFF047857),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            if (response!.warning != null || response!.message != null) ...[
                              const SizedBox(height: 10),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: (isDuplicate ? Colors.red.shade300 : Colors.green.shade300).withValues(alpha: 0.6),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      isDuplicate ? Icons.error_outline_rounded : Icons.info_outline_rounded,
                                      size: 16,
                                      color: isDuplicate ? const Color(0xFFDC2626) : const Color(0xFF059669),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        response!.warning ?? response!.message!,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          height: 1.35,
                                          color: isDuplicate ? const Color(0xFF7F1D1D) : const Color(0xFF047857),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.9),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Approval",
                                          style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Colors.grey.shade600),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          (pass?.approvalStatus ?? 'APPROVED').toUpperCase(),
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: (pass?.approvalStatus ?? '').toLowerCase() == 'rejected' ? Colors.red : Colors.green.shade800,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(width: 1, height: 22, color: Colors.grey.shade300),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Check-in Status",
                                          style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Colors.grey.shade600),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          (pass?.checkinStatus ?? 'NOT ENTERED').toUpperCase(),
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: isDuplicate ? Colors.red.shade900 : Colors.green.shade800,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(width: 1, height: 22, color: Colors.grey.shade300),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          "Checked-In",
                                          style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Colors.grey.shade600),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          "$checkedInCount / ${approvedAttendees.isNotEmpty ? approvedAttendees.length : (pass?.totalAttendeesApproved ?? 0)}",
                                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppColors.primary),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if ((pass?.approvalStatus ?? '').toLowerCase() == 'pending') ...[
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 8),
                                child: Divider(height: 1),
                              ),
                              Row(
                                children: [
                                  Expanded(
                                    child: SizedBox(
                                      height: 36,
                                      child: OutlinedButton.icon(
                                        onPressed: () => _updatePassStatus('reject'),
                                        icon: const Icon(Icons.cancel_outlined, size: 16, color: Colors.red),
                                        label: const Text("REJECT PASS", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 11)),
                                        style: OutlinedButton.styleFrom(
                                          side: BorderSide(color: Colors.red.shade300, width: 1.2),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: SizedBox(
                                      height: 36,
                                      child: ElevatedButton.icon(
                                        onPressed: () => _updatePassStatus('approve'),
                                        icon: const Icon(Icons.check_circle_outline_rounded, size: 16, color: Colors.white),
                                        label: const Text("APPROVE PASS", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green.shade700,
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 10),

                      // 2. Student Essential Info
                      if (student != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.primary.withValues(alpha: 0.1)),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.04),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              GestureDetector(
                                onTap: () => _openFullScreenImage(context, student.photoUrl, student.studentName),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: (student.photoUrl != null && student.photoUrl!.isNotEmpty)
                                      ? CachedNetworkImage(
                                          imageUrl: student.photoUrl!,
                                          width: 50,
                                          height: 50,
                                          fit: BoxFit.cover,
                                          errorWidget: (c, u, e) => _buildInitialsAvatar(student.studentName),
                                        )
                                      : _buildInitialsAvatar(student.studentName),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      student.studentName ?? "Student",
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      "Class: ${student.classSection ?? student.studentClass ?? '-'} • Adm: ${student.admissionNumber ?? '-'}",
                                      style: TextStyle(fontSize: 11.5, color: Colors.grey.shade700, fontWeight: FontWeight.w500),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      // 3. Approved Attendees Card (with Check-in Action)
                      if (approvedAttendees.isNotEmpty) ...[
                        _buildApprovedAttendanceCard(),
                        const SizedBox(height: 6),
                      ],

                      // 4. Rejected Attendees List (if any)
                      if (rejectedAttendees.isNotEmpty) ...[
                        _buildSectionHeader(
                            "REJECTED ATTENDEES (${rejectedAttendees.length})",
                            Icons.person_off_rounded),
                        const SizedBox(height: 4),
                        ...rejectedAttendees.map((att) => _buildAttendeeCard(att, false)),
                        const SizedBox(height: 6),
                      ],
                    ],
                  ),
                ),
              ),
            ),

              // Fixed Bottom OK Button
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(14, 2, 14, 8),
                color: Colors.transparent,
                child: SizedBox(
                  height: 46,
                  child: ElevatedButton(
                    onPressed: onOkPressed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      elevation: 3,
                      shadowColor: AppColors.primary.withValues(alpha: 0.3),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      "OK",
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildApprovedAttendanceCard() {
    if (approvedAttendees.isEmpty) return const SizedBox.shrink();

    final bool allCheckedIn = approvedAttendees.every((a) => a.isCheckedIn == true);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.12),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card Header Row
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.verified_user_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "APPROVED ATTENDEES (${approvedAttendees.length})",
                      style: AppTextStyles.body.copyWith(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                        letterSpacing: 0.3,
                      ),
                    ),
                    Text(
                      "$checkedInCount of ${approvedAttendees.length} Checked In",
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 6),
            child: Divider(height: 1, color: Color(0xFFF1F5F9)),
          ),

          // List of Approved Attendees inside this Card
          ...approvedAttendees.map((att) => _buildApprovedAttendeeItem(att)),

          const SizedBox(height: 6),

          // Check In / Approve Button at Bottom of Attendees List
          SizedBox(
            width: double.infinity,
            height: 40,
            child: ElevatedButton.icon(
              onPressed: _clockInApprovedAttendees,
              icon: Icon(
                allCheckedIn ? Icons.check_circle_rounded : Icons.touch_app_rounded,
                size: 16,
                color: Colors.white,
              ),
              label: Text(
                allCheckedIn
                    ? "ALL ATTENDEES CHECKED IN"
                    : "CHECK IN / APPROVE ATTENDEES",
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 0.4,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: allCheckedIn ? Colors.grey.shade600 : const Color(0xFF059669),
                elevation: 2,
                shadowColor: const Color(0xFF059669).withValues(alpha: 0.3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApprovedAttendeeItem(EventAttendeeInfo attendee) {
    final bool checkedIn = attendee.isCheckedIn == true;
    final int attId = attendee.id ?? attendee.hashCode;
    final bool isSelected = _selectedForCheckIn.contains(attId);

    return InkWell(
      onTap: checkedIn
          ? null
          : () {
              setState(() {
                if (_selectedForCheckIn.contains(attId)) {
                  _selectedForCheckIn.remove(attId);
                } else {
                  _selectedForCheckIn.add(attId);
                }
              });
            },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: checkedIn
              ? const Color(0xFFF0FDF4)
              : (isSelected ? AppColors.primary.withValues(alpha: 0.04) : const Color(0xFFF8FAFC)),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: checkedIn
                ? const Color(0xFFBBF7D0)
                : (isSelected ? AppColors.primary : const Color(0xFFE2E8F0)),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            // Attendee Photo
            GestureDetector(
              onTap: () => _openFullScreenImage(context, attendee.photoUrl, attendee.name),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: attendee.photoUrl != null && attendee.photoUrl!.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: attendee.photoUrl!,
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          width: 40,
                          height: 40,
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.person, size: 20, color: Colors.grey),
                        ),
                        errorWidget: (context, url, error) => Container(
                          width: 40,
                          height: 40,
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.person, size: 20, color: Colors.grey),
                        ),
                      )
                    : Container(
                        width: 40,
                        height: 40,
                        color: Colors.grey.shade200,
                        child: const Icon(Icons.person, size: 20, color: Colors.grey),
                      ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    attendee.name ?? "N/A",
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 12.5,
                      color: AppColors.black,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "${attendee.personType ?? ''} • ${attendee.mobileNo ?? ''}",
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.black.withValues(alpha: 0.65),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (attendee.maskedAadhaar != null) ...[
                    const SizedBox(height: 1),
                    Text(
                      "Aadhaar: ${attendee.maskedAadhaar}",
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.black.withValues(alpha: 0.45),
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  // Status Badge below phone number
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                    decoration: BoxDecoration(
                      color: checkedIn
                          ? const Color(0xFFD1FAE5)
                          : (isSelected ? const Color(0xFFDBEAFE) : const Color(0xFFFEF3C7)),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      checkedIn
                          ? "CHECKED IN"
                          : (isSelected ? "SELECTED" : "PENDING"),
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
                        color: checkedIn
                            ? const Color(0xFF047857)
                            : (isSelected ? const Color(0xFF1E40AF) : const Color(0xFFB45309)),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 6),

            // CheckBox on Right Side!
            SizedBox(
              width: 32,
              height: 32,
              child: Checkbox(
                value: checkedIn || isSelected,
                activeColor: checkedIn ? const Color(0xFF059669) : AppColors.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                onChanged: checkedIn
                    ? null
                    : (val) {
                        setState(() {
                          if (val == true) {
                            _selectedForCheckIn.add(attId);
                          } else {
                            _selectedForCheckIn.remove(attId);
                          }
                        });
                      },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 15, color: AppColors.primary),
        const SizedBox(width: 5),
        Text(
          title,
          style: AppTextStyles.body.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
            letterSpacing: 0.4,
          ),
        ),
      ],
    );
  }

  Widget _buildInitialsAvatar(String? name) {
    final initials = (name != null && name.trim().isNotEmpty)
        ? name.trim().split(' ').map((e) => e[0]).take(2).join().toUpperCase()
        : 'ST';
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: Text(
          initials,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }

  Widget _buildAttendeeCard(EventAttendeeInfo attendee, bool isApproved) {
    final bool checkedIn = attendee.isCheckedIn == true;

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: isApproved
              ? (checkedIn ? const Color(0xFF059669) : Colors.grey.shade300)
                  .withValues(alpha: 0.3)
              : Colors.red.shade300,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Attendee Photo
          GestureDetector(
            onTap: () => _openFullScreenImage(context, attendee.photoUrl, attendee.name),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: attendee.photoUrl != null && attendee.photoUrl!.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: attendee.photoUrl!,
                      width: 42,
                      height: 42,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        width: 42,
                        height: 42,
                        color: Colors.grey.shade200,
                        child: const Icon(Icons.person, size: 20, color: Colors.grey),
                      ),
                      errorWidget: (context, url, error) => Container(
                        width: 42,
                        height: 42,
                        color: Colors.grey.shade200,
                        child: const Icon(Icons.person, size: 20, color: Colors.grey),
                      ),
                    )
                  : Container(
                      width: 42,
                      height: 42,
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.person, size: 20, color: Colors.grey),
                    ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  attendee.name ?? "N/A",
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 12.5,
                    color: AppColors.black,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  "${attendee.personType ?? ''} • ${attendee.mobileNo ?? ''}",
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.black.withValues(alpha: 0.65),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (attendee.maskedAadhaar != null) ...[
                  const SizedBox(height: 1),
                  Text(
                    "Aadhaar: ${attendee.maskedAadhaar}",
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.black.withValues(alpha: 0.45),
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                // Status Badge below phone number
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                  decoration: BoxDecoration(
                    color: isApproved
                        ? (checkedIn
                            ? const Color(0xFFD1FAE5)
                            : const Color(0xFFFEF3C7))
                        : const Color(0xFFFEE2E2),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    isApproved
                        ? (checkedIn ? "CHECKED IN" : "PENDING")
                        : "REJECTED",
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.bold,
                      color: isApproved
                          ? (checkedIn
                              ? const Color(0xFF047857)
                              : const Color(0xFFB45309))
                          : const Color(0xFFB91C1C),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
