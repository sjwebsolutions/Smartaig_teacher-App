import 'package:dio/dio.dart';
import '../models/fee_filter_model.dart';
import '../models/fee_report_model.dart';
import '../models/student_fee_detail_model.dart';
import '../utils/api_url.dart';
import '../utils/dio_client.dart';

class FeeService {
  Future<FeeFilterModel> getFeeBalanceFilters() async {
    try {
      final response = await DioClient.dio.get(ApiUrls.feeBalanceFilters);
      return FeeFilterModel.fromJson(response.data);
    } on DioException catch (e) {
      throw e.response?.data["message"] ?? "Failed to fetch fee filters";
    }
  }

  Future<FeeReportModel> getFeeBalanceReport(Map<String, dynamic> queryParameters) async {
    try {
      final response = await DioClient.dio.get(
        ApiUrls.feeBalanceReport,
        queryParameters: queryParameters,
      );
      return FeeReportModel.fromJson(response.data);
    } on DioException catch (e) {
      throw e.response?.data["message"] ?? "Failed to fetch fee report";
    }
  }

  Future<StudentFeeDetailModel> getStudentFeeBalanceDetail(
    dynamic studentId, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await DioClient.dio.get(
        ApiUrls.studentFeeBalanceDetail(studentId),
        queryParameters: queryParameters,
      );
      return StudentFeeDetailModel.fromJson(response.data);
    } on DioException catch (e) {
      throw e.response?.data["message"] ?? "Failed to fetch student fee details";
    }
  }
}
