class EntranceTestQueueModel {
  bool? success;
  EntranceTestQueueData? data;

  EntranceTestQueueModel({this.success, this.data});

  factory EntranceTestQueueModel.fromJson(Map<String, dynamic> json) {
    return EntranceTestQueueModel(
      success: json['success'] as bool?,
      data: json['data'] != null
          ? EntranceTestQueueData.fromJson(json['data'] as Map<String, dynamic>)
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

class EntranceTestQueueData {
  String? verificationMethod;
  int? pendingCount;
  List<EntranceTestQueueItem>? pendingQueue;
  List<EntranceTestQueueItem>? recentVerified;
  bool? hasAssignedCandidates;

  EntranceTestQueueData({
    this.verificationMethod,
    this.pendingCount,
    this.pendingQueue,
    this.recentVerified,
    this.hasAssignedCandidates,
  });

  factory EntranceTestQueueData.fromJson(Map<String, dynamic> json) {
    return EntranceTestQueueData(
      verificationMethod: json['verification_method'] as String?,
      pendingCount: json['pending_count'] as int?,
      pendingQueue: json['pending_queue'] != null
          ? (json['pending_queue'] as List)
              .map((v) => EntranceTestQueueItem.fromJson(v as Map<String, dynamic>))
              .toList()
          : [],
      recentVerified: json['recent_verified'] != null
          ? (json['recent_verified'] as List)
              .map((v) => EntranceTestQueueItem.fromJson(v as Map<String, dynamic>))
              .toList()
          : [],
      hasAssignedCandidates: json['has_assigned_candidates'] as bool?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'verification_method': verificationMethod,
      'pending_count': pendingCount,
      'pending_queue': pendingQueue?.map((v) => v.toJson()).toList(),
      'recent_verified': recentVerified?.map((v) => v.toJson()).toList(),
      'has_assigned_candidates': hasAssignedCandidates,
    };
  }
}

class AssignedTeacher {
  int? id;
  String? name;
  String? uid;

  AssignedTeacher({
    this.id,
    this.name,
    this.uid,
  });

  factory AssignedTeacher.fromJson(Map<String, dynamic> json) {
    return AssignedTeacher(
      id: json['id'] as int?,
      name: json['name'] as String?,
      uid: json['uid'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'uid': uid,
    };
  }
}

class EntranceTestQueueItem {
  int? verificationId;
  String? verificationCode;
  String? expiresAt;
  int? registrationId;
  String? refNumber;
  String? fullName;
  String? fatherName;
  String? fatherMobile;
  String? className;
  String? streamName;
  String? studentImage;
  AssignedTeacher? assignedTeacher;
  String? examPattern;
  int? durationMinutes;
  String? status;
  String? verifiedVia;
  String? verifiedAt;

  EntranceTestQueueItem({
    this.verificationId,
    this.verificationCode,
    this.expiresAt,
    this.registrationId,
    this.refNumber,
    this.fullName,
    this.fatherName,
    this.fatherMobile,
    this.className,
    this.streamName,
    this.studentImage,
    this.assignedTeacher,
    this.examPattern,
    this.durationMinutes,
    this.status,
    this.verifiedVia,
    this.verifiedAt,
  });

  factory EntranceTestQueueItem.fromJson(Map<String, dynamic> json) {
    return EntranceTestQueueItem(
      verificationId: json['verification_id'] as int?,
      verificationCode: json['verification_code'] as String?,
      expiresAt: json['expires_at'] as String?,
      registrationId: json['registration_id'] as int?,
      refNumber: json['ref_number'] as String?,
      fullName: json['full_name'] as String?,
      fatherName: json['father_name'] as String?,
      fatherMobile: json['father_mobile'] as String?,
      className: json['class_name'] as String?,
      streamName: json['stream_name'] as String?,
      studentImage: (json['student_image'] ?? json['image'] ?? json['photo'] ?? json['avatar']) as String?,
      assignedTeacher: json['assigned_teacher'] != null
          ? AssignedTeacher.fromJson(json['assigned_teacher'] as Map<String, dynamic>)
          : null,
      examPattern: json['exam_pattern'] as String?,
      durationMinutes: json['duration_minutes'] as int?,
      status: json['status'] as String?,
      verifiedVia: json['verified_via'] as String?,
      verifiedAt: json['verified_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'verification_id': verificationId,
      'verification_code': verificationCode,
      'expires_at': expiresAt,
      'registration_id': registrationId,
      'ref_number': refNumber,
      'full_name': fullName,
      'father_name': fatherName,
      'father_mobile': fatherMobile,
      'class_name': className,
      'stream_name': streamName,
      'student_image': studentImage,
      'assigned_teacher': assignedTeacher?.toJson(),
      'exam_pattern': examPattern,
      'duration_minutes': durationMinutes,
      'status': status,
      'verified_via': verifiedVia,
      'verified_at': verifiedAt,
    };
  }
}
