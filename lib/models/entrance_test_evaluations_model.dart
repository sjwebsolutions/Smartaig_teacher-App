class EntranceTestEvaluationsModel {
  bool? success;
  EntranceTestEvaluationsData? data;

  EntranceTestEvaluationsModel({
    this.success,
    this.data,
  });

  factory EntranceTestEvaluationsModel.fromJson(Map<String, dynamic> json) {
    return EntranceTestEvaluationsModel(
      success: json['success'] as bool?,
      data: json['data'] != null
          ? EntranceTestEvaluationsData.fromJson(json['data'] as Map<String, dynamic>)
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

class EntranceTestEvaluationsData {
  bool? hasAssignedCandidates;
  EntranceTestEvaluationSummary? summary;
  List<EntranceTestClassItem>? classes;
  List<EntranceTestEvaluationCandidate>? candidates;

  EntranceTestEvaluationsData({
    this.hasAssignedCandidates,
    this.summary,
    this.classes,
    this.candidates,
  });

  factory EntranceTestEvaluationsData.fromJson(Map<String, dynamic> json) {
    return EntranceTestEvaluationsData(
      hasAssignedCandidates: json['has_assigned_candidates'] as bool?,
      summary: json['summary'] != null
          ? EntranceTestEvaluationSummary.fromJson(json['summary'] as Map<String, dynamic>)
          : null,
      classes: json['classes'] != null
          ? (json['classes'] as List)
              .map((v) => EntranceTestClassItem.fromJson(v as Map<String, dynamic>))
              .toList()
          : [],
      candidates: json['candidates'] != null
          ? (json['candidates'] as List)
              .map((v) => EntranceTestEvaluationCandidate.fromJson(v as Map<String, dynamic>))
              .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'has_assigned_candidates': hasAssignedCandidates,
      'summary': summary?.toJson(),
      'classes': classes?.map((v) => v.toJson()).toList(),
      'candidates': candidates?.map((v) => v.toJson()).toList(),
    };
  }
}

class EntranceTestEvaluationSummary {
  int? total;
  int? pending;
  int? draft;
  int? locked;

  EntranceTestEvaluationSummary({
    this.total,
    this.pending,
    this.draft,
    this.locked,
  });

  factory EntranceTestEvaluationSummary.fromJson(Map<String, dynamic> json) {
    return EntranceTestEvaluationSummary(
      total: json['total'] as int?,
      pending: json['pending'] as int?,
      draft: json['draft'] as int?,
      locked: json['locked'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total': total,
      'pending': pending,
      'draft': draft,
      'locked': locked,
    };
  }
}

class EntranceTestClassItem {
  int? id;
  String? name;

  EntranceTestClassItem({
    this.id,
    this.name,
  });

  factory EntranceTestClassItem.fromJson(Map<String, dynamic> json) {
    return EntranceTestClassItem(
      id: json['id'] as int?,
      name: json['name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}

class EntranceTestEvaluationCandidate {
  int? registrationId;
  String? refNumber;
  String? sessionYear;
  String? fullName;
  String? fatherName;
  String? className;
  String? streamName;
  String? testMode;
  int? attemptNo;
  String? submittedAt;
  String? evaluationStatus;
  num? grandTotalMarks;
  num? grandMaxMarks;
  num? percentage;
  String? resultStatus;
  String? studentImage;

  EntranceTestEvaluationCandidate({
    this.registrationId,
    this.refNumber,
    this.sessionYear,
    this.fullName,
    this.fatherName,
    this.className,
    this.streamName,
    this.testMode,
    this.attemptNo,
    this.submittedAt,
    this.evaluationStatus,
    this.grandTotalMarks,
    this.grandMaxMarks,
    this.percentage,
    this.resultStatus,
    this.studentImage,
  });

  factory EntranceTestEvaluationCandidate.fromJson(Map<String, dynamic> json) {
    return EntranceTestEvaluationCandidate(
      registrationId: json['registration_id'] as int?,
      refNumber: json['ref_number'] as String?,
      sessionYear: json['session_year'] as String?,
      fullName: json['full_name'] as String?,
      fatherName: json['father_name'] as String?,
      className: json['class_name'] as String?,
      streamName: json['stream_name'] as String?,
      testMode: json['test_mode'] as String?,
      attemptNo: json['attempt_no'] as int?,
      submittedAt: json['submitted_at'] as String?,
      evaluationStatus: json['evaluation_status'] as String?,
      grandTotalMarks: json['grand_total_marks'] as num?,
      grandMaxMarks: json['grand_max_marks'] as num?,
      percentage: json['percentage'] as num?,
      resultStatus: json['result_status'] as String?,
      studentImage: (json['student_image'] ?? json['photo_url'] ?? json['image'] ?? json['student_photo']) as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'registration_id': registrationId,
      'ref_number': refNumber,
      'session_year': sessionYear,
      'full_name': fullName,
      'father_name': fatherName,
      'class_name': className,
      'stream_name': streamName,
      'test_mode': testMode,
      'attempt_no': attemptNo,
      'submitted_at': submittedAt,
      'evaluation_status': evaluationStatus,
      'grand_total_marks': grandTotalMarks,
      'grand_max_marks': grandMaxMarks,
      'percentage': percentage,
      'result_status': resultStatus,
      'student_image': studentImage,
    };
  }
}
