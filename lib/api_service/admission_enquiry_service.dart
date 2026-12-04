import 'package:dio/dio.dart';
import '../models/admission_enquiry_model.dart';
import '../models/admission_enquiry_detail_model.dart';
import '../models/admission_enquiry_classes_model.dart';
import '../models/create_admission_enquiry_response_model.dart';
import '../utils/api_url.dart';
import '../utils/dio_client.dart';

class AdmissionEnquiryService {
  Future<AdmissionEnquiryModel> getAdmissionEnquiries({
    int page = 1,
    String? status,
    String? search,
  }) async {
    try {
      final Map<String, dynamic> queryParams = {
        'page': page,
      };
      if (status != null && status.isNotEmpty) {
        queryParams['status'] = status;
      }
      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }

      final response = await DioClient.dio.get(
        ApiUrls.admissionEnquiries,
        queryParameters: queryParams,
      );

      return AdmissionEnquiryModel.fromJson(response.data);
    } on DioException catch (e) {
      throw DioClient.getErrorMessage(e, "Failed to fetch admission enquiries");
    } catch (e) {
      throw "An unexpected error occurred while fetching admission enquiries: $e";
    }
  }

  Future<AdmissionEnquiryDetailModel> getAdmissionEnquiryDetail(dynamic id) async {
    try {
      final response = await DioClient.dio.get(
        ApiUrls.admissionEnquiryDetail(id),
      );

      return AdmissionEnquiryDetailModel.fromJson(response.data);
    } on DioException catch (e) {
      throw DioClient.getErrorMessage(e, "Failed to fetch admission enquiry details");
    } catch (e) {
      throw "An unexpected error occurred while fetching enquiry details: $e";
    }
  }

  Future<AddFollowupResponseModel> addFollowupNote(dynamic enquiryId, String note) async {
    try {
      final response = await DioClient.dio.post(
        ApiUrls.addAdmissionEnquiryFollowup(enquiryId),
        data: {
          "note": note,
        },
      );

      return AddFollowupResponseModel.fromJson(response.data);
    } on DioException catch (e) {
      throw DioClient.getErrorMessage(e, "Failed to add follow-up note");
    } catch (e) {
      throw "An unexpected error occurred while adding follow-up note: $e";
    }
  }

  Future<AdmissionEnquiryClassesModel> getAdmissionEnquiryClasses() async {
    try {
      final response = await DioClient.dio.get(
        ApiUrls.admissionEnquiryClasses,
      );

      return AdmissionEnquiryClassesModel.fromJson(response.data);
    } on DioException catch (e) {
      throw DioClient.getErrorMessage(e, "Failed to fetch admission enquiry classes");
    } catch (e) {
      throw "An unexpected error occurred while fetching classes: $e";
    }
  }

  Future<CreateAdmissionEnquiryResponseModel> createAdmissionEnquiry(
    Map<String, dynamic> fields, {
    String? studentImagePath,
  }) async {
    try {
      final Map<String, dynamic> map = Map<String, dynamic>.from(fields);

      if (studentImagePath != null && studentImagePath.isNotEmpty) {
        map["student_image"] = await MultipartFile.fromFile(
          studentImagePath,
          filename: studentImagePath.split('/').last,
        );
      }

      final formData = FormData.fromMap(map);

      final response = await DioClient.dio.post(
        ApiUrls.admissionEnquiries,
        data: formData,
      );

      return CreateAdmissionEnquiryResponseModel.fromJson(response.data);
    } on DioException catch (e) {
      throw DioClient.getErrorMessage(e, "Failed to create admission enquiry");
    } catch (e) {
      throw "An unexpected error occurred while registering enquiry: $e";
    }
  }
}
