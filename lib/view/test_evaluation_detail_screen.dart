import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controller/entrance_test_evaluation_detail_controller.dart';
import '../models/entrance_test_evaluation_detail_model.dart';
import '../themes/appColors_&_styles/app_Colors.dart';
import '../themes/app_bar/app_top_bar.dart';

class TestEvaluationDetailScreen extends StatelessWidget {
  const TestEvaluationDetailScreen({super.key});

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

  String _getInitials(String? name) {
    if (name == null || name.trim().isEmpty) return "?";
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<EntranceTestEvaluationDetailController>()
        ? Get.find<EntranceTestEvaluationDetailController>()
        : Get.put(EntranceTestEvaluationDetailController());

    return Scaffold(
      backgroundColor: const Color(0xFFEBF5F7),
      appBar: const AppTopBar(
        backgroundColor: Colors.transparent,
        title: "Evaluation Details",
        showBack: true,
        showDivider: false,
      ),
        floatingActionButton: Obx(() {
          final canEdit = controller.permissions?.canEdit ?? true;
          final isLocked = controller.permissions?.isLocked ?? false;
          if (!canEdit || isLocked) return const SizedBox.shrink();

          return FloatingActionButton.extended(
            heroTag: "detail_evaluate_fab",
            onPressed: () {
              if (controller.registrationId != null) {
                Get.toNamed('/testEvaluationForm', arguments: controller.registrationId);
              }
            },
            backgroundColor: AppColors.primary,
            icon: const Icon(Icons.edit_note_rounded, color: Colors.white, size: 22),
            label: const Text(
              "Evaluate Test",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13.5,
              ),
            ),
          );
        }),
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
                      padding: const EdgeInsets.all(16),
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
                      "Failed to Load Evaluation Details",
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
                      onPressed: () => controller.fetchEvaluationDetail(controller.registrationId),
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

          final data = controller.detailData;
          if (data == null) {
            return const Center(
              child: Text(
                "No evaluation details available",
                style: TextStyle(color: Color(0xFF0F172A), fontSize: 15, fontWeight: FontWeight.w600),
              ),
            );
          }

          final candidate = data.candidate;
          final evaluation = data.evaluation;
          final config = data.config;
          final questions = data.questions ?? [];

          return SafeArea(
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Candidate Info Header Card (Name, Class, Square Image)
                  if (candidate != null) _buildCandidateCard(candidate),

                  const SizedBox(height: 12),

                  // Evaluation Summary Stats Card
                  if (evaluation != null || config != null)
                    _buildEvaluationSummaryCard(evaluation, config),

                  const SizedBox(height: 16),

                  // Section Title: Questions
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.quiz_rounded, size: 18, color: AppColors.primary),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        "Questions & Answers",
                        style: TextStyle(
                          color: Color(0xFF0F172A),
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          "${questions.length}",
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // Questions List
                  if (questions.isEmpty)
                    _buildEmptyCard("No questions found for this test evaluation")
                  else
                    ...questions.asMap().entries.map((entry) => _buildQuestionCard(entry.key + 1, entry.value)),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        }),
      );
  }

  // Header Card with Student Name, Class, and Square Image
  Widget _buildCandidateCard(EvaluationCandidateInfo candidate) {
    final String candidateName = candidate.fullName?.isNotEmpty == true ? candidate.fullName! : "Candidate";
    final String initials = _getInitials(candidateName);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          // Candidate Photo / Avatar (Square Shape)
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.85),
                    AppColors.primary,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.15), width: 1),
              ),
              child: (candidate.studentImage != null && candidate.studentImage!.isNotEmpty)
                  ? CachedNetworkImage(
                      imageUrl: candidate.studentImage!,
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Center(
                        child: Text(
                          initials,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      errorWidget: (context, url, err) => Center(
                        child: Text(
                          initials,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    )
                  : Center(
                      child: Text(
                        initials,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 14),

          // Name and Class Tag
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  candidateName,
                  style: const TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 16.5,
                    fontWeight: FontWeight.bold,
                    height: 1.25,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    if (candidate.className != null && candidate.className!.isNotEmpty)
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
                            const Icon(Icons.school_outlined, size: 13, color: Color(0xFF1D4ED8)),
                            const SizedBox(width: 4),
                            Text(
                              candidate.className!,
                              style: const TextStyle(
                                color: Color(0xFF1D4ED8),
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (candidate.streamName != null && candidate.streamName!.isNotEmpty)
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
                            const Icon(Icons.menu_book_rounded, size: 13, color: Color(0xFF7E22CE)),
                            const SizedBox(width: 4),
                            Text(
                              candidate.streamName!,
                              style: const TextStyle(
                                color: Color(0xFF7E22CE),
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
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
        ],
      ),
    );
  }

  Widget _buildEvaluationSummaryCard(EvaluationInfo? eval, EvaluationConfig? config) {
    final statusColor = _getStatusColor(eval?.evaluationStatus ?? eval?.resultStatus);
    final String statusText = (eval?.evaluationStatus ?? eval?.resultStatus ?? "DRAFT")
        .replaceAll('_', ' ')
        .toUpperCase();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.assessment_rounded, size: 18, color: AppColors.primary),
                  SizedBox(width: 6),
                  Text(
                    "Evaluation Marks & Score",
                    style: TextStyle(
                      color: Color(0xFF0F172A),
                      fontSize: 14.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildScoreStat(
                  label: "Written Score",
                  score: "${eval?.writtenAwardedTotal ?? 0} / ${config?.writtenMaxMarks ?? 0}",
                  color: const Color(0xFF4338CA),
                ),
              ),
              Container(height: 36, width: 1, color: const Color(0xFFF1F5F9)),
              Expanded(
                child: _buildScoreStat(
                  label: "Grand Total",
                  score: "${eval?.grandTotalMarks ?? 0} / ${config?.grandMaxMarks ?? 0}",
                  color: const Color(0xFF059669),
                ),
              ),
              Container(height: 36, width: 1, color: const Color(0xFFF1F5F9)),
              Expanded(
                child: _buildScoreStat(
                  label: "Percentage",
                  score: "${eval?.percentage ?? 0}%",
                  color: const Color(0xFF0284C7),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildScoreStat({
    required String label,
    required String score,
    required Color color,
  }) {
    return Column(
      children: [
        Text(
          score,
          style: TextStyle(
            color: color,
            fontSize: 14.5,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF64748B),
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionCard(int qIndex, EvaluationQuestionItem q) {
    final bool isCorrect = q.systemIsCorrect == true;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section & Question Header
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  "Q$qIndex",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (q.sectionTitle != null && q.sectionTitle!.isNotEmpty) ...[
                          Text(
                            q.sectionTitle!,
                            style: const TextStyle(
                              color: Color(0xFF0284C7),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        if (q.subjectName != null && q.subjectName!.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              q.subjectName!,
                              style: const TextStyle(
                                color: Color(0xFF475569),
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      q.questionText ?? "No question text",
                      style: const TextStyle(
                        color: Color(0xFF0F172A),
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Text(
                  "Max: ${q.maxMarks ?? 0}",
                  style: const TextStyle(
                    color: Color(0xFF475569),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          // Render Options if available (MCQ)
          if (q.options != null && q.options!.isNotEmpty) _buildOptionsList(q),

          const SizedBox(height: 10),

          // Student Answer Box
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFF1F5F9)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Student Answer:",
                  style: TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _extractStudentAnswer(q.studentAnswer),
                  style: const TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // Answer Key / Correct Answer Summary Box
          if (q.answerKeySummary != null && q.answerKeySummary!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFBBF7D0)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_outline_rounded, size: 15, color: Color(0xFF16A34A)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      q.answerKeySummary!,
                      style: const TextStyle(
                        color: Color(0xFF15803D),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Marks Awarded / Suggested Footer
          if (q.systemSuggestedMarks != null || q.teacherAwardedMarks != null || q.systemIsCorrect != null) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Divider(height: 1, thickness: 0.7, color: Color(0xFFF1F5F9)),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (q.systemIsCorrect != null)
                  Row(
                    children: [
                      Icon(
                        isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
                        size: 16,
                        color: isCorrect ? const Color(0xFF16A34A) : AppColors.red,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isCorrect ? "Correct" : "Incorrect",
                        style: TextStyle(
                          color: isCorrect ? const Color(0xFF16A34A) : AppColors.red,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                if (q.systemSuggestedMarks != null)
                  Text(
                    "Suggested Marks: ${q.systemSuggestedMarks} / ${q.maxMarks ?? 0}",
                    style: const TextStyle(
                      color: Color(0xFF0F172A),
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ],

          if (q.answeredAt != null && q.answeredAt!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.access_time_rounded, size: 12, color: Color(0xFF64748B)),
                const SizedBox(width: 4),
                Text(
                  "Answered: ${_formatDateTime(q.answeredAt)}",
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOptionsList(EvaluationQuestionItem q) {
    if (q.options == null || q.options!.isEmpty) return const SizedBox.shrink();

    final studentSelected = _extractSelectedOptionKey(q.studentAnswer);
    final correctKey = _extractCorrectOptionKey(q.answerKey);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        ...q.options!.map((opt) {
          if (opt is! Map) return const SizedBox.shrink();
          final key = "${opt['key'] ?? ''}";
          final text = "${opt['text'] ?? ''}";

          final isStudentChoice = key.toUpperCase() == studentSelected.toUpperCase();
          final isCorrectOption = key.toUpperCase() == correctKey.toUpperCase();

          Color bgColor = const Color(0xFFF8FAFC);
          Color borderColor = const Color(0xFFE2E8F0);
          Color textColor = const Color(0xFF334155);

          if (isCorrectOption) {
            bgColor = const Color(0xFFF0FDF4);
            borderColor = const Color(0xFF86EFAC);
            textColor = const Color(0xFF15803D);
          } else if (isStudentChoice && !isCorrectOption) {
            bgColor = const Color(0xFFFEF2F2);
            borderColor = const Color(0xFFFCA5A5);
            textColor = const Color(0xFFB91C1C);
          }

          return Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: isCorrectOption
                        ? const Color(0xFF16A34A)
                        : (isStudentChoice ? const Color(0xFFDC2626) : Colors.grey.shade300),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      key,
                      style: TextStyle(
                        color: (isCorrectOption || isStudentChoice) ? Colors.white : const Color(0xFF475569),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 13,
                      fontWeight: (isCorrectOption || isStudentChoice) ? FontWeight.bold : FontWeight.w500,
                    ),
                  ),
                ),
                if (isCorrectOption)
                  const Icon(Icons.check_circle_rounded, size: 16, color: Color(0xFF16A34A))
                else if (isStudentChoice)
                  const Icon(Icons.cancel_rounded, size: 16, color: Color(0xFFDC2626)),
              ],
            ),
          );
        }),
      ],
    );
  }

  String _extractStudentAnswer(dynamic answerObj) {
    if (answerObj == null) return "Not Answered";
    if (answerObj is Map) {
      if (answerObj['answer_text'] != null) return "${answerObj['answer_text']}";
      if (answerObj['selected_option'] != null) return "Option ${answerObj['selected_option']}";
      if (answerObj['selected_answer'] != null) return "${answerObj['selected_answer']}";
    }
    return answerObj.toString();
  }

  String _extractSelectedOptionKey(dynamic answerObj) {
    if (answerObj is Map && answerObj['selected_option'] != null) {
      return "${answerObj['selected_option']}";
    }
    return "";
  }

  String _extractCorrectOptionKey(dynamic answerKeyObj) {
    if (answerKeyObj is Map && answerKeyObj['correct_option'] != null) {
      return "${answerKeyObj['correct_option']}";
    }
    return "";
  }

  Widget _buildEmptyCard(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Center(
        child: Text(
          message,
          style: const TextStyle(color: Color(0xFF64748B), fontSize: 13.5),
        ),
      ),
    );
  }
}
