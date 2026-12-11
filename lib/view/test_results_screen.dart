import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controller/entrance_test_evaluations_controller.dart';
import '../models/entrance_test_evaluations_model.dart';
import '../themes/appColors_&_styles/app_Colors.dart';
import '../themes/app_bar/app_top_bar.dart';

class TestResultsScreen extends StatelessWidget {
  const TestResultsScreen({super.key});

  String _formatDateTime(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return "N/A";
    try {
      final dt = DateTime.parse(dateStr).toLocal();
      return DateFormat('dd MMM yyyy, hh:mm a').format(dt);
    } catch (_) {
      return dateStr;
    }
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'completed':
      case 'locked':
      case 'evaluated':
      case 'passed':
        return const Color(0xFF16A34A);
      case 'draft':
      case 'in_progress':
        return const Color(0xFF0284C7);
      case 'failed':
      case 'rejected':
        return const Color(0xFFDC2626);
      case 'pending':
      default:
        return const Color(0xFFD97706);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<EntranceTestEvaluationsController>()
        ? Get.find<EntranceTestEvaluationsController>()
        : Get.put(EntranceTestEvaluationsController());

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
          title: "Test Results",
          showBack: true,
          showDivider: false,
        ),
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            );
          }

          if (controller.errorMessage.value.isNotEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.red.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.error_outline_rounded,
                        color: AppColors.red,
                        size: 40,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      "Failed to Load Test Results",
                      style: TextStyle(
                        color: AppColors.red,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      controller.errorMessage.value,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF475569),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton.icon(
                      onPressed: () => controller.fetchEvaluations(),
                      icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 18),
                      label: const Text(
                        "Retry",
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final summary = controller.summary;
          final candidates = controller.candidatesList;

          return SafeArea(
            child: Column(
              children: [
                // Top Fixed Summary Card
                if (summary != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    child: _buildSummaryCard(summary),
                  ),

                const SizedBox(height: 4),

                // Candidates List
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () => controller.fetchEvaluations(isRefresh: true),
                    color: AppColors.primary,
                    child: candidates.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              const SizedBox(height: 60),
                              Center(
                                child: Container(
                                  width: double.infinity,
                                  margin: const EdgeInsets.symmetric(horizontal: 14),
                                  padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.08)),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.primary.withValues(alpha: 0.02),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary.withValues(alpha: 0.06),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.assignment_late_outlined,
                                          size: 34,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      const Text(
                                        "No Test Results Found",
                                        style: TextStyle(
                                          color: Color(0xFF0F172A),
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      const Text(
                                        "There are currently no submitted test evaluations.",
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Color(0xFF64748B),
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            itemCount: candidates.length,
                            itemBuilder: (context, index) {
                              final item = candidates[index];
                              return _buildCandidateCard(context, item);
                            },
                          ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildSummaryCard(EntranceTestEvaluationSummary summary) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildSummaryStatItem(
              label: "Total",
              value: "${summary.total ?? 0}",
              icon: Icons.assignment_rounded,
              color: AppColors.primary,
            ),
          ),
          Container(height: 38, width: 1, color: const Color(0xFFF1F5F9)),
          Expanded(
            child: _buildSummaryStatItem(
              label: "Pending",
              value: "${summary.pending ?? 0}",
              icon: Icons.hourglass_top_rounded,
              color: const Color(0xFFD97706),
            ),
          ),
          Container(height: 38, width: 1, color: const Color(0xFFF1F5F9)),
          Expanded(
            child: _buildSummaryStatItem(
              label: "Draft",
              value: "${summary.draft ?? 0}",
              icon: Icons.edit_note_rounded,
              color: const Color(0xFF0284C7),
            ),
          ),
          Container(height: 38, width: 1, color: const Color(0xFFF1F5F9)),
          Expanded(
            child: _buildSummaryStatItem(
              label: "Evaluated",
              value: "${summary.locked ?? 0}",
              icon: Icons.check_circle_rounded,
              color: const Color(0xFF16A34A),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryStatItem({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 16, color: color),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 12.5,
            fontWeight: FontWeight.bold,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF64748B),
            fontSize: 10.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildCandidateCard(
    BuildContext context,
    EntranceTestEvaluationCandidate item,
  ) {
    final statusColor = _getStatusColor(item.evaluationStatus ?? item.resultStatus);
    final String statusText = (item.evaluationStatus ?? item.resultStatus ?? "PENDING")
        .replaceAll('_', ' ')
        .toUpperCase();

    return GestureDetector(
      onTap: () {
        if (item.registrationId != null) {
          Get.toNamed('/testEvaluationForm', arguments: item.registrationId);
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.08), width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Candidate Full Name + Evaluation Status Badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.fullName?.isNotEmpty == true ? item.fullName! : "N/A",
                      style: const TextStyle(
                        color: Color(0xFF0F172A),
                        fontSize: 15.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (item.className != null && item.className!.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: const Color(0xFFBFDBFE)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.school_outlined, size: 12, color: Color(0xFF1D4ED8)),
                                const SizedBox(width: 4),
                                Text(
                                  item.className!,
                                  style: const TextStyle(
                                    color: Color(0xFF1D4ED8),
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (item.streamName != null && item.streamName!.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3E8FF),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: const Color(0xFFE9D5FF)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.menu_book_rounded, size: 12, color: Color(0xFF7E22CE)),
                                const SizedBox(width: 4),
                                Text(
                                  item.streamName!,
                                  style: const TextStyle(
                                    color: Color(0xFF7E22CE),
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Status Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(
                    color: statusColor.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Ref Number & Session Banner
          if (item.refNumber != null && item.refNumber!.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F9FF),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFBAE6FD)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.tag_rounded, size: 15, color: Color(0xFF0369A1)),
                      const SizedBox(width: 4),
                      Text(
                        "Ref: ${item.refNumber!}",
                        style: const TextStyle(
                          color: Color(0xFF0369A1),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  if (item.sessionYear != null && item.sessionYear!.isNotEmpty)
                    Text(
                      "Session: ${item.sessionYear!}",
                      style: const TextStyle(
                        color: Color(0xFF0284C7),
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ),
          ],

          // Details Box (Father Name, Test Mode, Attempt No, Marks)
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFF1F5F9)),
            ),
            child: Column(
              children: [
                if (item.fatherName != null && item.fatherName!.isNotEmpty)
                  _buildDetailRow(
                    icon: Icons.person_outline_rounded,
                    label: "Father Name",
                    value: item.fatherName!,
                  ),
                if (item.testMode != null || item.attemptNo != null) ...[
                  if (item.fatherName != null && item.fatherName!.isNotEmpty) const SizedBox(height: 6),
                  _buildDetailRow(
                    icon: Icons.laptop_mac_rounded,
                    label: "Test Mode",
                    value: "${(item.testMode ?? 'online').toUpperCase()} (Attempt #${item.attemptNo ?? 1})",
                  ),
                ],
                if (item.grandTotalMarks != null && item.grandMaxMarks != null) ...[
                  const SizedBox(height: 6),
                  _buildDetailRow(
                    icon: Icons.grade_rounded,
                    label: "Marks Obtained",
                    value: "${item.grandTotalMarks} / ${item.grandMaxMarks}${item.percentage != null ? ' (${item.percentage}%)' : ''}",
                  ),
                ],
              ],
            ),
          ),

          // Footer Row: Submitted At Timestamp
          if (item.submittedAt != null && item.submittedAt!.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Divider(height: 1, thickness: 0.7, color: Color(0xFFF1F5F9)),
            ),
            Row(
              children: [
                const Icon(Icons.access_time_rounded, size: 14, color: Color(0xFF64748B)),
                const SizedBox(width: 5),
                Text(
                  "Submitted: ${_formatDateTime(item.submittedAt)}",
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    ),
  );
}

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 14, color: const Color(0xFF64748B)),
        const SizedBox(width: 6),
        Text(
          "$label: ",
          style: const TextStyle(
            color: Color(0xFF64748B),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: Color(0xFF334155),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
