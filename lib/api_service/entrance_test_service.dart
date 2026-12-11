import 'package:dio/dio.dart';
import '../models/entrance_test_queue_model.dart';
import '../models/entrance_test_verify_response_model.dart';
import '../models/entrance_test_evaluations_model.dart';
import '../models/entrance_test_evaluation_detail_model.dart';
import '../models/entrance_test_save_evaluation_model.dart';
import '../utils/api_url.dart';
import '../utils/dio_client.dart';

class EntranceTestService {
  Future<EntranceTestQueueModel> getVerificationQueue() async {
    try {
      final response = await DioClient.dio.get(
        ApiUrls.entranceTestVerificationQueue,
      );

      return EntranceTestQueueModel.fromJson(response.data);
    } on DioException catch (e) {
      throw DioClient.getErrorMessage(e, "Failed to fetch verification queue");
    } catch (e) {
      throw "An unexpected error occurred while fetching verification queue: $e";
    }
  }

  Future<EntranceTestVerifyResponseModel> verifyCandidate({
    required String codeOrQr,
    required String via,
  }) async {
    try {
      final response = await DioClient.dio.post(
        ApiUrls.entranceTestVerify,
        data: {
          "code_or_qr": codeOrQr,
          "via": via,
        },
      );

      return EntranceTestVerifyResponseModel.fromJson(response.data);
    } on DioException catch (e) {
      throw DioClient.getErrorMessage(e, "Failed to verify candidate");
    } catch (e) {
      throw "An unexpected error occurred during verification: $e";
    }
  }

  Future<EntranceTestEvaluationsModel> getEvaluations({
    dynamic classId,
    String? search,
    String? status,
  }) async {
    try {
      final Map<String, dynamic> queryParams = {};
      if (classId != null && classId.toString().isNotEmpty) {
        queryParams['class_id'] = classId;
      }
      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }
      if (status != null && status.isNotEmpty) {
        queryParams['status'] = status;
      }

      final response = await DioClient.dio.get(
        ApiUrls.entranceTestEvaluations,
        queryParameters: queryParams,
      );

      return EntranceTestEvaluationsModel.fromJson(response.data);
    } on DioException catch (e) {
      throw DioClient.getErrorMessage(e, "Failed to fetch test evaluations");
    } catch (e) {
      throw "An unexpected error occurred while fetching test evaluations: $e";
    }
  }

  Future<EntranceTestEvaluationDetailModel> getEvaluationDetail(dynamic registrationId) async {
    try {
      final response = await DioClient.dio.get(
        ApiUrls.entranceTestEvaluationDetail(registrationId),
      );

      return EntranceTestEvaluationDetailModel.fromJson(response.data);
    } on DioException catch (e) {
      throw DioClient.getErrorMessage(e, "Failed to fetch evaluation details");
    } catch (e) {
      throw "An unexpected error occurred while fetching evaluation details: $e";
    }
  }

  Future<EntranceTestSaveEvaluationResponseModel> saveEvaluation(
    dynamic registrationId,
    Map<String, dynamic> fields, {
    String? handwritingSamplePath,
  }) async {
    try {
      final Map<String, dynamic> map = Map<String, dynamic>.from(fields);

      if (handwritingSamplePath != null && handwritingSamplePath.isNotEmpty) {
        map["handwriting_sample"] = await MultipartFile.fromFile(
          handwritingSamplePath,
          filename: handwritingSamplePath.split('/').last,
        );
      }

      final formData = FormData.fromMap(map);

      final response = await DioClient.dio.post(
        ApiUrls.saveEntranceTestEvaluation(registrationId),
        data: formData,
      );

      return EntranceTestSaveEvaluationResponseModel.fromJson(response.data);
    } on DioException catch (e) {
      throw DioClient.getErrorMessage(e, "Failed to save evaluation");
    } catch (e) {
      throw "An unexpected error occurred while saving evaluation: $e";
    }
  }
}
