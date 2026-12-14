import 'package:get/get.dart';
import '../api_service/entrance_test_service.dart';
import '../models/entrance_test_evaluation_detail_model.dart';
import '../utils/app_snackbar.dart';

class EntranceTestEvaluationDetailController extends GetxController {
  final EntranceTestService _service = EntranceTestService();

  final isLoading = false.obs;
  final isSaving = false.obs;
  final errorMessage = "".obs;
  final detailModel = Rxn<EntranceTestEvaluationDetailModel>();
  dynamic registrationId;

  // Teacher entries state maps & fields matching Postman body
  final selectedAction = "draft".obs; // "draft" or "lock"
  final questionMarksMap = <int, String>{}.obs;
  final questionRemarksMap = <int, String>{}.obs;
  final offlineWrittenMarks = "".obs;
  final oralMarks = "".obs;
  final oralRemarks = "".obs;
  final handwritingMarks = "".obs;
  final handwritingGrade = "".obs;
  final handwritingSamplePath = "".obs;
  final removeHandwritingSample = false.obs;
  final overallRemarks = "".obs;

  EntranceTestEvaluationDetailData? get detailData => detailModel.value?.data;
  EvaluationCandidateInfo? get candidate => detailData?.candidate;
  EvaluationPermissions? get permissions => detailData?.permissions;
  EvaluationConfig? get config => detailData?.config;
  EvaluationInfo? get evaluation => detailData?.evaluation;
  List<EvaluationQuestionItem> get questions => detailData?.questions ?? [];

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args != null) {
      registrationId = args;
      fetchEvaluationDetail(registrationId);
    }
  }

  bool get isEvaluationLocked {
    final status = (evaluation?.evaluationStatus ?? evaluation?.resultStatus ?? "").toLowerCase();
    final isLockedPerm = permissions?.isLocked ?? false;
    final canEditPerm = permissions?.canEdit;
    if (isLockedPerm || status == 'locked' || status == 'completed' || status == 'evaluated') {
      return true;
    }
    if (canEditPerm == false) {
      return true;
    }
    return false;
  }

  Future<void> fetchEvaluationDetail(dynamic id) async {
    try {
      isLoading.value = true;
      errorMessage.value = "";
      registrationId = id;

      final response = await _service.getEvaluationDetail(id);
      detailModel.value = response;

      if (isEvaluationLocked) {
        selectedAction.value = 'lock';
      } else {
        selectedAction.value = 'draft';
      }

      // Initialize values from fetched data
      if (response.data?.evaluation != null) {
        final eval = response.data!.evaluation!;
        oralMarks.value = eval.oralInterviewMarks != null ? "${eval.oralInterviewMarks}" : "";
        oralRemarks.value = eval.oralInterviewRemarks ?? "";
        handwritingMarks.value = eval.handwritingMarks != null ? "${eval.handwritingMarks}" : "";
        handwritingGrade.value = eval.handwritingGrade ?? "";
        overallRemarks.value = eval.overallRemarks ?? "";
      }

      if (response.data?.questions != null) {
        for (var q in response.data!.questions!) {
          if (q.id != null) {
            final marks = q.teacherAwardedMarks ?? q.systemSuggestedMarks;
            if (marks != null) {
              questionMarksMap[q.id!] = "$marks";
            }
            if (q.teacherRemark != null) {
              questionRemarksMap[q.id!] = q.teacherRemark!;
            }
          }
        }
      }
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> saveEvaluation({String? action, String? actionOverride}) async {
    try {
      if (registrationId == null) return false;

      if (isEvaluationLocked) {
        AppSnackBar.error("Evaluation is finalized & locked. Editing is disabled.");
        return false;
      }

      // Validate question marks against max marks
      for (var q in questions) {
        if (q.id != null && questionMarksMap.containsKey(q.id)) {
          final valStr = questionMarksMap[q.id!] ?? "";
          if (valStr.trim().isNotEmpty) {
            final num? val = num.tryParse(valStr.trim());
            if (val == null) {
              AppSnackBar.error("Please enter a valid number for Q${q.id}");
              return false;
            }
            final num maxM = q.maxMarks ?? 0;
            if (val > maxM) {
              AppSnackBar.error("Marks for Q${q.id} cannot exceed $maxM!");
              return false;
            }
          }
        }
      }

      // Validate oral marks
      if (oralMarks.value.trim().isNotEmpty) {
        final num? val = num.tryParse(oralMarks.value.trim());
        if (val == null) {
          AppSnackBar.error("Please enter a valid oral mark");
          return false;
        }
        final num maxM = config?.oralMaxMarks ?? 10;
        if (val > maxM) {
          AppSnackBar.error("Oral marks cannot exceed $maxM!");
          return false;
        }
      }

      // Validate handwriting marks
      if (handwritingMarks.value.trim().isNotEmpty) {
        final num? val = num.tryParse(handwritingMarks.value.trim());
        if (val == null) {
          AppSnackBar.error("Please enter a valid handwriting mark");
          return false;
        }
        final num maxM = config?.handwritingMaxMarks ?? 10;
        if (val > maxM) {
          AppSnackBar.error("Handwriting marks cannot exceed $maxM!");
          return false;
        }
      }

      isSaving.value = true;

      final String actionValue = action ?? actionOverride ?? selectedAction.value;

      final Map<String, dynamic> fields = {
        "action": actionValue, // "draft" saves progress; "lock" finalizes
      };

      questionMarksMap.forEach((qId, val) {
        if (val.trim().isNotEmpty) {
          fields["marks[$qId]"] = val.trim();
        }
      });

      questionRemarksMap.forEach((qId, val) {
        if (val.trim().isNotEmpty) {
          fields["remarks[$qId]"] = val.trim();
        }
      });

      if (offlineWrittenMarks.value.trim().isNotEmpty) {
        fields["offline_written_marks"] = offlineWrittenMarks.value.trim();
      }
      if (oralMarks.value.trim().isNotEmpty) {
        fields["oral_interview_marks"] = oralMarks.value.trim();
      }
      if (oralRemarks.value.trim().isNotEmpty) {
        fields["oral_interview_remarks"] = oralRemarks.value.trim();
      }
      if (handwritingMarks.value.trim().isNotEmpty) {
        fields["handwriting_marks"] = handwritingMarks.value.trim();
      }
      if (handwritingGrade.value.trim().isNotEmpty) {
        fields["handwriting_grade"] = handwritingGrade.value.trim();
      }
      if (removeHandwritingSample.value) {
        fields["remove_handwriting_sample"] = "1";
      }
      if (overallRemarks.value.trim().isNotEmpty) {
        fields["overall_remarks"] = overallRemarks.value.trim();
      }

      final response = await _service.saveEvaluation(
        registrationId,
        fields,
        handwritingSamplePath: handwritingSamplePath.value.isNotEmpty ? handwritingSamplePath.value : null,
      );

      if (response.success == true) {
        fetchEvaluationDetail(registrationId);
        return true;
      } else {
        AppSnackBar.error(response.message ?? "Failed to save evaluation.");
        return false;
      }
    } catch (e) {
      AppSnackBar.error(e.toString());
      return false;
    } finally {
      isSaving.value = false;
    }
  }
}
