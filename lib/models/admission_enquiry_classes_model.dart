class AdmissionEnquiryClassesModel {
  bool? success;
  List<AdmissionEnquiryClassItem>? data;

  AdmissionEnquiryClassesModel({
    this.success,
    this.data,
  });

  factory AdmissionEnquiryClassesModel.fromJson(Map<String, dynamic> json) {
    return AdmissionEnquiryClassesModel(
      success: json['success'] as bool?,
      data: (json['data'] as List<dynamic>?)
          ?.map((v) => AdmissionEnquiryClassItem.fromJson(v as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'data': data?.map((v) => v.toJson()).toList(),
    };
  }
}

class AdmissionEnquiryClassItem {
  int? id;
  String? name;

  AdmissionEnquiryClassItem({
    this.id,
    this.name,
  });

  factory AdmissionEnquiryClassItem.fromJson(Map<String, dynamic> json) {
    return AdmissionEnquiryClassItem(
      id: json['id'] is num
          ? (json['id'] as num).toInt()
          : int.tryParse(json['id']?.toString() ?? ''),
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
