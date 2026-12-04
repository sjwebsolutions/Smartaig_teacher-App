import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../controller/admission_enquiry_controller.dart';
import '../themes/appColors_&_styles/app_Colors.dart';
import '../themes/app_bar/app_top_bar.dart';

class AddAdmissionEnquiryScreen extends StatefulWidget {
  const AddAdmissionEnquiryScreen({super.key});

  @override
  State<AddAdmissionEnquiryScreen> createState() => _AddAdmissionEnquiryScreenState();
}

class _AddAdmissionEnquiryScreenState extends State<AddAdmissionEnquiryScreen> {
  final _formKey = GlobalKey<FormState>();

  // Image Picker
  File? _selectedImage;

  // Controllers
  final fullNameController = TextEditingController();
  final dobController = TextEditingController();
  final aadhaarController = TextEditingController();
  final fatherNameController = TextEditingController();
  final fatherMobileController = TextEditingController();
  final motherNameController = TextEditingController();
  final motherMobileController = TextEditingController();
  final alternateContactController = TextEditingController();
  final addressController = TextEditingController();
  final localityController = TextEditingController();
  final cityController = TextEditingController();
  final stateController = TextEditingController();
  final pincodeController = TextEditingController();
  final categoryController = TextEditingController();
  final religionController = TextEditingController();
  final casteController = TextEditingController();
  final previousSchoolController = TextEditingController();
  final lastClassController = TextEditingController();
  final reasonLeavingController = TextEditingController();
  final remarksController = TextEditingController();

  String selectedGender = 'male';
  int? selectedClassId;
  String? selectedInterestLevel;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final controller = Get.isRegistered<AdmissionEnquiryController>()
        ? Get.find<AdmissionEnquiryController>()
        : Get.put(AdmissionEnquiryController());
    if (controller.classesList.isEmpty) {
      controller.fetchAdmissionEnquiryClasses();
    }
  }

  @override
  void dispose() {
    fullNameController.dispose();
    dobController.dispose();
    aadhaarController.dispose();
    fatherNameController.dispose();
    fatherMobileController.dispose();
    motherNameController.dispose();
    motherMobileController.dispose();
    alternateContactController.dispose();
    addressController.dispose();
    localityController.dispose();
    cityController.dispose();
    stateController.dispose();
    pincodeController.dispose();
    categoryController.dispose();
    religionController.dispose();
    casteController.dispose();
    previousSchoolController.dispose();
    lastClassController.dispose();
    reasonLeavingController.dispose();
    remarksController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        imageQuality: 80,
      );
      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
        });
      }
    } catch (e) {
      Get.snackbar("Image Selection Error", e.toString(),
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  void _showImageSourceDialog() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Select Student Photo",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    Get.back();
                    _pickImage(ImageSource.camera);
                  },
                  icon: const Icon(Icons.camera_alt_rounded, color: Colors.white),
                  label: const Text("Camera", style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    Get.back();
                    _pickImage(ImageSource.gallery);
                  },
                  icon: const Icon(Icons.photo_library_rounded, color: Colors.white),
                  label: const Text("Gallery", style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 4)),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        dobController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<AdmissionEnquiryController>()
        ? Get.find<AdmissionEnquiryController>()
        : Get.put(AdmissionEnquiryController());

    return Container(
      decoration: BoxDecoration(
        gradient: AppGradients.primary(
          begin: Alignment.topLeft,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: const AppTopBar(
          backgroundColor: Colors.transparent,
          title: "Add Admission Enquiry",
          showBack: true,
          showDivider: false,
        ),
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                children: [
                  // Student Photo Selection
                  _buildSectionCard(
                    title: "Student Photo",
                    icon: Icons.camera_alt_outlined,
                    children: [
                      Center(
                        child: Column(
                          children: [
                            GestureDetector(
                              onTap: _showImageSourceDialog,
                              child: Stack(
                                children: [
                                  CircleAvatar(
                                    radius: 40,
                                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                                    backgroundImage: _selectedImage != null ? FileImage(_selectedImage!) : null,
                                    child: _selectedImage == null
                                        ? const Icon(Icons.person_add_alt_1_rounded, size: 40, color: AppColors.primary)
                                        : null,
                                  ),
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: const BoxDecoration(
                                        color: AppColors.primary,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.camera_alt, color: Colors.white, size: 14),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _selectedImage != null ? "Tap to change photo" : "Tap to upload photo (Optional)",
                              style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                            ),
                            if (_selectedImage != null)
                              TextButton(
                                onPressed: () => setState(() => _selectedImage = null),
                                child: const Text("Remove Photo", style: TextStyle(color: Colors.red, fontSize: 11)),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Student Basic Info
                  _buildSectionCard(
                    title: "Student Information",
                    icon: Icons.person_rounded,
                    children: [
                      _buildTextField(
                        controller: fullNameController,
                        label: "Full Name *",
                        hint: "Enter student full name",
                        icon: Icons.person_outline_rounded,
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return "Full name is required";
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),

                      // Gender Radio / Selection
                      const Text("Gender *", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Expanded(
                            child: ChoiceChip(
                              label: const Center(child: Text("Male", style: TextStyle(fontSize: 12))),
                              selected: selectedGender == 'male',
                              selectedColor: AppColors.primary,
                              labelStyle: TextStyle(color: selectedGender == 'male' ? Colors.white : AppColors.primary),
                              onSelected: (_) => setState(() => selectedGender = 'male'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ChoiceChip(
                              label: const Center(child: Text("Female", style: TextStyle(fontSize: 12))),
                              selected: selectedGender == 'female',
                              selectedColor: AppColors.primary,
                              labelStyle: TextStyle(color: selectedGender == 'female' ? Colors.white : AppColors.primary),
                              onSelected: (_) => setState(() => selectedGender = 'female'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ChoiceChip(
                              label: const Center(child: Text("Other", style: TextStyle(fontSize: 12))),
                              selected: selectedGender == 'other',
                              selectedColor: AppColors.primary,
                              labelStyle: TextStyle(color: selectedGender == 'other' ? Colors.white : AppColors.primary),
                              onSelected: (_) => setState(() => selectedGender = 'other'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Class Seeking Dropdown
                      const Text("Class Seeking", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey)),
                      const SizedBox(height: 4),
                      Obx(() {
                        final classes = controller.classesList;
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<int>(
                              value: selectedClassId,
                              borderRadius: BorderRadius.circular(12),
                              dropdownColor: Colors.white,
                              hint: Text(
                                controller.isClassesLoading.value ? "Loading classes..." : "Select Class Seeking",
                                style: TextStyle(fontSize: 13, color: Colors.grey[400]),
                              ),
                              isExpanded: true,
                              items: classes.map((c) {
                                return DropdownMenuItem<int>(
                                  value: c.id,
                                  child: Text(c.name ?? "N/A", style: const TextStyle(fontSize: 13)),
                                );
                              }).toList(),
                              onChanged: (val) => setState(() => selectedClassId = val),
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 10),

                      // DOB Field with DatePicker
                      GestureDetector(
                        onTap: () => _selectDate(context),
                        child: AbsorbPointer(
                          child: _buildTextField(
                            controller: dobController,
                            label: "Date of Birth",
                            hint: "Select DOB (YYYY-MM-DD)",
                            icon: Icons.calendar_month_outlined,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      _buildTextField(
                        controller: aadhaarController,
                        label: "Aadhaar No",
                        hint: "Enter 12-digit Aadhaar number",
                        icon: Icons.badge_outlined,
                        keyboardType: TextInputType.number,
                        maxLength: 12,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        validator: (val) {
                          final text = val?.trim() ?? "";
                          if (text.isNotEmpty && text.length != 12) {
                            return "Aadhaar number must be exactly 12 digits";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),

                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              controller: categoryController,
                              label: "Category",
                              hint: "e.g. General, OBC",
                              icon: Icons.category_outlined,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildTextField(
                              controller: religionController,
                              label: "Religion",
                              hint: "e.g. Hindu, Sikh",
                              icon: Icons.temple_hindu_outlined,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      _buildTextField(
                        controller: casteController,
                        label: "Caste",
                        hint: "Enter caste",
                        icon: Icons.groups_outlined,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Parents & Contact Information
                  _buildSectionCard(
                    title: "Parents & Contact Details",
                    icon: Icons.family_restroom_rounded,
                    children: [
                      _buildTextField(
                        controller: fatherNameController,
                        label: "Father's Name",
                        hint: "Enter father's name",
                        icon: Icons.person_outline_rounded,
                      ),
                      const SizedBox(height: 10),

                      _buildTextField(
                        controller: fatherMobileController,
                        label: "Father's Mobile *",
                        hint: "Enter 10-digit mobile number",
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        maxLength: 10,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        validator: (val) {
                          final text = val?.trim() ?? "";
                          if (text.isEmpty) return "Father mobile is required";
                          if (text.length != 10) return "Mobile number must be exactly 10 digits";
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),

                      _buildTextField(
                        controller: motherNameController,
                        label: "Mother's Name",
                        hint: "Enter mother's name",
                        icon: Icons.person_outline_rounded,
                      ),
                      const SizedBox(height: 10),

                      _buildTextField(
                        controller: motherMobileController,
                        label: "Mother's Mobile",
                        hint: "Enter 10-digit mother's mobile",
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        maxLength: 10,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        validator: (val) {
                          final text = val?.trim() ?? "";
                          if (text.isNotEmpty && text.length != 10) {
                            return "Mobile number must be exactly 10 digits";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),

                      _buildTextField(
                        controller: alternateContactController,
                        label: "Alternate Contact",
                        hint: "Enter 10-digit alternate contact",
                        icon: Icons.phone_forwarded_outlined,
                        keyboardType: TextInputType.phone,
                        maxLength: 10,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        validator: (val) {
                          final text = val?.trim() ?? "";
                          if (text.isNotEmpty && text.length != 10) {
                            return "Mobile number must be exactly 10 digits";
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Address Details
                  _buildSectionCard(
                    title: "Address & Location",
                    icon: Icons.location_on_rounded,
                    children: [
                      _buildTextField(
                        controller: addressController,
                        label: "Address *",
                        hint: "Enter house no, street address",
                        icon: Icons.home_outlined,
                        maxLines: 2,
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return "Address is required";
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),

                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              controller: localityController,
                              label: "Locality",
                              hint: "Enter locality",
                              icon: Icons.map_outlined,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildTextField(
                              controller: cityController,
                              label: "City",
                              hint: "Enter city",
                              icon: Icons.location_city_outlined,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              controller: stateController,
                              label: "State",
                              hint: "Enter state",
                              icon: Icons.flag_outlined,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildTextField(
                              controller: pincodeController,
                              label: "Pincode",
                              hint: "Enter 6-digit pincode",
                              icon: Icons.pin_drop_outlined,
                              keyboardType: TextInputType.number,
                              maxLength: 6,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              validator: (val) {
                                final text = val?.trim() ?? "";
                                if (text.isNotEmpty && text.length != 6) {
                                  return "Pincode must be 6 digits";
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Academic Background & Remarks
                  _buildSectionCard(
                    title: "Academic Background & Remarks",
                    icon: Icons.school_rounded,
                    children: [
                      _buildTextField(
                        controller: previousSchoolController,
                        label: "Previous School",
                        hint: "Enter previous school name",
                        icon: Icons.account_balance_outlined,
                      ),
                      const SizedBox(height: 10),

                      _buildTextField(
                        controller: lastClassController,
                        label: "Last Class Attended",
                        hint: "Enter last class attended",
                        icon: Icons.history_edu_outlined,
                      ),
                      const SizedBox(height: 10),

                      _buildTextField(
                        controller: reasonLeavingController,
                        label: "Reason for Leaving",
                        hint: "Enter reason for leaving",
                        icon: Icons.output_rounded,
                      ),
                      const SizedBox(height: 10),

                      const Text("Interest Level", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Expanded(
                            child: ChoiceChip(
                              label: const Center(child: Text("High", style: TextStyle(fontSize: 12))),
                              selected: selectedInterestLevel == 'High',
                              selectedColor: Colors.green,
                              labelStyle: TextStyle(color: selectedInterestLevel == 'High' ? Colors.white : Colors.green),
                              onSelected: (_) => setState(() => selectedInterestLevel = 'High'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ChoiceChip(
                              label: const Center(child: Text("Medium", style: TextStyle(fontSize: 12))),
                              selected: selectedInterestLevel == 'Medium',
                              selectedColor: Colors.orange,
                              labelStyle: TextStyle(color: selectedInterestLevel == 'Medium' ? Colors.white : Colors.orange),
                              onSelected: (_) => setState(() => selectedInterestLevel = 'Medium'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ChoiceChip(
                              label: const Center(child: Text("Low", style: TextStyle(fontSize: 12))),
                              selected: selectedInterestLevel == 'Low',
                              selectedColor: Colors.red,
                              labelStyle: TextStyle(color: selectedInterestLevel == 'Low' ? Colors.white : Colors.red),
                              onSelected: (_) => setState(() => selectedInterestLevel = 'Low'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      _buildTextField(
                        controller: remarksController,
                        label: "Remarks",
                        hint: "Enter any remarks or additional details",
                        icon: Icons.notes_rounded,
                        maxLines: 2,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Submit Button
                  Obx(() {
                    return SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: controller.isCreatingEnquiry.value
                            ? null
                            : () async {
                                if (_formKey.currentState!.validate()) {
                                  final Map<String, dynamic> fields = {
                                    "full_name": fullNameController.text.trim(),
                                    "gender": selectedGender,
                                    "father_mobile": fatherMobileController.text.trim(),
                                    "address": addressController.text.trim(),
                                  };

                                  if (selectedClassId != null) {
                                    fields["student_class_id"] = selectedClassId;
                                  }
                                  if (dobController.text.trim().isNotEmpty) {
                                    fields["dob"] = dobController.text.trim();
                                  }
                                  if (aadhaarController.text.trim().isNotEmpty) {
                                    fields["aadhaar_no"] = aadhaarController.text.trim();
                                  }
                                  if (fatherNameController.text.trim().isNotEmpty) {
                                    fields["father_name"] = fatherNameController.text.trim();
                                  }
                                  if (motherNameController.text.trim().isNotEmpty) {
                                    fields["mother_name"] = motherNameController.text.trim();
                                  }
                                  if (motherMobileController.text.trim().isNotEmpty) {
                                    fields["mother_mobile"] = motherMobileController.text.trim();
                                  }
                                  if (alternateContactController.text.trim().isNotEmpty) {
                                    fields["alternate_contact"] = alternateContactController.text.trim();
                                  }
                                  if (localityController.text.trim().isNotEmpty) {
                                    fields["locality"] = localityController.text.trim();
                                  }
                                  if (cityController.text.trim().isNotEmpty) {
                                    fields["city"] = cityController.text.trim();
                                  }
                                  if (stateController.text.trim().isNotEmpty) {
                                    fields["state"] = stateController.text.trim();
                                  }
                                  if (pincodeController.text.trim().isNotEmpty) {
                                    fields["pincode"] = pincodeController.text.trim();
                                  }
                                  if (categoryController.text.trim().isNotEmpty) {
                                    fields["category"] = categoryController.text.trim();
                                  }
                                  if (religionController.text.trim().isNotEmpty) {
                                    fields["religion"] = religionController.text.trim();
                                  }
                                  if (casteController.text.trim().isNotEmpty) {
                                    fields["caste"] = casteController.text.trim();
                                  }
                                  if (previousSchoolController.text.trim().isNotEmpty) {
                                    fields["previous_school"] = previousSchoolController.text.trim();
                                  }
                                  if (lastClassController.text.trim().isNotEmpty) {
                                    fields["last_class_attended"] = lastClassController.text.trim();
                                  }
                                  if (reasonLeavingController.text.trim().isNotEmpty) {
                                    fields["reason_for_leaving"] = reasonLeavingController.text.trim();
                                  }
                                  if (selectedInterestLevel != null) {
                                    fields["interest_level"] = selectedInterestLevel;
                                  }
                                  if (remarksController.text.trim().isNotEmpty) {
                                    fields["remarks"] = remarksController.text.trim();
                                  }

                                  final success = await controller.createAdmissionEnquiry(
                                    fields,
                                    studentImagePath: _selectedImage?.path,
                                  );

                                  if (success) {
                                    Get.back(closeOverlays: true);
                                  }
                                }
                              },
                        icon: controller.isCreatingEnquiry.value
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Icon(Icons.check_circle_outline_rounded, color: Colors.white, size: 18),
                        label: Text(
                          controller.isCreatingEnquiry.value ? "Registering..." : "Submit Enquiry",
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.08),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 17, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const Divider(height: 14, thickness: 0.6),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    int? maxLength,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey)),
        const SizedBox(height: 4),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          maxLength: maxLength,
          inputFormatters: inputFormatters,
          validator: validator,
          decoration: InputDecoration(
            counterText: "",
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
            prefixIcon: Icon(icon, size: 18, color: AppColors.primary),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.red, width: 1),
            ),
          ),
        ),
      ],
    );
  }
}
