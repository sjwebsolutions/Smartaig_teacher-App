import 'package:get/get.dart';
import '../controller/admission_enquiry_controller.dart';

class AdmissionEnquiryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AdmissionEnquiryController>(() => AdmissionEnquiryController());
  }
}
