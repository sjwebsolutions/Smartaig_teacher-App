import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/fee_controller.dart';
import '../models/fee_filter_model.dart';
import '../models/fee_report_model.dart';
import '../themes/appColors_&_styles/app_Colors.dart';
import '../themes/app_bar/app_top_bar.dart';

class FeeManagementScreen extends GetView<FeeController> {
  const FeeManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
          title: "FEE COLLECTION",
          backgroundColor: Colors.transparent,
          showBack: true,
          showDivider: false,
        ),
        body: SafeArea(
          child: Obx(() {
            if (controller.isLoading.value) {
              return const Center(child: CircularProgressIndicator(color: AppColors.primary));
            }

            final filterData = controller.feeFilters.value?.data;

            return RefreshIndicator(
              onRefresh: () async {
                await controller.fetchFeeFilters(showLoading: false);
                await controller.fetchFeeReport();
              },
              color: AppColors.primary,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (filterData != null) ...[
                      // Class Filter Dropdown
                      _buildClassDropdown(filterData),

                      // Select Section Dropdown
                      _buildSectionDropdown(filterData),

                      // Select Month Dropdown
                      _buildMonthDropdown(filterData),
                    ],

                    // Report Content Area
                    Obx(() {
                      if (controller.isReportLoading.value) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 40),
                          child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
                        );
                      }

                      final reportData = controller.feeReport.value?.data;
                      final students = controller.filteredStudents;

                      if (reportData == null || students.isEmpty) {
                        return _buildEmptyState();
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 6),
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: students.length,
                            separatorBuilder: (context, index) => const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final student = students[index];
                              return _buildStudentFeeCard(context, student);
                            },
                          ),
                          const SizedBox(height: 20),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildClassDropdown(FeeFilterData filterData) {
    final List<InchargeClassData?> classItems = [
      null, // "All Classes"
      if (filterData.inchargeClasses != null) ...filterData.inchargeClasses!,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.12), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<InchargeClassData?>(
              isExpanded: true,
              value: classItems.contains(controller.selectedClass.value)
                  ? controller.selectedClass.value
                  : null,
              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primary),
              dropdownColor: Colors.white,
              borderRadius: BorderRadius.circular(14),
              items: classItems.map((item) {
                return DropdownMenuItem<InchargeClassData?>(
                  value: item,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(Icons.school_rounded, color: AppColors.primary, size: 16),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          item == null ? "All Classes" : (item.displayName ?? item.className ?? ""),
                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: Colors.black87),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (val) {
                controller.selectedClass.value = val;
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildSectionDropdown(FeeFilterData filterData) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("SELECT SECTION"),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.12), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: "All Sections",
              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primary),
              dropdownColor: Colors.white,
              borderRadius: BorderRadius.circular(14),
              items: const [
                DropdownMenuItem<String>(
                  value: "All Sections",
                  child: Row(
                    children: [
                      Icon(Icons.grid_view_rounded, color: Color(0xFF059669), size: 18),
                      SizedBox(width: 10),
                      Text("All Sections", style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: Colors.black87)),
                    ],
                  ),
                ),
              ],
              onChanged: (val) {},
            ),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildMonthDropdown(FeeFilterData filterData) {
    final yearStr = filterData.session?.split('-').first.trim() ?? "2026";
    final nextYearStr = (int.tryParse(yearStr) != null ? int.parse(yearStr) + 1 : 2027).toString();

    final List<Map<String, dynamic>> monthOptions = [
      {"id": null, "label": "Till Date (Default)"},
      {"id": -1, "label": "All Months"},
    ];

    if (filterData.months != null && filterData.months!.isNotEmpty) {
      for (var m in filterData.months!) {
        monthOptions.add({
          "id": m.id,
          "label": m.displayName ?? m.monthName ?? "Month ${m.id}",
        });
      }
    } else {
      monthOptions.addAll([
        {"id": 4, "label": "April $yearStr"},
        {"id": 5, "label": "May $yearStr"},
        {"id": 6, "label": "June $yearStr"},
        {"id": 7, "label": "July $yearStr"},
        {"id": 8, "label": "August $yearStr"},
        {"id": 9, "label": "September $yearStr"},
        {"id": 10, "label": "October $yearStr"},
        {"id": 11, "label": "November $yearStr"},
        {"id": 12, "label": "December $yearStr"},
        {"id": 1, "label": "January $nextYearStr"},
        {"id": 2, "label": "February $nextYearStr"},
        {"id": 3, "label": "March $nextYearStr"},
      ]);
    }

    final currentSelected = controller.selectedMonthId.value;
    final bool isValidSelected = monthOptions.any((opt) => opt["id"] == currentSelected);
    final int? dropdownValue = isValidSelected ? currentSelected : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("SELECT MONTH"),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.12), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int?>(
              isExpanded: true,
              value: dropdownValue,
              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primary),
              dropdownColor: Colors.white,
              borderRadius: BorderRadius.circular(14),
              items: monthOptions.map((opt) {
                return DropdownMenuItem<int?>(
                  value: opt["id"] as int?,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF7ED),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(
                          Icons.calendar_today_rounded,
                          color: Color(0xFFEA580C),
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          opt["label"] as String,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (val) {
                controller.selectedMonthId.value = val;
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 10.5,
        fontWeight: FontWeight.w800,
        color: AppColors.primary.withValues(alpha: 0.7),
        letterSpacing: 1.1,
      ),
    );
  }

  Widget _buildStudentFeeCard(BuildContext context, FeeStudentData student) {
    final bool isCleared = student.isCleared ?? false;
    final Color statusColor = isCleared ? const Color(0xFF059669) : const Color(0xFFE11D48);
    final Color statusBg = isCleared ? const Color(0xFFECFDF5) : const Color(0xFFFFF1F2);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Square Box Profile Icon
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.person_rounded, color: AppColors.primary, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student.studentName ?? "Student Name",
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    if (student.fatherName != null && student.fatherName!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        "Father: ${student.fatherName}",
                        style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                ),
                child: Text(
                  isCleared ? "CLEARED" : "DUE",
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (student.admissionNumber != null && student.admissionNumber!.isNotEmpty)
                _buildChipInfo("Adm No: ${student.admissionNumber}"),
              if (student.rollNo != null && student.rollNo!.isNotEmpty) ...[
                const SizedBox(width: 6),
                _buildChipInfo("Roll No: ${student.rollNo}"),
              ],
              if (student.feeModeLabel != null && student.feeModeLabel!.isNotEmpty) ...[
                const SizedBox(width: 6),
                _buildChipInfo(student.feeModeLabel!),
              ],
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildFeeStripItem("Total Fees", "₹${student.totalFees ?? 0}", AppColors.primary, AppColors.primary.withValues(alpha: 0.05)),
              _buildFeeStripItem("Paid", "₹${student.paidAmount ?? 0}", const Color(0xFF059669), const Color(0xFFECFDF5)),
              _buildFeeStripItem("Balance", "₹${student.balance ?? 0}", const Color(0xFFE11D48), const Color(0xFFFFF1F2)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChipInfo(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 10.5, color: Colors.grey.shade700, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildFeeStripItem(String label, String value, Color textColor, Color bgColor) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(label, style: TextStyle(fontSize: 9.5, color: Colors.grey.shade600, fontWeight: FontWeight.w500)),
            const SizedBox(height: 2),
            Text(value, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textColor)),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 30),
          Icon(
            Icons.account_balance_wallet_outlined,
            size: 60,
            color: AppColors.primary.withValues(alpha: 0.4),
          ),
          const SizedBox(height: 16),
          const Text(
            "No Fee Details Found",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              "Fee collection details will be displayed here.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.primary.withValues(alpha: 0.6),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
