import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../controller/admission_enquiry_controller.dart';
import '../models/admission_enquiry_detail_model.dart';
import '../themes/appColors_&_styles/app_Colors.dart';
import '../themes/appColors_&_styles/text_styles.dart';
import '../themes/app_bar/app_top_bar.dart';

class AdmissionDetailScreen extends StatefulWidget {
  final dynamic enquiryId;

  const AdmissionDetailScreen({
    super.key,
    this.enquiryId,
  });

  @override
  State<AdmissionDetailScreen> createState() => _AdmissionDetailScreenState();
}

class _AdmissionDetailScreenState extends State<AdmissionDetailScreen> {
  late dynamic _id;

  @override
  void initState() {
    super.initState();
    _id = widget.enquiryId ?? Get.arguments;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_id != null) {
        final controller = Get.isRegistered<AdmissionEnquiryController>()
            ? Get.find<AdmissionEnquiryController>()
            : Get.put(AdmissionEnquiryController());
        controller.fetchAdmissionEnquiryDetail(_id);
      }
    });
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'approved':
      case 'admitted':
        return const Color(0xFF16A34A);
      case 'under_process':
      case 'processing':
        return const Color(0xFFEA580C);
      case 'rejected':
      case 'cancelled':
        return const Color(0xFFDC2626);
      case 'request_received':
      default:
        return AppColors.primary;
    }
  }

  void _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  void _showAddFollowupBottomSheet(BuildContext context, AdmissionEnquiryController controller) {
    final TextEditingController noteController = TextEditingController();

    Get.bottomSheet(
      Container(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.post_add_rounded, color: AppColors.primary, size: 20),
                      SizedBox(width: 8),
                      Text(
                        "Add Follow-up Note",
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20, color: Colors.grey),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: noteController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: "Enter follow-up details or notes here...",
                  hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Obx(() {
                return SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: controller.isAddingFollowup.value
                        ? null
                        : () async {
                            final text = noteController.text.trim();
                            if (text.isEmpty) {
                              Get.snackbar(
                                "Required",
                                "Please enter a follow-up note.",
                                backgroundColor: Colors.orange,
                                colorText: Colors.white,
                              );
                              return;
                            }
                            final success = await controller.addFollowupNote(_id, text);
                            if (success) {
                              Get.back();
                            }
                          },
                    icon: controller.isAddingFollowup.value
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.check_circle_outline_rounded, color: Colors.white, size: 18),
                    label: Text(
                      controller.isAddingFollowup.value ? "Saving..." : "Submit Follow-up",
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<AdmissionEnquiryController>()
        ? Get.find<AdmissionEnquiryController>()
        : Get.put(AdmissionEnquiryController());

    return Container(
      decoration: BoxDecoration(
        gradient: AppGradients.primary(
          begin: Alignment.topLeft,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: const AppTopBar(
          backgroundColor: Colors.transparent,
          title: "Enquiry Details",
          showBack: true,
          showDivider: false,
        ),
        floatingActionButton: FloatingActionButton.extended(
          heroTag: "add_followup_fab",
          onPressed: () => _showAddFollowupBottomSheet(context, controller),
          backgroundColor: AppColors.primary,
          icon: const Icon(Icons.add_comment_rounded, color: Colors.white, size: 18),
          label: const Text(
            "Add Follow-up",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
          ),
        ),
        body: SafeArea(
          child: Obx(() {
            if (controller.isDetailLoading.value) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            if (controller.detailErrorMessage.isNotEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.red.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.error_outline_rounded, size: 40, color: AppColors.red),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "Failed to load details",
                        style: AppTextStyles.h2.copyWith(color: AppColors.red, fontSize: 16),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        controller.detailErrorMessage.value,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey[700], fontSize: 13),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () {
                          if (_id != null) controller.fetchAdmissionEnquiryDetail(_id);
                        },
                        icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 18),
                        label: const Text("Retry", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            final data = controller.detailData.value;
            if (data == null) {
              return const Center(
                child: Text(
                  "No enquiry details found.",
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                if (_id != null) await controller.fetchAdmissionEnquiryDetail(_id);
              },
              color: AppColors.primary,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Column(
                  children: [
                    // Top Student Header Card
                    _buildHeaderCard(data),
                    const SizedBox(height: 10),

                    // Personal Information Card
                    _buildSectionCard(
                      title: "Personal Information",
                      icon: Icons.person_rounded,
                      children: [
                        _buildDetailRow(Icons.male_rounded, "Gender", data.gender?.capitalizeFirst),
                        _buildDetailRow(Icons.cake_outlined, "Date of Birth", data.dob),
                        _buildDetailRow(Icons.badge_outlined, "Aadhaar No", data.aadhaarNo),
                        _buildDetailRow(Icons.category_outlined, "Category", data.category),
                        _buildDetailRow(Icons.temple_hindu_outlined, "Religion", data.religion),
                        _buildDetailRow(Icons.groups_outlined, "Caste", data.caste),
                        _buildDetailRow(Icons.class_outlined, "Class Seeking", data.className),
                        _buildDetailRow(Icons.calendar_month_outlined, "Session Year", data.sessionYear),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Parents & Contact Info Card
                    _buildSectionCard(
                      title: "Parents & Contact Details",
                      icon: Icons.family_restroom_rounded,
                      children: [
                        _buildDetailRow(Icons.person_outline_rounded, "Father's Name", data.fatherName),
                        _buildContactRow("Father's Mobile", data.fatherMobile),
                        _buildDetailRow(Icons.work_outline_rounded, "Father's Occupation", data.fatherOccupation),
                        _buildDetailRow(Icons.school_outlined, "Father's Qualification", data.fatherQualification),
                        const Divider(height: 14, thickness: 0.6),
                        _buildDetailRow(Icons.person_outline_rounded, "Mother's Name", data.motherName),
                        _buildContactRow("Mother's Mobile", data.motherMobile),
                        _buildDetailRow(Icons.work_outline_rounded, "Mother's Occupation", data.motherOccupation),
                        _buildDetailRow(Icons.school_outlined, "Mother's Qualification", data.motherQualification),
                        const Divider(height: 14, thickness: 0.6),
                        _buildDetailRow(Icons.attach_money_rounded, "Family Income", data.familyIncome),
                        _buildContactRow("Alternate Contact", data.alternateContact),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Address Card
                    _buildSectionCard(
                      title: "Address & Location",
                      icon: Icons.location_on_rounded,
                      children: [
                        _buildDetailRow(Icons.home_outlined, "Address", data.address),
                        _buildDetailRow(Icons.map_outlined, "Locality", data.locality),
                        _buildDetailRow(Icons.location_city_outlined, "City", data.city),
                        _buildDetailRow(Icons.flag_outlined, "State", data.state),
                        _buildDetailRow(Icons.pin_drop_outlined, "Pincode", data.pincode),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Previous Academic Record Card
                    _buildSectionCard(
                      title: "Academic Background",
                      icon: Icons.school_rounded,
                      children: [
                        _buildDetailRow(Icons.account_balance_outlined, "Previous School", data.previousSchool),
                        _buildDetailRow(Icons.history_edu_outlined, "Last Class Attended", data.lastClassAttended),
                        _buildDetailRow(Icons.output_rounded, "Reason for Leaving", data.reasonForLeaving),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Other Info Card
                    _buildSectionCard(
                      title: "Remarks & Additional Info",
                      icon: Icons.info_outline_rounded,
                      children: [
                        _buildDetailRow(Icons.local_hospital_outlined, "Medical History", data.medicalHistory),
                        _buildDetailRow(Icons.favorite_border_rounded, "Interest Level", data.interestLevel),
                        _buildDetailRow(Icons.track_changes_rounded, "Follow-up Status", data.followUpStatus),
                        _buildDetailRow(Icons.escalator_warning_outlined, "Siblings Details", data.siblingsDetails),
                        _buildDetailRow(Icons.notes_rounded, "Remarks", data.remarks),
                        _buildDetailRow(Icons.person_pin_rounded, "Created By", data.createdBy),
                        _buildDetailRow(Icons.schedule_rounded, "Created At", data.createdAt),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Follow-ups History Timeline Section
                    _buildFollowupsCard(data.followups ?? []),

                    const SizedBox(height: 80),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildHeaderCard(AdmissionEnquiryDetailData data) {
    final statusColor = _getStatusColor(data.status);
    final String studentName = data.fullName?.isNotEmpty == true ? data.fullName! : "N/A";
    final String inquiryNo = data.inquiryNumber ?? "N/A";

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.08),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 56,
                    height: 56,
                    color: AppColors.primary.withValues(alpha: 0.08),
                    child: data.studentImageUrl != null && data.studentImageUrl!.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: data.studentImageUrl!,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => const Center(
                              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                            ),
                            errorWidget: (context, url, error) => const Icon(
                              Icons.person_rounded,
                              size: 32,
                              color: AppColors.primary,
                            ),
                          )
                        : Center(
                            child: Text(
                              studentName.isNotEmpty ? studentName[0].toUpperCase() : '?',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        studentName,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: AppColors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.confirmation_number_outlined, size: 14, color: AppColors.primary),
                          const SizedBox(width: 4),
                          Text(
                            inquiryNo,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: statusColor.withValues(alpha: 0.25),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    data.statusLabel ?? data.status ?? "Request Received",
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (data.sessionYear != null && data.sessionYear!.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      "Session: ${data.sessionYear!}",
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Colors.grey[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    final validChildren = children.where((child) => child is! SizedBox).toList();

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.08),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 17, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const Divider(height: 14, thickness: 0.6),
            ...validChildren,
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String? value) {
    final displayValue = (value != null && value.trim().isNotEmpty) ? value : "-";

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 14, color: Colors.grey[500]),
          const SizedBox(width: 8),
          SizedBox(
            width: 125,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              displayValue,
              style: TextStyle(
                fontSize: 12.5,
                color: displayValue == "-" ? Colors.grey[400] : Colors.grey[900],
                fontWeight: displayValue == "-" ? FontWeight.normal : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactRow(String label, String? phone) {
    final hasPhone = phone != null && phone.trim().isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(Icons.phone_outlined, size: 14, color: Colors.grey[500]),
          const SizedBox(width: 8),
          SizedBox(
            width: 125,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: hasPhone
                ? InkWell(
                    onTap: () => _makePhoneCall(phone),
                    borderRadius: BorderRadius.circular(6),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            phone,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF15803D),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: const BoxDecoration(
                              color: Color(0xFFDCFCE7),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.call, size: 11, color: Color(0xFF15803D)),
                          ),
                        ],
                      ),
                    ),
                  )
                : Text(
                    "-",
                    style: TextStyle(fontSize: 12.5, color: Colors.grey[400]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFollowupsCard(List<AdmissionEnquiryFollowup> followups) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.08),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.history_rounded, size: 17, color: AppColors.primary),
                    const SizedBox(width: 8),
                    const Text(
                      "Follow-ups History",
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        "${followups.length}",
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(height: 14, thickness: 0.6),
            if (followups.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  "No follow-ups recorded yet.",
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: followups.length,
                separatorBuilder: (context, index) => const Divider(height: 14, thickness: 0.5),
                itemBuilder: (context, index) {
                  final item = followups[index];
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 2),
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.notes_rounded, size: 13, color: AppColors.primary),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.note ?? "No note provided",
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.black,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                if (item.createdBy != null)
                                  Text(
                                    "By: ${item.createdBy!}",
                                    style: TextStyle(fontSize: 10.5, color: Colors.grey[600]),
                                  ),
                                if (item.createdAt != null)
                                  Text(
                                    item.createdAt!,
                                    style: TextStyle(fontSize: 10.5, color: Colors.grey[500]),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
