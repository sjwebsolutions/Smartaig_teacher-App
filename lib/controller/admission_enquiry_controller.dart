import 'package:get/get.dart';
import '../api_service/admission_enquiry_service.dart';
import '../models/admission_enquiry_model.dart';
import '../models/admission_enquiry_detail_model.dart';
import '../models/admission_enquiry_classes_model.dart';
import '../utils/app_snackbar.dart';

class AdmissionEnquiryController extends GetxController {
  final AdmissionEnquiryService _service = AdmissionEnquiryService();

  // List related
  final isLoading = false.obs;
  final isMoreLoading = false.obs;
  final hasFetched = false.obs;
  final errorMessage = "".obs;

  final enquiriesModel = Rxn<AdmissionEnquiryModel>();
  final enquiriesList = <AdmissionEnquiryData>[].obs;

  final currentPage = 1.obs;
  final lastPage = 1.obs;
  final totalCount = 0.obs;

  final selectedStatus = "".obs;
  final searchQuery = "".obs;

  // Classes related
  final isClassesLoading = false.obs;
  final classesList = <AdmissionEnquiryClassItem>[].obs;

  // Detail related
  final isDetailLoading = false.obs;
  final detailData = Rxn<AdmissionEnquiryDetailData>();
  final detailErrorMessage = "".obs;

  // Create enquiry related
  final isCreatingEnquiry = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchAdmissionEnquiries();
    fetchAdmissionEnquiryClasses();
  }

  Future<void> fetchAdmissionEnquiries({bool isRefresh = false}) async {
    try {
      if (isRefresh) {
        currentPage.value = 1;
      } else if (!hasFetched.value) {
        isLoading.value = true;
      }
      errorMessage.value = "";

      final response = await _service.getAdmissionEnquiries(
        page: currentPage.value,
        status: selectedStatus.value.isNotEmpty ? selectedStatus.value : null,
        search: searchQuery.value.isNotEmpty ? searchQuery.value : null,
      );

      enquiriesModel.value = response;

      if (isRefresh || currentPage.value == 1) {
        enquiriesList.value = response.data ?? [];
      } else {
        enquiriesList.addAll(response.data ?? []);
      }

      if (response.meta != null) {
        currentPage.value = response.meta!.currentPage ?? 1;
        lastPage.value = response.meta!.lastPage ?? 1;
        totalCount.value = response.meta!.total ?? 0;
      }

      hasFetched.value = true;
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
      isMoreLoading.value = false;
    }
  }

  Future<void> loadMore() async {
    if (currentPage.value < lastPage.value && !isMoreLoading.value) {
      isMoreLoading.value = true;
      currentPage.value += 1;
      await fetchAdmissionEnquiries();
    }
  }

  void filterByStatus(String status) {
    selectedStatus.value = status;
    fetchAdmissionEnquiries(isRefresh: true);
  }

  void searchEnquiries(String query) {
    searchQuery.value = query;
    fetchAdmissionEnquiries(isRefresh: true);
  }

  // Follow-up related
  final isAddingFollowup = false.obs;

  Future<void> fetchAdmissionEnquiryDetail(dynamic id) async {
    try {
      isDetailLoading.value = true;
      detailErrorMessage.value = "";
      detailData.value = null;

      final response = await _service.getAdmissionEnquiryDetail(id);
      detailData.value = response.data;
    } catch (e) {
      detailErrorMessage.value = e.toString();
    } finally {
      isDetailLoading.value = false;
    }
  }

  Future<bool> addFollowupNote(dynamic enquiryId, String note) async {
    try {
      isAddingFollowup.value = true;
      final response = await _service.addFollowupNote(enquiryId, note);

      if (response.success == true) {
        AppSnackBar.success(response.message ?? "Follow-up note added successfully.");
        await fetchAdmissionEnquiryDetail(enquiryId);
        return true;
      } else {
        AppSnackBar.error(response.message ?? "Failed to add follow-up note.");
        return false;
      }
    } catch (e) {
      AppSnackBar.error(e.toString());
      return false;
    } finally {
      isAddingFollowup.value = false;
    }
  }

  Future<void> fetchAdmissionEnquiryClasses() async {
    try {
      isClassesLoading.value = true;
      final response = await _service.getAdmissionEnquiryClasses();
      if (response.success == true && response.data != null) {
        classesList.value = response.data!;
      }
    } catch (_) {} finally {
      isClassesLoading.value = false;
    }
  }

  Future<bool> createAdmissionEnquiry(
    Map<String, dynamic> fields, {
    String? studentImagePath,
  }) async {
    try {
      isCreatingEnquiry.value = true;
      final response = await _service.createAdmissionEnquiry(
        fields,
        studentImagePath: studentImagePath,
      );

      if (response.success == true) {
        AppSnackBar.success(response.message ?? "Admission enquiry registered successfully.");
        await fetchAdmissionEnquiries(isRefresh: true);
        return true;
      } else {
        AppSnackBar.error(response.message ?? "Failed to create admission enquiry.");
        return false;
      }
    } catch (e) {
      AppSnackBar.error(e.toString());
      return false;
    } finally {
      isCreatingEnquiry.value = false;
    }
  }
}
