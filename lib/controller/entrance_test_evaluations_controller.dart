import 'package:get/get.dart';
import '../api_service/entrance_test_service.dart';
import '../models/entrance_test_evaluations_model.dart';

class EntranceTestEvaluationsController extends GetxController {
  final EntranceTestService _service = EntranceTestService();

  final isLoading = false.obs;
  final errorMessage = "".obs;
  final evaluationsModel = Rxn<EntranceTestEvaluationsModel>();

  // Filter states
  final selectedClassId = Rxn<dynamic>();
  final selectedStatus = "".obs;
  final searchQuery = "".obs;

  EntranceTestEvaluationsData? get evaluationsData => evaluationsModel.value?.data;
  EntranceTestEvaluationSummary? get summary => evaluationsData?.summary;
  List<EntranceTestClassItem> get classesList => evaluationsData?.classes ?? [];
  List<EntranceTestEvaluationCandidate> get candidatesList => evaluationsData?.candidates ?? [];

  @override
  void onInit() {
    super.onInit();
    fetchEvaluations();
  }

  Future<void> fetchEvaluations({bool isRefresh = false}) async {
    try {
      if (!isRefresh && evaluationsModel.value == null) {
        isLoading.value = true;
      }
      errorMessage.value = "";

      final response = await _service.getEvaluations(
        classId: selectedClassId.value,
        search: searchQuery.value.isNotEmpty ? searchQuery.value : null,
        status: selectedStatus.value.isNotEmpty ? selectedStatus.value : null,
      );

      evaluationsModel.value = response;
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  void setClassFilter(dynamic classId) {
    selectedClassId.value = classId;
    fetchEvaluations(isRefresh: true);
  }

  void setStatusFilter(String status) {
    selectedStatus.value = status;
    fetchEvaluations(isRefresh: true);
  }

  void searchCandidates(String query) {
    searchQuery.value = query;
    fetchEvaluations(isRefresh: true);
  }
}
