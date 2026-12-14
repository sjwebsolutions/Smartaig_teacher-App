import 'package:get/get.dart';
import '../api_service/fee_service.dart';
import '../models/fee_filter_model.dart';
import '../models/fee_report_model.dart';
import '../models/student_fee_detail_model.dart';

class FeeController extends GetxController {
  final FeeService _service = FeeService();

  final feeFilters = Rxn<FeeFilterModel>();
  final feeReport = Rxn<FeeReportModel>();
  final studentFeeDetail = Rxn<StudentFeeDetailModel>();

  final isLoading = false.obs;
  final isReportLoading = false.obs;
  final isStudentDetailLoading = false.obs;

  // Selected Filter States
  final selectedClass = Rxn<InchargeClassData>();
  final selectedMonthId = Rxn<int>();
  final selectedFeeMode = Rxn<String>();
  final selectedBalanceStatus = Rxn<String>();
  final searchQuery = "".obs;

  List<FeeStudentData> get filteredStudents {
    final allStudents = feeReport.value?.data?.students ?? [];
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return allStudents;

    return allStudents.where((student) {
      final name = (student.studentName ?? '').toLowerCase();
      final roll = (student.rollNo ?? '').toLowerCase();
      final adm = (student.admissionNumber ?? '').toLowerCase();
      final father = (student.fatherName ?? '').toLowerCase();
      final uniqueId = (student.studentUniqueId ?? '').toLowerCase();

      return name.contains(query) ||
          roll.contains(query) ||
          adm.contains(query) ||
          father.contains(query) ||
          uniqueId.contains(query);
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    fetchFeeFilters();

    // Re-fetch report automatically when dropdown filters change
    everAll([selectedClass, selectedMonthId, selectedFeeMode, selectedBalanceStatus], (_) {
      if (selectedClass.value != null) {
        fetchFeeReport();
      }
    });
  }

  Future<void> fetchFeeFilters({bool showLoading = true}) async {
    try {
      if (showLoading) isLoading.value = true;
      final result = await _service.getFeeBalanceFilters();
      feeFilters.value = result;

      // Set default selected filter values
      final data = result.data;
      if (data != null) {
        if (data.inchargeClasses != null && data.inchargeClasses!.isNotEmpty) {
          selectedClass.value = data.inchargeClasses!.first;
        }

        if (data.feeModes != null && data.feeModes!.isNotEmpty) {
          selectedFeeMode.value = data.feeModes!.first.value;
        }

        if (data.balanceStatuses != null && data.balanceStatuses!.isNotEmpty) {
          selectedBalanceStatus.value = data.balanceStatuses!.first.value;
        }

        if (data.tillDateMonthIds != null && data.tillDateMonthIds!.isNotEmpty) {
          selectedMonthId.value = data.tillDateMonthIds!.last;
        } else if (data.months != null && data.months!.isNotEmpty) {
          selectedMonthId.value = data.months!.first.id;
        }
      }

      if (selectedClass.value != null) {
        fetchFeeReport();
      }
    } catch (e) {
      print("Error fetching fee filters: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchFeeReport() async {
    try {
      isReportLoading.value = true;

      final Map<String, dynamic> queryParams = {};

      final cls = selectedClass.value;
      if (cls != null) {
        if (cls.classId != null) queryParams['class_id'] = cls.classId;
        if (cls.sectionId != null) queryParams['section_id'] = cls.sectionId;
        if (cls.streamId != null) queryParams['stream_id'] = cls.streamId;
      }

      if (selectedFeeMode.value != null) {
        queryParams['fee_mode'] = selectedFeeMode.value;
      }

      if (selectedBalanceStatus.value != null) {
        queryParams['balance_status'] = selectedBalanceStatus.value;
      }

      final reportResult = await _service.getFeeBalanceReport(queryParams);
      feeReport.value = reportResult;
    } catch (e) {
      print("Error fetching fee report: $e");
    } finally {
      isReportLoading.value = false;
    }
  }

  Future<void> fetchStudentFeeDetail(dynamic studentId) async {
    try {
      isStudentDetailLoading.value = true;
      studentFeeDetail.value = null;

      final Map<String, dynamic> queryParams = {};
      if (selectedFeeMode.value != null) {
        queryParams['fee_mode'] = selectedFeeMode.value;
      }

      final detailResult = await _service.getStudentFeeBalanceDetail(
        studentId,
        queryParameters: queryParams,
      );
      studentFeeDetail.value = detailResult;
    } catch (e) {
      print("Error fetching student fee details: $e");
    } finally {
      isStudentDetailLoading.value = false;
    }
  }
}
