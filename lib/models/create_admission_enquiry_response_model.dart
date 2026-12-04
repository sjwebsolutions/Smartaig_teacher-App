import 'admission_enquiry_model.dart';

class CreateAdmissionEnquiryResponseModel {
  bool? success;
  String? message;
  AdmissionEnquiryData? data;

  CreateAdmissionEnquiryResponseModel({
    this.success,
    this.message,
    this.data,
  });

  factory CreateAdmissionEnquiryResponseModel.fromJson(Map<String, dynamic> json) {
    return CreateAdmissionEnquiryResponseModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] != null && json['data'] is Map<String, dynamic>
          ? AdmissionEnquiryData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data?.toJson(),
    };
  }
}
