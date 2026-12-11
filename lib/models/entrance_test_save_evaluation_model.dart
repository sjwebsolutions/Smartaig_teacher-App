import 'entrance_test_evaluation_detail_model.dart';

class EntranceTestSaveEvaluationResponseModel {
  bool? success;
  String? message;
  EntranceTestSaveEvaluationData? data;

  EntranceTestSaveEvaluationResponseModel({
    this.success,
    this.message,
    this.data,
  });

  factory EntranceTestSaveEvaluationResponseModel.fromJson(Map<String, dynamic> json) {
    return EntranceTestSaveEvaluationResponseModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] != null
          ? EntranceTestSaveEvaluationData.fromJson(json['data'] as Map<String, dynamic>)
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

class EntranceTestSaveEvaluationData {
  EvaluationInfo? evaluation;

  EntranceTestSaveEvaluationData({this.evaluation});

  factory EntranceTestSaveEvaluationData.fromJson(Map<String, dynamic> json) {
    return EntranceTestSaveEvaluationData(
      evaluation: json['evaluation'] != null
          ? EvaluationInfo.fromJson(json['evaluation'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'evaluation': evaluation?.toJson(),
    };
  }
}
