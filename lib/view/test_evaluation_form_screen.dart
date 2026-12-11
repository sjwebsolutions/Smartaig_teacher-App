import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../controller/entrance_test_evaluation_detail_controller.dart';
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
                    const Icon(Icons.error_outline_rounded, color: AppColors.red, size: 40),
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
                      label: const Text("Retry", style: TextStyle(color: Colors.white)),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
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

          return SafeArea(
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Candidate Info Header Card
                  if (candidate != null) _buildCandidateHeader(candidate),

                  const SizedBox(height: 12),

                  // Action Mode Selector (Draft vs Lock)
                  _buildActionSelector(controller),

                  const SizedBox(height: 14),

                  // Oral Interview Section (if enabled)
                  if (config?.oralEnabled == true)
                    _buildOralInterviewCard(controller, config?.oralMaxMarks ?? 10),

                  // Handwriting Section (if enabled)
                  if (config?.handwritingEnabled == true)
                    _buildHandwritingCard(controller, config),

                  // Questions Marks & Remarks Section
                  if (questions.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    _buildSectionTitle("Written Test Questions", Icons.quiz_rounded, count: questions.length),
                    const SizedBox(height: 8),
                    ...questions.asMap().entries.map((entry) => _buildQuestionEvaluationCard(controller, entry.key + 1, entry.value)),
                  ],

                  const SizedBox(height: 14),

                  // Overall Remarks Section
                  _buildOverallRemarksCard(controller),

                  const SizedBox(height: 20),

                  // Submit Evaluation Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: Obx(() => ElevatedButton.icon(
                          onPressed: controller.isSaving.value
                              ? null
                              : () async {
                                  final success = await controller.saveEvaluation();
                                  if (success) {
                                    Get.back();
                                  }
                                },
                          icon: controller.isSaving.value
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                )
                              : const Icon(Icons.check_circle_rounded, color: Colors.white, size: 22),
                          label: Text(
                            controller.isSaving.value
                                ? "SUBMITTING..."
                                : "SUBMIT EVALUATION (${controller.selectedAction.value.toUpperCase()})",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14.5,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: controller.selectedAction.value == 'lock'
                                ? const Color(0xFF16A34A)
                                : AppColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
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

  Widget _buildCandidateHeader(EvaluationCandidateInfo candidate) {
    return Container(
      padding: const EdgeInsets.all(14),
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
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: Color(0xFFEFF6FF),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(Icons.person_rounded, color: Color(0xFF1D4ED8), size: 24),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  candidate.fullName?.isNotEmpty == true ? candidate.fullName! : "N/A",
                  style: const TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    if (candidate.className != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFBFDBFE)),
                        ),
                        child: Text(
                          candidate.className!,
                          style: const TextStyle(color: Color(0xFF1D4ED8), fontSize: 11.5, fontWeight: FontWeight.bold),
                        ),
                      ),
                    if (candidate.refNumber != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Text(
                          "Ref: ${candidate.refNumber!}",
                          style: const TextStyle(color: Color(0xFF334155), fontSize: 11.5, fontWeight: FontWeight.w600),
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

  Widget _buildActionSelector(EntranceTestEvaluationDetailController controller) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Evaluation Submission Mode",
            style: TextStyle(color: Color(0xFF0F172A), fontSize: 13.5, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Obx(() => Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
                      label: const FittedBox(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.drafts_rounded, size: 16),
                            SizedBox(width: 5),
                            Text("Save Draft"),
                          ],
                        ),
                      ),
                      selected: controller.selectedAction.value == 'draft',
                      onSelected: (selected) {
                        if (selected) controller.selectedAction.value = 'draft';
                      },
                      selectedColor: const Color(0xFF0284C7),
                      labelStyle: TextStyle(
                        color: controller.selectedAction.value == 'draft' ? Colors.white : const Color(0xFF475569),
                        fontWeight: FontWeight.bold,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChip(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
                      label: const FittedBox(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.lock_rounded, size: 16),
                            SizedBox(width: 5),
                            Text("Finalize & Lock"),
                          ],
                        ),
                      ),
                      selected: controller.selectedAction.value == 'lock',
                      onSelected: (selected) {
                        if (selected) controller.selectedAction.value = 'lock';
                      },
                      selectedColor: const Color(0xFF16A34A),
                      labelStyle: TextStyle(
                        color: controller.selectedAction.value == 'lock' ? Colors.white : const Color(0xFF475569),
                        fontWeight: FontWeight.bold,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ],
              )),
        ],
      ),
    );
  }

  Widget _buildOralInterviewCard(EntranceTestEvaluationDetailController controller, num maxMarks) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle("Oral / Interview Evaluation", Icons.record_voice_over_rounded),
          const SizedBox(height: 10),
          TextFormField(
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
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
            decoration: InputDecoration(
              labelText: "Oral Marks (Max: $maxMarks)",
              hintText: "Enter oral marks",
              isDense: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
          const SizedBox(height: 10),
          TextFormField(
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

  Widget _buildHandwritingCard(EntranceTestEvaluationDetailController controller, EvaluationConfig? config) {
    final grades = config?.handwritingGrades ?? ["Excellent", "Very Good", "Good", "Average", "Needs Improvement"];
    final num maxM = config?.handwritingMaxMarks ?? 10;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle("Handwriting Evaluation", Icons.draw_rounded),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextFormField(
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
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                  decoration: InputDecoration(
                    labelText: "Handwriting Marks (Max: $maxM)",
                    hintText: "Enter marks",
                    isDense: true,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Obx(() => DropdownButtonFormField<String>(
                      initialValue: controller.handwritingGrade.value.isNotEmpty ? controller.handwritingGrade.value : null,
                      decoration: InputDecoration(
                        labelText: "Handwriting Grade",
                        isDense: true,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      items: grades
                          .map((g) => DropdownMenuItem(
                                value: g,
                                child: Text(g, style: const TextStyle(fontSize: 12.5)),
                              ))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) controller.handwritingGrade.value = val;
                      },
                    )),
              ),
            ],
          ),
          const SizedBox(height: 10),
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
                      height: 140,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextButton.icon(
                    onPressed: () {
                      controller.handwritingSamplePath.value = "";
                      controller.removeHandwritingSample.value = true;
                    },
                    icon: const Icon(Icons.delete_outline_rounded, color: AppColors.red, size: 18),
                    label: const Text("Remove Sample", style: TextStyle(color: AppColors.red)),
                  ),
                ] else ...[
                  OutlinedButton.icon(
                    onPressed: () => _pickHandwritingImage(controller),
                    icon: const Icon(Icons.add_photo_alternate_rounded, size: 18),
                    label: const Text("Upload Handwriting Sample"),
                    style: OutlinedButton.styleFrom(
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
    EvaluationQuestionItem q,
  ) {
    final num maxM = q.maxMarks ?? 0;
    final qId = q.id ?? 0;
    final marksCtrl = _questionMarksControllers[qId] ??= TextEditingController(text: controller.questionMarksMap[qId] ?? "");
    final remarksCtrl = _questionRemarksControllers[qId] ??= TextEditingController(text: controller.questionRemarksMap[qId] ?? "");

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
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
                  style: const TextStyle(color: Color(0xFF0F172A), fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ),
              Text(
                "Max: $maxM",
                style: const TextStyle(color: Color(0xFF64748B), fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextFormField(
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
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                  decoration: InputDecoration(
                    labelText: "Awarded Marks",
                    hintText: "Enter marks",
                    isDense: true,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: remarksCtrl,
                  onChanged: (val) {
                    if (q.id != null) controller.questionRemarksMap[q.id!] = val;
                  },
                  style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A)),
                  decoration: InputDecoration(
                    labelText: "Question Remark",
                    hintText: "Enter remark",
                    isDense: true,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOverallRemarksCard(EntranceTestEvaluationDetailController controller) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle("Overall Evaluation Remarks", Icons.rate_review_rounded),
          const SizedBox(height: 10),
          TextFormField(
            controller: _overallRemarksController,
            maxLines: 3,
            onChanged: (val) => controller.overallRemarks.value = val,
            style: const TextStyle(fontSize: 13.5, color: Color(0xFF0F172A)),
            decoration: InputDecoration(
              hintText: "Enter overall remarks for candidate evaluation...",
              hintStyle: TextStyle(color: Colors.grey[400], fontSize: 12.5),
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
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(color: Color(0xFF0F172A), fontSize: 14.5, fontWeight: FontWeight.bold),
        ),
        if (count != null) ...[
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              "$count",
              style: const TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ],
    );
  }
}
