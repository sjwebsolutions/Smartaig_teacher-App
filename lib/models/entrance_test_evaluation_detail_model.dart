class EntranceTestEvaluationDetailModel {
  bool? success;
  EntranceTestEvaluationDetailData? data;

  EntranceTestEvaluationDetailModel({this.success, this.data});

  factory EntranceTestEvaluationDetailModel.fromJson(Map<String, dynamic> json) {
    return EntranceTestEvaluationDetailModel(
      success: json['success'] as bool?,
      data: json['data'] != null
          ? EntranceTestEvaluationDetailData.fromJson(json['data'] as Map<String, dynamic>)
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

class EntranceTestEvaluationDetailData {
  EvaluationCandidateInfo? candidate;
  EvaluationPermissions? permissions;
  EvaluationConfig? config;
  EvaluationInfo? evaluation;
  List<EvaluationQuestionItem>? questions;

  EntranceTestEvaluationDetailData({
    this.candidate,
    this.permissions,
    this.config,
    this.evaluation,
    this.questions,
  });

  factory EntranceTestEvaluationDetailData.fromJson(Map<String, dynamic> json) {
    return EntranceTestEvaluationDetailData(
      candidate: json['candidate'] != null
          ? EvaluationCandidateInfo.fromJson(json['candidate'] as Map<String, dynamic>)
          : null,
      permissions: json['permissions'] != null
          ? EvaluationPermissions.fromJson(json['permissions'] as Map<String, dynamic>)
          : null,
      config: json['config'] != null
          ? EvaluationConfig.fromJson(json['config'] as Map<String, dynamic>)
          : null,
      evaluation: json['evaluation'] != null
          ? EvaluationInfo.fromJson(json['evaluation'] as Map<String, dynamic>)
          : null,
      questions: json['questions'] != null
          ? (json['questions'] as List)
              .map((v) => EvaluationQuestionItem.fromJson(v as Map<String, dynamic>))
              .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'candidate': candidate?.toJson(),
      'permissions': permissions?.toJson(),
      'config': config?.toJson(),
      'evaluation': evaluation?.toJson(),
      'questions': questions?.map((v) => v.toJson()).toList(),
    };
  }
}

class EvaluationCandidateInfo {
  int? registrationId;
  String? refNumber;
  String? fullName;
  String? fatherName;
  String? sessionYear;
  String? className;
  String? streamName;
  String? testMode;
  int? attemptNo;
  String? blueprintTitle;
  String? studentImage;

  EvaluationCandidateInfo({
    this.registrationId,
    this.refNumber,
    this.fullName,
    this.fatherName,
    this.sessionYear,
    this.className,
    this.streamName,
    this.testMode,
    this.attemptNo,
    this.blueprintTitle,
    this.studentImage,
  });

  factory EvaluationCandidateInfo.fromJson(Map<String, dynamic> json) {
    return EvaluationCandidateInfo(
      registrationId: json['registration_id'] as int?,
      refNumber: json['ref_number'] as String?,
      fullName: json['full_name'] as String?,
      fatherName: json['father_name'] as String?,
      sessionYear: json['session_year'] as String?,
      className: json['class_name'] as String?,
      streamName: json['stream_name'] as String?,
      testMode: json['test_mode'] as String?,
      attemptNo: json['attempt_no'] as int?,
      blueprintTitle: json['blueprint_title'] as String?,
      studentImage: (json['student_image'] ?? json['photo_url'] ?? json['image'] ?? json['student_photo']) as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'registration_id': registrationId,
      'ref_number': refNumber,
      'full_name': fullName,
      'father_name': fatherName,
      'session_year': sessionYear,
      'class_name': className,
      'stream_name': streamName,
      'test_mode': testMode,
      'attempt_no': attemptNo,
      'blueprint_title': blueprintTitle,
      'student_image': studentImage,
    };
  }
}

class EvaluationPermissions {
  bool? isLocked;
  bool? canEdit;

  EvaluationPermissions({this.isLocked, this.canEdit});

  factory EvaluationPermissions.fromJson(Map<String, dynamic> json) {
    return EvaluationPermissions(
      isLocked: json['is_locked'] as bool?,
      canEdit: json['can_edit'] as bool?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'is_locked': isLocked,
      'can_edit': canEdit,
    };
  }
}

class EvaluationConfig {
  bool? isOnline;
  num? writtenMaxMarks;
  bool? oralEnabled;
  num? oralMaxMarks;
  bool? handwritingEnabled;
  num? handwritingMaxMarks;
  List<String>? handwritingGrades;
  num? grandMaxMarks;
  num? passingMarks;
  dynamic offlinePaper;

  EvaluationConfig({
    this.isOnline,
    this.writtenMaxMarks,
    this.oralEnabled,
    this.oralMaxMarks,
    this.handwritingEnabled,
    this.handwritingMaxMarks,
    this.handwritingGrades,
    this.grandMaxMarks,
    this.passingMarks,
    this.offlinePaper,
  });

  factory EvaluationConfig.fromJson(Map<String, dynamic> json) {
    return EvaluationConfig(
      isOnline: json['is_online'] as bool?,
      writtenMaxMarks: json['written_max_marks'] as num?,
      oralEnabled: json['oral_enabled'] as bool?,
      oralMaxMarks: json['oral_max_marks'] as num?,
      handwritingEnabled: json['handwriting_enabled'] as bool?,
      handwritingMaxMarks: json['handwriting_max_marks'] as num?,
      handwritingGrades: json['handwriting_grades'] != null
          ? List<String>.from(json['handwriting_grades'] as List)
          : [],
      grandMaxMarks: json['grand_max_marks'] as num?,
      passingMarks: json['passing_marks'] as num?,
      offlinePaper: json['offline_paper'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'is_online': isOnline,
      'written_max_marks': writtenMaxMarks,
      'oral_enabled': oralEnabled,
      'oral_max_marks': oralMaxMarks,
      'handwriting_enabled': handwritingEnabled,
      'handwriting_max_marks': handwritingMaxMarks,
      'handwriting_grades': handwritingGrades,
      'grand_max_marks': grandMaxMarks,
      'passing_marks': passingMarks,
      'offline_paper': offlinePaper,
    };
  }
}

class EvaluationInfo {
  int? id;
  String? evaluationStatus;
  num? writtenAutoSuggestedTotal;
  num? writtenAwardedTotal;
  num? oralInterviewMarks;
  String? oralInterviewRemarks;
  num? handwritingMarks;
  String? handwritingGrade;
  String? handwritingSampleUrl;
  num? grandTotalMarks;
  num? grandMaxMarks;
  num? percentage;
  String? resultStatus;
  String? overallRemarks;
  String? lockedAt;

  EvaluationInfo({
    this.id,
    this.evaluationStatus,
    this.writtenAutoSuggestedTotal,
    this.writtenAwardedTotal,
    this.oralInterviewMarks,
    this.oralInterviewRemarks,
    this.handwritingMarks,
    this.handwritingGrade,
    this.handwritingSampleUrl,
    this.grandTotalMarks,
    this.grandMaxMarks,
    this.percentage,
    this.resultStatus,
    this.overallRemarks,
    this.lockedAt,
  });

  factory EvaluationInfo.fromJson(Map<String, dynamic> json) {
    return EvaluationInfo(
      id: json['id'] as int?,
      evaluationStatus: json['evaluation_status'] as String?,
      writtenAutoSuggestedTotal: json['written_auto_suggested_total'] as num?,
      writtenAwardedTotal: json['written_awarded_total'] as num?,
      oralInterviewMarks: json['oral_interview_marks'] as num?,
      oralInterviewRemarks: json['oral_interview_remarks'] as String?,
      handwritingMarks: json['handwriting_marks'] as num?,
      handwritingGrade: json['handwriting_grade'] as String?,
      handwritingSampleUrl: json['handwriting_sample_url'] as String?,
      grandTotalMarks: json['grand_total_marks'] as num?,
      grandMaxMarks: json['grand_max_marks'] as num?,
      percentage: json['percentage'] as num?,
      resultStatus: json['result_status'] as String?,
      overallRemarks: json['overall_remarks'] as String?,
      lockedAt: json['locked_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'evaluation_status': evaluationStatus,
      'written_auto_suggested_total': writtenAutoSuggestedTotal,
      'written_awarded_total': writtenAwardedTotal,
      'oral_interview_marks': oralInterviewMarks,
      'oral_interview_remarks': oralInterviewRemarks,
      'handwriting_marks': handwritingMarks,
      'handwriting_grade': handwritingGrade,
      'handwriting_sample_url': handwritingSampleUrl,
      'grand_total_marks': grandTotalMarks,
      'grand_max_marks': grandMaxMarks,
      'percentage': percentage,
      'result_status': resultStatus,
      'overall_remarks': overallRemarks,
      'locked_at': lockedAt,
    };
  }
}

class EvaluationQuestionItem {
  int? id;
  String? questionType;
  bool? isObjective;
  String? sectionTitle;
  String? subjectName;
  String? questionText;
  String? imageUrl;
  List<dynamic>? options;
  List<dynamic>? leftItems;
  List<dynamic>? rightItems;
  int? wordLimit;
  dynamic answerKey;
  num? maxMarks;
  dynamic studentAnswer;
  String? answeredAt;
  String? answerKeySummary;
  bool? systemIsCorrect;
  num? systemSuggestedMarks;
  num? teacherAwardedMarks;
  String? teacherRemark;

  EvaluationQuestionItem({
    this.id,
    this.questionType,
    this.isObjective,
    this.sectionTitle,
    this.subjectName,
    this.questionText,
    this.imageUrl,
    this.options,
    this.leftItems,
    this.rightItems,
    this.wordLimit,
    this.answerKey,
    this.maxMarks,
    this.studentAnswer,
    this.answeredAt,
    this.answerKeySummary,
    this.systemIsCorrect,
    this.systemSuggestedMarks,
    this.teacherAwardedMarks,
    this.teacherRemark,
  });

  factory EvaluationQuestionItem.fromJson(Map<String, dynamic> json) {
    return EvaluationQuestionItem(
      id: json['id'] as int?,
      questionType: json['question_type'] as String?,
      isObjective: json['is_objective'] as bool?,
      sectionTitle: json['section_title'] as String?,
      subjectName: json['subject_name'] as String?,
      questionText: json['question_text'] as String?,
      imageUrl: json['image_url'] as String?,
      options: json['options'] as List<dynamic>?,
      leftItems: json['left_items'] as List<dynamic>?,
      rightItems: json['right_items'] as List<dynamic>?,
      wordLimit: json['word_limit'] as int?,
      answerKey: json['answer_key'],
      maxMarks: json['max_marks'] as num?,
      studentAnswer: json['student_answer'],
      answeredAt: json['answered_at'] as String?,
      answerKeySummary: json['answer_key_summary'] as String?,
      systemIsCorrect: json['system_is_correct'] as bool?,
      systemSuggestedMarks: json['system_suggested_marks'] as num?,
      teacherAwardedMarks: json['teacher_awarded_marks'] as num?,
      teacherRemark: json['teacher_remark'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'question_type': questionType,
      'is_objective': isObjective,
      'section_title': sectionTitle,
      'subject_name': subjectName,
      'question_text': questionText,
      'image_url': imageUrl,
      'options': options,
      'left_items': leftItems,
      'right_items': rightItems,
      'word_limit': wordLimit,
      'answer_key': answerKey,
      'max_marks': maxMarks,
      'student_answer': studentAnswer,
      'answered_at': answeredAt,
      'answer_key_summary': answerKeySummary,
      'system_is_correct': systemIsCorrect,
      'system_suggested_marks': systemSuggestedMarks,
      'teacher_awarded_marks': teacherAwardedMarks,
      'teacher_remark': teacherRemark,
    };
  }
}
