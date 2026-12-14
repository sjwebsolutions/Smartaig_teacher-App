class FeeFilterModel {
  bool? success;
  FeeFilterData? data;

  FeeFilterModel({this.success, this.data});

  FeeFilterModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    data = json['data'] != null ? FeeFilterData.fromJson(json['data']) : null;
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

class FeeFilterData {
  String? session;
  int? academicYearId;
  String? defaultScope;
  List<InchargeClassData>? inchargeClasses;
  List<FeeMonthData>? months;
  List<int>? tillDateMonthIds;
  List<FeeModeData>? feeModes;
  List<BalanceStatusData>? balanceStatuses;

  FeeFilterData({
    this.session,
    this.academicYearId,
    this.defaultScope,
    this.inchargeClasses,
    this.months,
    this.tillDateMonthIds,
    this.feeModes,
    this.balanceStatuses,
  });

  FeeFilterData.fromJson(Map<String, dynamic> json) {
    session = json['session'];
    academicYearId = json['academic_year_id'];
    defaultScope = json['default_scope'];

    if (json['incharge_classes'] != null) {
      inchargeClasses = <InchargeClassData>[];
      json['incharge_classes'].forEach((v) {
        inchargeClasses!.add(InchargeClassData.fromJson(v));
      });
    }

    if (json['months'] != null) {
      months = <FeeMonthData>[];
      json['months'].forEach((v) {
        months!.add(FeeMonthData.fromJson(v));
      });
    }

    if (json['till_date_month_ids'] != null) {
      tillDateMonthIds = List<int>.from(json['till_date_month_ids']);
    }

    if (json['fee_modes'] != null) {
      feeModes = <FeeModeData>[];
      json['fee_modes'].forEach((v) {
        feeModes!.add(FeeModeData.fromJson(v));
      });
    }

    if (json['balance_statuses'] != null) {
      balanceStatuses = <BalanceStatusData>[];
      json['balance_statuses'].forEach((v) {
        balanceStatuses!.add(BalanceStatusData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = <String, dynamic>{};
    map['session'] = session;
    map['academic_year_id'] = academicYearId;
    map['default_scope'] = defaultScope;

    if (inchargeClasses != null) {
      map['incharge_classes'] = inchargeClasses!.map((v) => v.toJson()).toList();
    }
    if (months != null) {
      map['months'] = months!.map((v) => v.toJson()).toList();
    }
    if (tillDateMonthIds != null) {
      map['till_date_month_ids'] = tillDateMonthIds;
    }
    if (feeModes != null) {
      map['fee_modes'] = feeModes!.map((v) => v.toJson()).toList();
    }
    if (balanceStatuses != null) {
      map['balance_statuses'] = balanceStatuses!.map((v) => v.toJson()).toList();
    }
    return map;
  }
}

class InchargeClassData {
  dynamic classId;
  String? className;
  dynamic sectionId;
  String? sectionName;
  dynamic streamId;
  String? streamName;
  String? displayName;

  InchargeClassData({
    this.classId,
    this.className,
    this.sectionId,
    this.sectionName,
    this.streamId,
    this.streamName,
    this.displayName,
  });

  InchargeClassData.fromJson(Map<String, dynamic> json) {
    classId = json['class_id'];
    className = json['class_name'];
    sectionId = json['section_id'];
    sectionName = json['section_name'];
    streamId = json['stream_id'];
    streamName = json['stream_name'];
    displayName = json['display_name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = <String, dynamic>{};
    map['class_id'] = classId;
    map['class_name'] = className;
    map['section_id'] = sectionId;
    map['section_name'] = sectionName;
    map['stream_id'] = streamId;
    map['stream_name'] = streamName;
    map['display_name'] = displayName;
    return map;
  }
}

class FeeMonthData {
  int? id;
  String? monthName;
  String? displayName;
  int? sortOrder;
  bool? isTillDate;

  FeeMonthData({
    this.id,
    this.monthName,
    this.displayName,
    this.sortOrder,
    this.isTillDate,
  });

  FeeMonthData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    monthName = json['month_name'];
    displayName = json['display_name'];
    sortOrder = json['sort_order'];
    isTillDate = json['is_till_date'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = <String, dynamic>{};
    map['id'] = id;
    map['month_name'] = monthName;
    map['display_name'] = displayName;
    map['sort_order'] = sortOrder;
    map['is_till_date'] = isTillDate;
    return map;
  }
}

class FeeModeData {
  String? value;
  String? label;

  FeeModeData({this.value, this.label});

  FeeModeData.fromJson(Map<String, dynamic> json) {
    value = json['value'];
    label = json['label'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = <String, dynamic>{};
    map['value'] = value;
    map['label'] = label;
    return map;
  }
}

class BalanceStatusData {
  String? value;
  String? label;

  BalanceStatusData({this.value, this.label});

  BalanceStatusData.fromJson(Map<String, dynamic> json) {
    value = json['value'];
    label = json['label'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = <String, dynamic>{};
    map['value'] = value;
    map['label'] = label;
    return map;
  }
}
