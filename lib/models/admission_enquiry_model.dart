class AdmissionEnquiryModel {
  bool? success;
  List<AdmissionEnquiryData>? data;
  AdmissionEnquiryMeta? meta;

  AdmissionEnquiryModel({
    this.success,
    this.data,
    this.meta,
  });

  factory AdmissionEnquiryModel.fromJson(Map<String, dynamic> json) {
    return AdmissionEnquiryModel(
      success: json['success'] as bool?,
      data: (json['data'] as List<dynamic>?)
          ?.map((v) => AdmissionEnquiryData.fromJson(v as Map<String, dynamic>))
          .toList(),
      meta: json['meta'] != null && json['meta'] is Map<String, dynamic>
          ? AdmissionEnquiryMeta.fromJson(json['meta'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = <String, dynamic>{};
    map['success'] = success;
    if (data != null) {
      map['data'] = data!.map((v) => v.toJson()).toList();
    }
    if (meta != null) {
      map['meta'] = meta!.toJson();
    }
    return map;
  }
}

class AdmissionEnquiryData {
  int? id;
  String? inquiryNumber;
  String? fullName;
  String? gender;
  String? dob;
  String? sessionYear;
  int? studentClassId;
  String? className;
  String? status;
  String? statusLabel;
  String? fatherName;
  String? fatherMobile;
  String? motherMobile;
  String? studentImageUrl;
  String? createdBy;
  String? createdAt;

  AdmissionEnquiryData({
    this.id,
    this.inquiryNumber,
    this.fullName,
    this.gender,
    this.dob,
    this.sessionYear,
    this.studentClassId,
    this.className,
    this.status,
    this.statusLabel,
    this.fatherName,
    this.fatherMobile,
    this.motherMobile,
    this.studentImageUrl,
    this.createdBy,
    this.createdAt,
  });

  factory AdmissionEnquiryData.fromJson(Map<String, dynamic> json) {
    return AdmissionEnquiryData(
      id: json['id'] is num
          ? (json['id'] as num).toInt()
          : int.tryParse(json['id']?.toString() ?? ''),
      inquiryNumber: json['inquiry_number'] as String?,
      fullName: json['full_name'] as String?,
      gender: json['gender'] as String?,
      dob: json['dob'] as String?,
      sessionYear: json['session_year'] as String?,
      studentClassId: json['student_class_id'] is num
          ? (json['student_class_id'] as num).toInt()
          : int.tryParse(json['student_class_id']?.toString() ?? ''),
      className: json['class_name'] as String?,
      status: json['status'] as String?,
      statusLabel: json['status_label'] as String?,
      fatherName: json['father_name'] as String?,
      fatherMobile: json['father_mobile'] as String?,
      motherMobile: json['mother_mobile'] as String?,
      studentImageUrl: json['student_image_url'] as String?,
      createdBy: json['created_by'] as String?,
      createdAt: json['created_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'inquiry_number': inquiryNumber,
      'full_name': fullName,
      'gender': gender,
      'dob': dob,
      'session_year': sessionYear,
      'student_class_id': studentClassId,
      'class_name': className,
      'status': status,
      'status_label': statusLabel,
      'father_name': fatherName,
      'father_mobile': fatherMobile,
      'mother_mobile': motherMobile,
      'student_image_url': studentImageUrl,
      'created_by': createdBy,
      'created_at': createdAt,
    };
  }
}

class AdmissionEnquiryMeta {
  int? currentPage;
  int? lastPage;
  int? perPage;
  int? total;
  int? from;
  int? to;

  AdmissionEnquiryMeta({
    this.currentPage,
    this.lastPage,
    this.perPage,
    this.total,
    this.from,
    this.to,
  });

  factory AdmissionEnquiryMeta.fromJson(Map<String, dynamic> json) {
    return AdmissionEnquiryMeta(
      currentPage: json['current_page'] is num
          ? (json['current_page'] as num).toInt()
          : int.tryParse(json['current_page']?.toString() ?? ''),
      lastPage: json['last_page'] is num
          ? (json['last_page'] as num).toInt()
          : int.tryParse(json['last_page']?.toString() ?? ''),
      perPage: json['per_page'] is num
          ? (json['per_page'] as num).toInt()
          : int.tryParse(json['per_page']?.toString() ?? ''),
      total: json['total'] is num
          ? (json['total'] as num).toInt()
          : int.tryParse(json['total']?.toString() ?? ''),
      from: json['from'] is num
          ? (json['from'] as num).toInt()
          : int.tryParse(json['from']?.toString() ?? ''),
      to: json['to'] is num
          ? (json['to'] as num).toInt()
          : int.tryParse(json['to']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'current_page': currentPage,
      'last_page': lastPage,
      'per_page': perPage,
      'total': total,
      'from': from,
      'to': to,
    };
  }
}
