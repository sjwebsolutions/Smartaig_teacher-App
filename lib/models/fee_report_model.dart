class FeeReportModel {
  bool? success;
  FeeReportData? data;

  FeeReportModel({this.success, this.data});

  FeeReportModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    data = json['data'] != null ? FeeReportData.fromJson(json['data']) : null;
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

class FeeReportData {
  String? session;
  String? scope;
  String? feeMode;
  String? balanceStatus;
  List<FeeIncludedMonth>? includedMonths;
  FeeSummaryData? summary;
  List<FeeStudentData>? students;
  FeePaginationData? pagination;

  FeeReportData({
    this.session,
    this.scope,
    this.feeMode,
    this.balanceStatus,
    this.includedMonths,
    this.summary,
    this.students,
    this.pagination,
  });

  FeeReportData.fromJson(Map<String, dynamic> json) {
    session = json['session'];
    scope = json['scope'];
    feeMode = json['fee_mode'];
    balanceStatus = json['balance_status'];

    if (json['included_months'] != null) {
      includedMonths = <FeeIncludedMonth>[];
      json['included_months'].forEach((v) {
        includedMonths!.add(FeeIncludedMonth.fromJson(v));
      });
    }

    summary = json['summary'] != null ? FeeSummaryData.fromJson(json['summary']) : null;

    if (json['students'] != null) {
      students = <FeeStudentData>[];
      json['students'].forEach((v) {
        students!.add(FeeStudentData.fromJson(v));
      });
    }

    pagination = json['pagination'] != null ? FeePaginationData.fromJson(json['pagination']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = <String, dynamic>{};
    map['session'] = session;
    map['scope'] = scope;
    map['fee_mode'] = feeMode;
    map['balance_status'] = balanceStatus;

    if (includedMonths != null) {
      map['included_months'] = includedMonths!.map((v) => v.toJson()).toList();
    }
    if (summary != null) {
      map['summary'] = summary!.toJson();
    }
    if (students != null) {
      map['students'] = students!.map((v) => v.toJson()).toList();
    }
    if (pagination != null) {
      map['pagination'] = pagination!.toJson();
    }
    return map;
  }
}

class FeeIncludedMonth {
  int? id;
  String? monthName;
  String? displayName;

  FeeIncludedMonth({this.id, this.monthName, this.displayName});

  FeeIncludedMonth.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    monthName = json['month_name'];
    displayName = json['display_name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = <String, dynamic>{};
    map['id'] = id;
    map['month_name'] = monthName;
    map['display_name'] = displayName;
    return map;
  }
}

class FeeSummaryData {
  int? totalStudents;
  int? dueStudentsCount;
  int? clearedStudentsCount;
  num? totalFees;
  num? totalPaid;
  num? totalDiscount;
  num? totalConcession;
  num? totalBalance;

  FeeSummaryData({
    this.totalStudents,
    this.dueStudentsCount,
    this.clearedStudentsCount,
    this.totalFees,
    this.totalPaid,
    this.totalDiscount,
    this.totalConcession,
    this.totalBalance,
  });

  FeeSummaryData.fromJson(Map<String, dynamic> json) {
    totalStudents = json['total_students'];
    dueStudentsCount = json['due_students_count'];
    clearedStudentsCount = json['cleared_students_count'];
    totalFees = json['total_fees'];
    totalPaid = json['total_paid'];
    totalDiscount = json['total_discount'];
    totalConcession = json['total_concession'];
    totalBalance = json['total_balance'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = <String, dynamic>{};
    map['total_students'] = totalStudents;
    map['due_students_count'] = dueStudentsCount;
    map['cleared_students_count'] = clearedStudentsCount;
    map['total_fees'] = totalFees;
    map['total_paid'] = totalPaid;
    map['total_discount'] = totalDiscount;
    map['total_concession'] = totalConcession;
    map['total_balance'] = totalBalance;
    return map;
  }
}

class FeeStudentData {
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

  FeeStudentData({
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
  });

  FeeStudentData.fromJson(Map<String, dynamic> json) {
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
    return map;
  }
}

class FeePaginationData {
  int? currentPage;
  int? perPage;
  int? total;
  int? lastPage;
  bool? hasMore;

  FeePaginationData({
    this.currentPage,
    this.perPage,
    this.total,
    this.lastPage,
    this.hasMore,
  });

  FeePaginationData.fromJson(Map<String, dynamic> json) {
    currentPage = json['current_page'];
    perPage = json['per_page'];
    total = json['total'];
    lastPage = json['last_page'];
    hasMore = json['has_more'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = <String, dynamic>{};
    map['current_page'] = currentPage;
    map['per_page'] = perPage;
    map['total'] = total;
    map['last_page'] = lastPage;
    map['has_more'] = hasMore;
    return map;
  }
}
