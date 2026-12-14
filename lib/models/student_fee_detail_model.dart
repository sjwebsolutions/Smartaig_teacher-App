import 'fee_report_model.dart';

class StudentFeeDetailModel {
  bool? success;
  StudentFeeDetailContainerData? data;

  StudentFeeDetailModel({this.success, this.data});

  StudentFeeDetailModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    data = json['data'] != null ? StudentFeeDetailContainerData.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = <String, dynamic>{};
    map['success'] = success;
    if (data != null) {
      map['data'] = data!.toJson();
    }
    return map;
  }
}

class StudentFeeDetailContainerData {
  String? session;
  String? scope;
  String? feeMode;
  List<FeeIncludedMonth>? includedMonths;
  StudentFeeDetailedInfo? student;

  StudentFeeDetailContainerData({
    this.session,
    this.scope,
    this.feeMode,
    this.includedMonths,
    this.student,
  });

  StudentFeeDetailContainerData.fromJson(Map<String, dynamic> json) {
    session = json['session'];
    scope = json['scope'];
    feeMode = json['fee_mode'];

    if (json['included_months'] != null) {
      includedMonths = <FeeIncludedMonth>[];
      json['included_months'].forEach((v) {
        includedMonths!.add(FeeIncludedMonth.fromJson(v));
      });
    }

    student = json['student'] != null ? StudentFeeDetailedInfo.fromJson(json['student']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = <String, dynamic>{};
    map['session'] = session;
    map['scope'] = scope;
    map['fee_mode'] = feeMode;

    if (includedMonths != null) {
      map['included_months'] = includedMonths!.map((v) => v.toJson()).toList();
    }
    if (student != null) {
      map['student'] = student!.toJson();
    }
    return map;
  }
}

class StudentFeeDetailedInfo {
  int? studentId;
  String? studentUniqueId;
  String? studentName;
  String? admissionNumber;
  String? rollNo;
  String? fatherName;
  String? fatherMobile;
  dynamic classId;
  String? className;
  dynamic sectionId;
  String? sectionName;
  dynamic streamId;
  String? streamName;
  String? feeModeLabel;
  String? planTitle;
  num? totalFees;
  num? concession;
  num? discount;
  num? concessionAndDiscount;
  num? paidAmount;
  num? balance;
  bool? isCleared;
  List<FeeMonthlyBreakdownData>? monthlyBreakdown;

  StudentFeeDetailedInfo({
    this.studentId,
    this.studentUniqueId,
    this.studentName,
    this.admissionNumber,
    this.rollNo,
    this.fatherName,
    this.fatherMobile,
    this.classId,
    this.className,
    this.sectionId,
    this.sectionName,
    this.streamId,
    this.streamName,
    this.feeModeLabel,
    this.planTitle,
    this.totalFees,
    this.concession,
    this.discount,
    this.concessionAndDiscount,
    this.paidAmount,
    this.balance,
    this.isCleared,
    this.monthlyBreakdown,
  });

  StudentFeeDetailedInfo.fromJson(Map<String, dynamic> json) {
    studentId = json['student_id'];
    studentUniqueId = json['student_unique_id']?.toString();
    studentName = json['student_name'];
    admissionNumber = json['admission_number']?.toString();
    rollNo = json['roll_no']?.toString();
    fatherName = json['father_name'];
    fatherMobile = json['father_mobile']?.toString();
    classId = json['class_id'];
    className = json['class_name'];
    sectionId = json['section_id'];
    sectionName = json['section_name'];
    streamId = json['stream_id'];
    streamName = json['stream_name'];
    feeModeLabel = json['fee_mode_label'];
    planTitle = json['plan_title'];
    totalFees = json['total_fees'];
    concession = json['concession'];
    discount = json['discount'];
    concessionAndDiscount = json['concession_and_discount'];
    paidAmount = json['paid_amount'];
    balance = json['balance'];
    isCleared = json['is_cleared'];

    if (json['monthly_breakdown'] != null) {
      monthlyBreakdown = <FeeMonthlyBreakdownData>[];
      json['monthly_breakdown'].forEach((v) {
        monthlyBreakdown!.add(FeeMonthlyBreakdownData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = <String, dynamic>{};
    map['student_id'] = studentId;
    map['student_unique_id'] = studentUniqueId;
    map['student_name'] = studentName;
    map['admission_number'] = admissionNumber;
    map['roll_no'] = rollNo;
    map['father_name'] = fatherName;
    map['father_mobile'] = fatherMobile;
    map['class_id'] = classId;
    map['class_name'] = className;
    map['section_id'] = sectionId;
    map['section_name'] = sectionName;
    map['stream_id'] = streamId;
    map['stream_name'] = streamName;
    map['fee_mode_label'] = feeModeLabel;
    map['plan_title'] = planTitle;
    map['total_fees'] = totalFees;
    map['concession'] = concession;
    map['discount'] = discount;
    map['concession_and_discount'] = concessionAndDiscount;
    map['paid_amount'] = paidAmount;
    map['balance'] = balance;
    map['is_cleared'] = isCleared;

    if (monthlyBreakdown != null) {
      map['monthly_breakdown'] = monthlyBreakdown!.map((v) => v.toJson()).toList();
    }
    return map;
  }
}

class FeeMonthlyBreakdownData {
  int? monthId;
  String? monthName;
  String? displayName;
  num? billed;
  num? paid;
  num? discount;
  num? concession;
  num? balance;

  FeeMonthlyBreakdownData({
    this.monthId,
    this.monthName,
    this.displayName,
    this.billed,
    this.paid,
    this.discount,
    this.concession,
    this.balance,
  });

  FeeMonthlyBreakdownData.fromJson(Map<String, dynamic> json) {
    monthId = json['month_id'];
    monthName = json['month_name'];
    displayName = json['display_name'];
    billed = json['billed'];
    paid = json['paid'];
    discount = json['discount'];
    concession = json['concession'];
    balance = json['balance'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = <String, dynamic>{};
    map['month_id'] = monthId;
    map['month_name'] = monthName;
    map['display_name'] = displayName;
    map['billed'] = billed;
    map['paid'] = paid;
    map['discount'] = discount;
    map['concession'] = concession;
    map['balance'] = balance;
    return map;
  }
}
