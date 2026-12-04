class AdmissionEnquiryDetailModel {
  bool? success;
  AdmissionEnquiryDetailData? data;

  AdmissionEnquiryDetailModel({
    this.success,
    this.data,
  });

  factory AdmissionEnquiryDetailModel.fromJson(Map<String, dynamic> json) {
    return AdmissionEnquiryDetailModel(
      success: json['success'] as bool?,
      data: json['data'] != null && json['data'] is Map<String, dynamic>
          ? AdmissionEnquiryDetailData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'data': data?.toJson(),
    };
  }
}

class AdmissionEnquiryDetailData {
  int? id;
  String? inquiryNumber;
  String? fullName;
  String? gender;
  String? dob;
  String? aadhaarNo;
  String? category;
  String? religion;
  String? caste;
  int? studentClassId;
  String? className;
  String? previousSchool;
  String? lastClassAttended;
  String? reasonForLeaving;
  String? fatherName;
  String? motherName;
  String? fatherMobile;
  String? motherMobile;
  String? fatherOccupation;
  String? motherOccupation;
  String? fatherQualification;
  String? motherQualification;
  String? familyIncome;
  String? medicalHistory;
  String? alternateContact;
  String? address;
  String? locality;
  String? city;
  String? state;
  String? pincode;
  String? sessionYear;
  String? status;
  String? statusLabel;
  String? followUpStatus;
  String? interestLevel;
  String? remarks;
  String? siblingsDetails;
  String? studentImageUrl;
  String? createdBy;
  String? createdAt;
  List<AdmissionEnquiryFollowup>? followups;

  AdmissionEnquiryDetailData({
    this.id,
    this.inquiryNumber,
    this.fullName,
    this.gender,
    this.dob,
    this.aadhaarNo,
    this.category,
    this.religion,
    this.caste,
    this.studentClassId,
    this.className,
    this.previousSchool,
    this.lastClassAttended,
    this.reasonForLeaving,
    this.fatherName,
    this.motherName,
    this.fatherMobile,
    this.motherMobile,
    this.fatherOccupation,
    this.motherOccupation,
    this.fatherQualification,
    this.motherQualification,
    this.familyIncome,
    this.medicalHistory,
    this.alternateContact,
    this.address,
    this.locality,
    this.city,
    this.state,
    this.pincode,
    this.sessionYear,
    this.status,
    this.statusLabel,
    this.followUpStatus,
    this.interestLevel,
    this.remarks,
    this.siblingsDetails,
    this.studentImageUrl,
    this.createdBy,
    this.createdAt,
    this.followups,
  });

  factory AdmissionEnquiryDetailData.fromJson(Map<String, dynamic> json) {
    return AdmissionEnquiryDetailData(
      id: json['id'] is num
          ? (json['id'] as num).toInt()
          : int.tryParse(json['id']?.toString() ?? ''),
      inquiryNumber: json['inquiry_number'] as String?,
      fullName: json['full_name'] as String?,
      gender: json['gender'] as String?,
      dob: json['dob'] as String?,
      aadhaarNo: json['aadhaar_no'] as String?,
      category: json['category'] as String?,
      religion: json['religion'] as String?,
      caste: json['caste'] as String?,
      studentClassId: json['student_class_id'] is num
          ? (json['student_class_id'] as num).toInt()
          : int.tryParse(json['student_class_id']?.toString() ?? ''),
      className: json['class_name'] as String?,
      previousSchool: json['previous_school'] as String?,
      lastClassAttended: json['last_class_attended'] as String?,
      reasonForLeaving: json['reason_for_leaving'] as String?,
      fatherName: json['father_name'] as String?,
      motherName: json['mother_name'] as String?,
      fatherMobile: json['father_mobile'] as String?,
      motherMobile: json['mother_mobile'] as String?,
      fatherOccupation: json['father_occupation'] as String?,
      motherOccupation: json['mother_occupation'] as String?,
      fatherQualification: json['father_qualification'] as String?,
      motherQualification: json['mother_qualification'] as String?,
      familyIncome: json['family_income'] as String?,
      medicalHistory: json['medical_history'] as String?,
      alternateContact: json['alternate_contact'] as String?,
      address: json['address'] as String?,
      locality: json['locality'] as String?,
      city: json['city'] as String?,
      state: json['state'] as String?,
      pincode: json['pincode'] as String?,
      sessionYear: json['session_year'] as String?,
      status: json['status'] as String?,
      statusLabel: json['status_label'] as String?,
      followUpStatus: json['follow_up_status'] as String?,
      interestLevel: json['interest_level'] as String?,
      remarks: json['remarks'] as String?,
      siblingsDetails: json['siblings_details'] as String?,
      studentImageUrl: json['student_image_url'] as String?,
      createdBy: json['created_by'] as String?,
      createdAt: json['created_at'] as String?,
      followups: (json['followups'] as List<dynamic>?)
          ?.map((v) => AdmissionEnquiryFollowup.fromJson(v as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'inquiry_number': inquiryNumber,
      'full_name': fullName,
      'gender': gender,
      'dob': dob,
      'aadhaar_no': aadhaarNo,
      'category': category,
      'religion': religion,
      'caste': caste,
      'student_class_id': studentClassId,
      'class_name': className,
      'previous_school': previousSchool,
      'last_class_attended': lastClassAttended,
      'reason_for_leaving': reasonForLeaving,
      'father_name': fatherName,
      'mother_name': motherName,
      'father_mobile': fatherMobile,
      'mother_mobile': motherMobile,
      'father_occupation': fatherOccupation,
      'mother_occupation': motherOccupation,
      'father_qualification': fatherQualification,
      'mother_qualification': motherQualification,
      'family_income': familyIncome,
      'medical_history': medicalHistory,
      'alternate_contact': alternateContact,
      'address': address,
      'locality': locality,
      'city': city,
      'state': state,
      'pincode': pincode,
      'session_year': sessionYear,
      'status': status,
      'status_label': statusLabel,
      'follow_up_status': followUpStatus,
      'interest_level': interestLevel,
      'remarks': remarks,
      'siblings_details': siblingsDetails,
      'student_image_url': studentImageUrl,
      'created_by': createdBy,
      'created_at': createdAt,
      'followups': followups?.map((v) => v.toJson()).toList(),
    };
  }
}

class AdmissionEnquiryFollowup {
  int? id;
  String? note;
  String? session;
  String? createdBy;
  String? createdAt;

  AdmissionEnquiryFollowup({
    this.id,
    this.note,
    this.session,
    this.createdBy,
    this.createdAt,
  });

  factory AdmissionEnquiryFollowup.fromJson(Map<String, dynamic> json) {
    return AdmissionEnquiryFollowup(
      id: json['id'] is num
          ? (json['id'] as num).toInt()
          : int.tryParse(json['id']?.toString() ?? ''),
      note: json['note'] as String?,
      session: json['session'] as String?,
      createdBy: json['created_by'] as String?,
      createdAt: json['created_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'note': note,
      'session': session,
      'created_by': createdBy,
      'created_at': createdAt,
    };
  }
}

class AddFollowupResponseModel {
  bool? success;
  String? message;
  AdmissionEnquiryFollowup? data;

  AddFollowupResponseModel({
    this.success,
    this.message,
    this.data,
  });

  factory AddFollowupResponseModel.fromJson(Map<String, dynamic> json) {
    return AddFollowupResponseModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] != null && json['data'] is Map<String, dynamic>
          ? AdmissionEnquiryFollowup.fromJson(json['data'] as Map<String, dynamic>)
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
