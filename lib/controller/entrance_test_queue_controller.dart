import 'package:get/get.dart';
import '../api_service/entrance_test_service.dart';
import '../models/entrance_test_queue_model.dart';
import '../models/entrance_test_verify_response_model.dart';
import '../utils/app_snackbar.dart';

class EntranceTestQueueController extends GetxController {
  final EntranceTestService _service = EntranceTestService();

  final isLoading = false.obs;
  final isVerifying = false.obs;
  final errorMessage = "".obs;
  final queueModel = Rxn<EntranceTestQueueModel>();
  final lastVerifyResult = Rxn<EntranceTestVerifyResponseModel>();

  EntranceTestQueueData? get queueData => queueModel.value?.data;

  @override
  void onInit() {
    super.onInit();
    fetchVerificationQueue();
  }

  Future<void> fetchVerificationQueue({bool isRefresh = false}) async {
    try {
      if (!isRefresh && queueModel.value == null) {
        isLoading.value = true;
      }
      errorMessage.value = "";

      final response = await _service.getVerificationQueue();
      queueModel.value = response;
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> verifyCandidate({
    required String codeOrQr,
    required String via,
  }) async {
    try {
      isVerifying.value = true;
      final response = await _service.verifyCandidate(
        codeOrQr: codeOrQr,
        via: via,
      );
      lastVerifyResult.value = response;

      if (response.success == true) {
        AppSnackBar.success(response.message ?? "Candidate verified successfully!");
        fetchVerificationQueue(isRefresh: true);
        return true;
      } else {
        AppSnackBar.error(response.message ?? "Verification failed.");
        return false;
      }
    } catch (e) {
      AppSnackBar.error(e.toString());
      return false;
    } finally {
      isVerifying.value = false;
    }
  }
}
