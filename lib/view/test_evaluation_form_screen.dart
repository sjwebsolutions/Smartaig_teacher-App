import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../controller/entrance_test_evaluation_detail_controller.dart';
import '../controller/entrance_test_evaluations_controller.dart';
import '../models/entrance_test_evaluation_detail_model.dart';
import '../themes/appColors_&_styles/app_Colors.dart';
import '../themes/app_bar/app_top_bar.dart';
import '../utils/app_snackbar.dart';

class TestEvaluationFormScreen extends StatefulWidget {
  const TestEvaluationFormScreen({super.key});

  @override
  State<TestEvaluationFormScreen> createState() => _TestEvaluationFormScreenState();
}

class _TestEvaluationFormScreenState extends State<TestEvaluationFormScreen> {
  late final TextEditingController _oralMarksController;
  late final TextEditingController _oralRemarksController;
  late final TextEditingController _handwritingMarksController;
  late final TextEditingController _overallRemarksController;
  final Map<int, TextEditingController> _questionMarksControllers = {};
  final Map<int, TextEditingController> _questionRemarksControllers = {};
  bool _initializedControllers = false;

  @override
  void initState() {
    super.initState();
    _oralMarksController = TextEditingController();
    _oralRemarksController = TextEditingController();
    _handwritingMarksController = TextEditingController();
    _overallRemarksController = TextEditingController();
  }

  @override
  void dispose() {
    _oralMarksController.dispose();
    _oralRemarksController.dispose();
    _handwritingMarksController.dispose();
    _overallRemarksController.dispose();
    for (var c in _questionMarksControllers.values) {
      c.dispose();
    }
    for (var c in _questionRemarksControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _initControllersFromData(EntranceTestEvaluationDetailController controller) {
    if (_initializedControllers) return;
    if (controller.detailData != null) {
      _oralMarksController.text = controller.oralMarks.value;
      _oralRemarksController.text = controller.oralRemarks.value;
      _handwritingMarksController.text = controller.handwritingMarks.value;
      _overallRemarksController.text = controller.overallRemarks.value;

      for (var q in controller.questions) {
        if (q.id != null) {
          final mVal = controller.questionMarksMap[q.id!] ?? "";
          final rVal = controller.questionRemarksMap[q.id!] ?? "";
          _questionMarksControllers[q.id!] = TextEditingController(text: mVal);
          _questionRemarksControllers[q.id!] = TextEditingController(text: rVal);
        }
      }
      _initializedControllers = true;
    }
  }

  Future<void> _pickHandwritingImage(EntranceTestEvaluationDetailController controller) async {
    if (controller.isEvaluationLocked) return;
    final ImagePicker picker = ImagePicker();
    final XFile? file = await picker.pickImage(source: ImageSource.gallery);
    if (file != null) {
      controller.handwritingSamplePath.value = file.path;
      controller.removeHandwritingSample.value = false;
    }
  }

  void _handleMarksInput({
    required String rawValue,
    required num maxMarks,
    required TextEditingController textController,
    required Function(String cleanValue) onValidValue,
  }) {
    String clean = rawValue.replaceAll(RegExp(r'[^0-9.]'), '');
    if (clean.split('.').length > 2) {
      clean = clean.substring(0, clean.lastIndexOf('.'));
    }

    if (clean.isNotEmpty) {
      final num? parsed = num.tryParse(clean);
      if (parsed != null && parsed > maxMarks) {
        clean = "$maxMarks";
        AppSnackBar.error("Marks cannot exceed $maxMarks");
      }
    }

    if (clean != rawValue) {
      textController.value = TextEditingValue(
        text: clean,
        selection: TextSelection.collapsed(offset: clean.length),
      );
    }

    onValidValue(clean);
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
          title: "Entrance Test Evaluation",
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
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.red.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.error_outline_rounded, color: AppColors.red, size: 40),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      controller.errorMessage.value,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFF475569), fontSize: 13),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => controller.fetchEvaluationDetail(controller.registrationId),
                      icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 18),
                      label: const Text("Retry", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
                "No candidate data available",
                style: TextStyle(color: Color(0xFF0F172A), fontSize: 15, fontWeight: FontWeight.w600),
              ),
            );
          }

          _initControllersFromData(controller);

          final candidate = data.candidate;
          final config = data.config;
          final questions = data.questions ?? [];
          final bool isLocked = controller.isEvaluationLocked;

          return SafeArea(
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Candidate Info Header Card (Name, Class, Square Image)
                  if (candidate != null) _buildCandidateHeader(candidate, isLocked: isLocked),

                  const SizedBox(height: 12),

                  // Action Mode Selector (Draft vs Lock)
                  _buildActionSelector(controller, isLocked: isLocked),

                  const SizedBox(height: 12),

                  // Oral Interview Section (if enabled)
                  if (config?.oralEnabled == true)
                    _buildOralInterviewCard(controller, config?.oralMaxMarks ?? 10, isLocked: isLocked),

                  // Handwriting Section (if enabled)
                  if (config?.handwritingEnabled == true)
                    _buildHandwritingCard(controller, config, isLocked: isLocked),

                  // Questions Marks & Remarks Section
                  if (questions.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    _buildSectionTitle("Written Test Questions", Icons.quiz_rounded, count: questions.length),
                    const SizedBox(height: 10),
                    ...questions.asMap().entries.map((entry) => _buildQuestionEvaluationCard(controller, entry.key + 1, entry.value, isLocked: isLocked)),
                  ],

                  const SizedBox(height: 12),

                  // Overall Remarks Section
                  _buildOverallRemarksCard(controller, isLocked: isLocked),

                  const SizedBox(height: 18),

                  // Submit Evaluation Button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: Obx(() => ElevatedButton.icon(
                          onPressed: (controller.isSaving.value || isLocked)
                              ? null
                              : () async {
                                  final success = await controller.saveEvaluation();
                                  if (success) {
                                    final String msg = controller.selectedAction.value == 'lock'
                                        ? "Test evaluation finalized & locked successfully!"
                                        : "Test evaluation draft saved successfully!";
                                    Get.back();
                                    if (Get.isRegistered<EntranceTestEvaluationsController>()) {
                                      Get.find<EntranceTestEvaluationsController>().fetchEvaluations(isRefresh: true);
                                    }
                                    Future.delayed(const Duration(milliseconds: 200), () {
                                      AppSnackBar.success(msg);
                                    });
                                  }
                                },
                          icon: controller.isSaving.value
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                )
                              : Icon(
                                  isLocked ? Icons.lock_rounded : Icons.check_circle_rounded,
                                  color: Colors.white,
                                  size: 22,
                                ),
                          label: Text(
                            controller.isSaving.value
                                ? "SUBMITTING..."
                                : isLocked
                                    ? "EVALUATION LOCKED & FINALIZED"
                                    : "SUBMIT EVALUATION (${controller.selectedAction.value.toUpperCase()})",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14.5,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isLocked
                                ? const Color(0xFF64748B)
                                : (controller.selectedAction.value == 'lock'
                                    ? const Color(0xFF16A34A)
                                    : AppColors.primary),
                            disabledBackgroundColor: isLocked ? const Color(0xFF94A3B8) : Colors.grey.shade300,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        )),
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  // Top Student Card with Name, Class, and Square Image
  Widget _buildCandidateHeader(EvaluationCandidateInfo candidate, {required bool isLocked}) {
    final String candidateName = candidate.fullName?.isNotEmpty == true ? candidate.fullName! : "Candidate";
    final String initials = _getInitials(candidateName);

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

          // Name & Class Tag
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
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
                    ),
                    if (isLocked) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFFCA5A5)),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.lock_rounded, size: 11, color: Color(0xFFDC2626)),
                            SizedBox(width: 3),
                            Text(
                              "LOCKED",
                              style: TextStyle(color: Color(0xFFDC2626), fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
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
                              style: const TextStyle(color: Color(0xFF1D4ED8), fontSize: 11.5, fontWeight: FontWeight.bold),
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
                              style: const TextStyle(color: Color(0xFF7E22CE), fontSize: 11.5, fontWeight: FontWeight.bold),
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

  Widget _buildActionSelector(EntranceTestEvaluationDetailController controller, {required bool isLocked}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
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
                  Icon(Icons.tune_rounded, size: 17, color: AppColors.primary),
                  SizedBox(width: 6),
                  Text(
                    "Evaluation Submission Mode",
                    style: TextStyle(color: Color(0xFF0F172A), fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              if (isLocked)
                const Text(
                  "(Locked)",
                  style: TextStyle(color: Color(0xFFDC2626), fontSize: 12, fontWeight: FontWeight.bold),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Obx(() => Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                      label: const FittedBox(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.drafts_rounded, size: 16),
                            SizedBox(width: 6),
                            Text("Save Draft"),
                          ],
                        ),
                      ),
                      selected: controller.selectedAction.value == 'draft',
                      onSelected: isLocked
                          ? null
                          : (selected) {
                              if (selected) controller.selectedAction.value = 'draft';
                            },
                      selectedColor: const Color(0xFF0284C7),
                      backgroundColor: const Color(0xFFF1F5F9),
                      side: BorderSide(
                        color: controller.selectedAction.value == 'draft' ? const Color(0xFF0284C7) : const Color(0xFFE2E8F0),
                      ),
                      labelStyle: TextStyle(
                        color: controller.selectedAction.value == 'draft' ? Colors.white : const Color(0xFF475569),
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ChoiceChip(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                      label: const FittedBox(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.lock_rounded, size: 16),
                            SizedBox(width: 6),
                            Text("Finalize & Lock"),
                          ],
                        ),
                      ),
                      selected: controller.selectedAction.value == 'lock',
                      onSelected: isLocked
                          ? null
                          : (selected) {
                              if (selected) controller.selectedAction.value = 'lock';
                            },
                      selectedColor: const Color(0xFF16A34A),
                      backgroundColor: const Color(0xFFF1F5F9),
                      side: BorderSide(
                        color: controller.selectedAction.value == 'lock' ? const Color(0xFF16A34A) : const Color(0xFFE2E8F0),
                      ),
                      labelStyle: TextStyle(
                        color: controller.selectedAction.value == 'lock' ? Colors.white : const Color(0xFF475569),
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              )),
        ],
      ),
    );
  }

  Widget _buildOralInterviewCard(EntranceTestEvaluationDetailController controller, num maxMarks, {required bool isLocked}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle("Oral / Interview Evaluation", Icons.record_voice_over_rounded),
          const SizedBox(height: 12),
          TextFormField(
            enabled: !isLocked,
            controller: _oralMarksController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
            ],
            onChanged: (val) {
              _handleMarksInput(
                rawValue: val,
                maxMarks: maxMarks,
                textController: _oralMarksController,
                onValidValue: (clean) => controller.oralMarks.value = clean,
              );
            },
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
            decoration: InputDecoration(
              labelText: "Oral Marks (Max: $maxMarks)",
              hintText: "Enter oral marks",
              isDense: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
          const SizedBox(height: 10),
          TextFormField(
            enabled: !isLocked,
            controller: _oralRemarksController,
            onChanged: (val) => controller.oralRemarks.value = val,
            style: const TextStyle(fontSize: 13.5, color: Color(0xFF0F172A)),
            decoration: InputDecoration(
              labelText: "Oral Remarks",
              hintText: "Enter oral interview remarks...",
              isDense: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHandwritingCard(EntranceTestEvaluationDetailController controller, EvaluationConfig? config, {required bool isLocked}) {
    final grades = config?.handwritingGrades ?? ["Excellent", "Very Good", "Good", "Average", "Needs Improvement"];
    final num maxM = config?.handwritingMaxMarks ?? 10;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle("Handwriting Evaluation", Icons.draw_rounded),
          const SizedBox(height: 12),
          TextFormField(
            enabled: !isLocked,
            controller: _handwritingMarksController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
            ],
            onChanged: (val) {
              _handleMarksInput(
                rawValue: val,
                maxMarks: maxM,
                textController: _handwritingMarksController,
                onValidValue: (clean) => controller.handwritingMarks.value = clean,
              );
            },
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
            decoration: InputDecoration(
              labelText: "Handwriting Marks (Max: $maxM)",
              hintText: "Enter marks",
              isDense: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
          const SizedBox(height: 10),
          Obx(() => DropdownButtonFormField<String>(
                initialValue: controller.handwritingGrade.value.isNotEmpty ? controller.handwritingGrade.value : null,
                decoration: InputDecoration(
                  labelText: "Handwriting Grade",
                  isDense: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                items: grades
                    .map((g) => DropdownMenuItem(
                          value: g,
                          child: Text(g, style: const TextStyle(fontSize: 13)),
                        ))
                    .toList(),
                onChanged: isLocked
                    ? null
                    : (val) {
                        if (val != null) controller.handwritingGrade.value = val;
                      },
              )),
          const SizedBox(height: 12),
          Obx(() {
            final samplePath = controller.handwritingSamplePath.value;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (samplePath.isNotEmpty) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.file(
                      File(samplePath),
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  if (!isLocked) ...[
                    const SizedBox(height: 6),
                    TextButton.icon(
                      onPressed: () {
                        controller.handwritingSamplePath.value = "";
                        controller.removeHandwritingSample.value = true;
                      },
                      icon: const Icon(Icons.delete_outline_rounded, color: AppColors.red, size: 18),
                      label: const Text("Remove Sample", style: TextStyle(color: AppColors.red, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ] else if (!isLocked) ...[
                  OutlinedButton.icon(
                    onPressed: () => _pickHandwritingImage(controller),
                    icon: const Icon(Icons.add_photo_alternate_rounded, size: 18),
                    label: const Text("Upload Handwriting Sample"),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildQuestionEvaluationCard(
    EntranceTestEvaluationDetailController controller,
    int qIndex,
    EvaluationQuestionItem q, {
    required bool isLocked,
  }) {
    final num maxM = q.maxMarks ?? 0;
    final qId = q.id ?? 0;
    final marksCtrl = _questionMarksControllers[qId] ??= TextEditingController(text: controller.questionMarksMap[qId] ?? "");
    final remarksCtrl = _questionRemarksControllers[qId] ??= TextEditingController(text: controller.questionRemarksMap[qId] ?? "");

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  "Q$qIndex",
                  style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  q.questionText ?? "No question text",
                  style: const TextStyle(color: Color(0xFF0F172A), fontSize: 14.5, fontWeight: FontWeight.bold, height: 1.3),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Text(
                  "Max: $maxM",
                  style: const TextStyle(color: Color(0xFF475569), fontSize: 11.5, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Awarded Marks TextField
          TextFormField(
            enabled: !isLocked,
            controller: marksCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
            ],
            onChanged: (val) {
              _handleMarksInput(
                rawValue: val,
                maxMarks: maxM,
                textController: marksCtrl,
                onValidValue: (clean) {
                  if (q.id != null) controller.questionMarksMap[q.id!] = clean;
                },
              );
            },
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
            decoration: InputDecoration(
              labelText: "Awarded Marks (Max: $maxM)",
              hintText: "Enter awarded marks",
              isDense: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
          const SizedBox(height: 10),

          // Question Remark TextField (Placed BELOW marks textfield)
          TextFormField(
            enabled: !isLocked,
            controller: remarksCtrl,
            onChanged: (val) {
              if (q.id != null) controller.questionRemarksMap[q.id!] = val;
            },
            style: const TextStyle(fontSize: 13.5, color: Color(0xFF0F172A)),
            decoration: InputDecoration(
              labelText: "Question Remark",
              hintText: "Enter remark for Q$qIndex...",
              isDense: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverallRemarksCard(EntranceTestEvaluationDetailController controller, {required bool isLocked}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle("Overall Evaluation Remarks", Icons.rate_review_rounded),
          const SizedBox(height: 12),
          TextFormField(
            enabled: !isLocked,
            controller: _overallRemarksController,
            maxLines: 3,
            onChanged: (val) => controller.overallRemarks.value = val,
            style: const TextStyle(fontSize: 13.5, color: Color(0xFF0F172A)),
            decoration: InputDecoration(
              hintText: isLocked ? "No overall remarks" : "Enter overall remarks for candidate evaluation...",
              hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon, {int? count}) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 17, color: AppColors.primary),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(color: Color(0xFF0F172A), fontSize: 14.5, fontWeight: FontWeight.bold),
        ),
        if (count != null) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              "$count",
              style: const TextStyle(color: AppColors.primary, fontSize: 11.5, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ],
    );
  }
}
