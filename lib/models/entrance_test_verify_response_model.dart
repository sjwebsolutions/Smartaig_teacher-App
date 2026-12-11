class EntranceTestVerifyResponseModel {
  bool? success;
  String? message;
  EntranceTestVerifyData? data;

  EntranceTestVerifyResponseModel({
    this.success,
    this.message,
    this.data,
  });

  factory EntranceTestVerifyResponseModel.fromJson(Map<String, dynamic> json) {
    return EntranceTestVerifyResponseModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] != null
          ? EntranceTestVerifyData.fromJson(json['data'] as Map<String, dynamic>)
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

class EntranceTestVerifyData {
  int? verificationId;
  String? verifiedVia;
  String? verifiedAt;
  EntranceTestRegistrationData? registration;

  EntranceTestVerifyData({
    this.verificationId,
    this.verifiedVia,
    this.verifiedAt,
    this.registration,
  });

  factory EntranceTestVerifyData.fromJson(Map<String, dynamic> json) {
    return EntranceTestVerifyData(
      verificationId: json['verification_id'] as int?,
      verifiedVia: json['verified_via'] as String?,
      verifiedAt: json['verified_at'] as String?,
      registration: json['registration'] != null
          ? EntranceTestRegistrationData.fromJson(json['registration'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'verification_id': verificationId,
      'verified_via': verifiedVia,
      'verified_at': verifiedAt,
      'registration': registration?.toJson(),
    };
  }
}

class EntranceTestRegistrationData {
  int? id;
  String? refNumber;
  String? fullName;
  String? className;

  EntranceTestRegistrationData({
    this.id,
    this.refNumber,
    this.fullName,
    this.className,
  });

  factory EntranceTestRegistrationData.fromJson(Map<String, dynamic> json) {
    return EntranceTestRegistrationData(
      id: json['id'] as int?,
      refNumber: json['ref_number'] as String?,
      fullName: json['full_name'] as String?,
      className: json['class_name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ref_number': refNumber,
      'full_name': fullName,
      'class_name': className,
    };
  }
}
