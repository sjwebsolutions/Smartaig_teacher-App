class EventPassApplicationsResponseModel {
  final bool? success;
  final List<EventPassApplicationItem>? data;
  final int? currentPage;
  final int? perPage;
  final int? totalCount;
  final int? totalPages;
  final String? message;

  EventPassApplicationsResponseModel({
    this.success,
    this.data,
    this.currentPage,
    this.perPage,
    this.totalCount,
    this.totalPages,
    this.message,
  });

  factory EventPassApplicationsResponseModel.fromJson(Map<String, dynamic> json) {
    return EventPassApplicationsResponseModel(
      success: json['success'] as bool?,
      data: (json['data'] as List<dynamic>?)
          ?.map((e) => EventPassApplicationItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      currentPage: json['current_page'] is num
          ? (json['current_page'] as num).toInt()
          : int.tryParse(json['current_page']?.toString() ?? ''),
      perPage: json['per_page'] is num
          ? (json['per_page'] as num).toInt()
          : int.tryParse(json['per_page']?.toString() ?? ''),
      totalCount: json['total_count'] is num
          ? (json['total_count'] as num).toInt()
          : int.tryParse(json['total_count']?.toString() ?? ''),
      totalPages: json['total_pages'] is num
          ? (json['total_pages'] as num).toInt()
          : int.tryParse(json['total_pages']?.toString() ?? ''),
      message: json['message'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'data': data?.map((e) => e.toJson()).toList(),
      'current_page': currentPage,
      'per_page': perPage,
      'total_count': totalCount,
      'total_pages': totalPages,
      'message': message,
    };
  }
}

class EventPassApplicationItem {
  final int? id;
  final String? uuid;
  final String? passNumber;
  final String? approvalStatus;
  final String? checkinStatus;
  final int? totalAttendeesRequested;
  final int? totalAttendeesApproved;
  final String? createdAt;
  final String? actionAt;
  final String? actionByName;
  final String? actionByRole;
  final String? adminRemarks;
  final PassApplicationStudent? student;
  final List<PassApplicationAttendee>? attendees;

  EventPassApplicationItem({
    this.id,
    this.uuid,
    this.passNumber,
    this.approvalStatus,
    this.checkinStatus,
    this.totalAttendeesRequested,
    this.totalAttendeesApproved,
    this.createdAt,
    this.actionAt,
    this.actionByName,
    this.actionByRole,
    this.adminRemarks,
    this.student,
    this.attendees,
  });

  factory EventPassApplicationItem.fromJson(Map<String, dynamic> json) {
    return EventPassApplicationItem(
      id: json['id'] is num ? (json['id'] as num).toInt() : int.tryParse(json['id']?.toString() ?? ''),
      uuid: json['uuid'] as String?,
      passNumber: json['pass_number'] as String?,
      approvalStatus: json['approval_status'] as String?,
      checkinStatus: json['checkin_status'] as String?,
      totalAttendeesRequested: json['total_attendees_requested'] is num
          ? (json['total_attendees_requested'] as num).toInt()
          : int.tryParse(json['total_attendees_requested']?.toString() ?? ''),
      totalAttendeesApproved: json['total_attendees_approved'] is num
          ? (json['total_attendees_approved'] as num).toInt()
          : int.tryParse(json['total_attendees_approved']?.toString() ?? ''),
      createdAt: json['created_at'] as String?,
      actionAt: json['action_at'] as String?,
      actionByName: json['action_by_name'] as String?,
      actionByRole: json['action_by_role'] as String?,
      adminRemarks: json['admin_remarks'] as String?,
      student: json['student'] != null && json['student'] is Map<String, dynamic>
          ? PassApplicationStudent.fromJson(json['student'] as Map<String, dynamic>)
          : null,
      attendees: (json['attendees'] as List<dynamic>?)
          ?.map((e) => PassApplicationAttendee.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'uuid': uuid,
      'pass_number': passNumber,
      'approval_status': approvalStatus,
      'checkin_status': checkinStatus,
      'total_attendees_requested': totalAttendeesRequested,
      'total_attendees_approved': totalAttendeesApproved,
      'created_at': createdAt,
      'action_at': actionAt,
      'action_by_name': actionByName,
      'action_by_role': actionByRole,
      'admin_remarks': adminRemarks,
      'student': student?.toJson(),
      'attendees': attendees?.map((e) => e.toJson()).toList(),
    };
  }
}

class PassApplicationStudent {
  final int? id;
  final String? name;
  final String? admissionNumber;
  final String? rollNo;
  final String? studentClass;
  final String? section;
  final String? stream;
  final String? photoUrl;

  PassApplicationStudent({
    this.id,
    this.name,
    this.admissionNumber,
    this.rollNo,
    this.studentClass,
    this.section,
    this.stream,
    this.photoUrl,
  });

  factory PassApplicationStudent.fromJson(Map<String, dynamic> json) {
    return PassApplicationStudent(
      id: json['id'] is num ? (json['id'] as num).toInt() : int.tryParse(json['id']?.toString() ?? ''),
      name: json['name'] as String?,
      admissionNumber: json['admission_number'] as String?,
      rollNo: json['roll_no']?.toString(),
      studentClass: json['class'] as String?,
      section: json['section'] as String?,
      stream: json['stream'] as String?,
      photoUrl: json['photo_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'admission_number': admissionNumber,
      'roll_no': rollNo,
      'class': studentClass,
      'section': section,
      'stream': stream,
      'photo_url': photoUrl,
    };
  }
}

class PassApplicationAttendee {
  final int? id;
  final String? name;
  final String? personType;
  final String? mobileNo;
  final String? whatsappNo;
  final String? aadhaarMasked;
  final String? approvalStatus;
  final String? rejectionReason;
  final bool? isCheckedIn;
  final String? checkedInAt;
  final String? photoUrl;

  PassApplicationAttendee({
    this.id,
    this.name,
    this.personType,
    this.mobileNo,
    this.whatsappNo,
    this.aadhaarMasked,
    this.approvalStatus,
    this.rejectionReason,
    this.isCheckedIn,
    this.checkedInAt,
    this.photoUrl,
  });

  factory PassApplicationAttendee.fromJson(Map<String, dynamic> json) {
    return PassApplicationAttendee(
      id: json['id'] is num ? (json['id'] as num).toInt() : int.tryParse(json['id']?.toString() ?? ''),
      name: json['name'] as String?,
      personType: json['person_type'] as String?,
      mobileNo: json['mobile_no']?.toString(),
      whatsappNo: json['whatsapp_no']?.toString(),
      aadhaarMasked: json['aadhaar_masked'] as String?,
      approvalStatus: json['approval_status'] as String?,
      rejectionReason: json['rejection_reason'] as String?,
      isCheckedIn: json['is_checked_in'] is bool
          ? json['is_checked_in'] as bool
          : (json['is_checked_in']?.toString().toLowerCase() == 'true' || json['is_checked_in'] == 1),
      checkedInAt: json['checked_in_at'] as String?,
      photoUrl: json['photo_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'person_type': personType,
      'mobile_no': mobileNo,
      'whatsapp_no': whatsappNo,
      'aadhaar_masked': aadhaarMasked,
      'approval_status': approvalStatus,
      'rejection_reason': rejectionReason,
      'is_checked_in': isCheckedIn,
      'checked_in_at': checkedInAt,
      'photo_url': photoUrl,
    };
  }
}

