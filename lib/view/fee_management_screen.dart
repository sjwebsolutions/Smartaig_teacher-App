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
          title: "Fee Collection",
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
                      // Session Header Card
                      if (filterData.session != null)
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.primary.withValues(alpha: 0.08)),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.calendar_today_rounded, color: AppColors.primary, size: 16),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                "Academic Session: ${filterData.session}",
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13.5,
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Class Filter Dropdown
                      if (filterData.inchargeClasses != null && filterData.inchargeClasses!.isNotEmpty) ...[
                        _buildSectionTitle("SELECT CLASS"),
                        const SizedBox(height: 6),
                        _buildDropdownCard(
                          icon: Icons.school_rounded,
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<InchargeClassData>(
                              isExpanded: true,
                              value: controller.selectedClass.value,
                              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primary),
                              dropdownColor: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              items: filterData.inchargeClasses!.map((item) {
                                return DropdownMenuItem<InchargeClassData>(
                                  value: item,
                                  child: Text(item.displayName ?? item.className ?? "", style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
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

                      // Month Selection Dropdown
                      if (filterData.months != null && filterData.months!.isNotEmpty) ...[
                        _buildSectionTitle("SELECT MONTH"),
                        const SizedBox(height: 6),
                        _buildDropdownCard(
                          icon: Icons.date_range_rounded,
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<int>(
                              isExpanded: true,
                              value: controller.selectedMonthId.value,
                              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primary),
                              dropdownColor: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              items: filterData.months!.map((item) {
                                return DropdownMenuItem<int>(
                                  value: item.id,
                                  child: Text(item.displayName ?? item.monthName ?? "", style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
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

                      // Fee Mode & Status Filters
                      Row(
                        children: [
                          if (filterData.feeModes != null && filterData.feeModes!.isNotEmpty)
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildSectionTitle("FEE MODE"),
                                  const SizedBox(height: 6),
                                  _buildDropdownCard(
                                    icon: Icons.payment_rounded,
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        isExpanded: true,
                                        value: controller.selectedFeeMode.value,
                                        icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primary),
                                        dropdownColor: Colors.white,
                                        borderRadius: BorderRadius.circular(14),
                                        items: filterData.feeModes!.map((item) {
                                          return DropdownMenuItem<String>(
                                            value: item.value,
                                            child: Text(item.label ?? "", style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                                          );
                                        }).toList(),
                                        onChanged: (val) {
                                          controller.selectedFeeMode.value = val;
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (filterData.feeModes != null && filterData.balanceStatuses != null)
                            const SizedBox(width: 10),
                          if (filterData.balanceStatuses != null && filterData.balanceStatuses!.isNotEmpty)
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildSectionTitle("STATUS"),
                                  const SizedBox(height: 6),
                                  _buildDropdownCard(
                                    icon: Icons.filter_alt_rounded,
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        isExpanded: true,
                                        value: controller.selectedBalanceStatus.value,
                                        icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primary),
                                        dropdownColor: Colors.white,
                                        borderRadius: BorderRadius.circular(14),
                                        items: filterData.balanceStatuses!.map((item) {
                                          return DropdownMenuItem<String>(
                                            value: item.value,
                                            child: Text(item.label ?? "", style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                                          );
                                        }).toList(),
                                        onChanged: (val) {
                                          controller.selectedBalanceStatus.value = val;
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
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
                      final summary = reportData?.summary;
                      final students = controller.filteredStudents;

                      if (reportData == null) {
                        return _buildEmptyState();
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Summary Card
                          if (summary != null) ...[
                            _buildSummaryCard(summary),
                            const SizedBox(height: 14),
                          ],

                          // Instant Search Bar
                          Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.primary.withValues(alpha: 0.12)),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withValues(alpha: 0.04),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: TextField(
                              onChanged: (val) {
                                controller.searchQuery.value = val;
                              },
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                              decoration: InputDecoration(
                                hintText: "Search student name, roll no, adm no...",
                                hintStyle: TextStyle(fontSize: 12.5, color: Colors.grey.shade400),
                                prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary, size: 18),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              ),
                            ),
                          ),

                          // Student List Header
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Student Fees List",
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  "${students.length} Students",
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),

                          if (students.isEmpty)
                            _buildEmptyState()
                          else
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

  Widget _buildDropdownCard({required IconData icon, required Widget child}) {
    return Container(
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
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppColors.primary, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(child: child),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(FeeSummaryData summary) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.15), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2C3E75), Color(0xFF19244D)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.25),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(Icons.analytics_rounded, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              const Text(
                "FEE COLLECTION SUMMARY",
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primary,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _buildSummaryHeroBox("Total Students", "${summary.totalStudents ?? 0}", AppColors.primary, AppColors.primary.withValues(alpha: 0.06), AppColors.primary.withValues(alpha: 0.15)),
              const SizedBox(width: 8),
              _buildSummaryHeroBox("Due Students", "${summary.dueStudentsCount ?? 0}", Colors.orange.shade800, Colors.orange.shade50, Colors.orange.shade200),
              const SizedBox(width: 8),
              _buildSummaryHeroBox("Cleared", "${summary.clearedStudentsCount ?? 0}", const Color(0xFF059669), const Color(0xFFECFDF5), const Color(0xFFA7F3D0)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildSummaryHeroBox("Total Fees", "₹${summary.totalFees ?? 0}", AppColors.primary, AppColors.primary.withValues(alpha: 0.06), AppColors.primary.withValues(alpha: 0.15)),
              const SizedBox(width: 8),
              _buildSummaryHeroBox("Paid Amount", "₹${summary.totalPaid ?? 0}", const Color(0xFF059669), const Color(0xFFECFDF5), const Color(0xFFA7F3D0)),
              const SizedBox(width: 8),
              _buildSummaryHeroBox("Balance Due", "₹${summary.totalBalance ?? 0}", const Color(0xFFE11D48), const Color(0xFFFFF1F2), const Color(0xFFFECDD3)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryHeroBox(String label, String value, Color textColor, Color bgColor, Color borderColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 1.2),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 9.5,
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w900,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentFeeCard(BuildContext context, FeeStudentData student) {
    final bool isCleared = student.isCleared ?? false;
    final Color statusColor = isCleared ? const Color(0xFF059669) : const Color(0xFFE11D48);
    final Color statusBg = isCleared ? const Color(0xFFECFDF5) : const Color(0xFFFFF1F2);

    return GestureDetector(
      onTap: () {
        Get.toNamed('/studentFeeDetail', arguments: {
          'studentId': student.studentId,
          'studentName': student.studentName,
        });
      },
      child: Container(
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
