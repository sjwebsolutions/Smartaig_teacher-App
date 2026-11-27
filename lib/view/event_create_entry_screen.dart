import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../api_service/event_service.dart';
import '../controller/event_entry_controller.dart';
import '../models/active_event_model.dart';
import '../models/event_issue_walk_in_model.dart';
import '../models/event_student_search_model.dart';
import '../themes/appColors_&_styles/app_Colors.dart';
import '../themes/appColors_&_styles/text_styles.dart';
import '../themes/app_bar/app_top_bar.dart';
import 'widgets/custom_crop_screen.dart';

class EventCreateEntryScreen extends StatefulWidget {
  const EventCreateEntryScreen({super.key});

  @override
  State<EventCreateEntryScreen> createState() => _EventCreateEntryScreenState();
}

class _EventCreateEntryScreenState extends State<EventCreateEntryScreen> {
  final EventService _eventService = EventService();
  final EventEntryController _entryController = Get.isRegistered<EventEntryController>()
      ? Get.find<EventEntryController>()
      : Get.put(EventEntryController());

  final ImagePicker _imagePicker = ImagePicker();

  final TextEditingController _studentSearchController = TextEditingController();
  final TextEditingController _gateNameController = TextEditingController(text: "main gate");
  final TextEditingController _remarksController = TextEditingController(text: "Walk-in entry issued at gate");

  int? _selectedEventId;
  ActiveEventItem? _selectedEvent;
  EventStudentItem? _selectedStudent;

  bool _isSearchingStudent = false;
  List<EventStudentItem> _studentSearchResults = [];

  bool _autoApprove = true;
  bool _autoCheckin = true;
  bool _isSubmitting = false;

  final List<_AttendeeFormItem> _attendees = [];

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    if (args is ActiveEventItem && args.id != null) {
      _selectedEvent = args;
      _selectedEventId = args.id;
    } else if (args is int) {
      _selectedEventId = args;
      _selectedEvent = _entryController.activeEvents.firstWhereOrNull((e) => e.id == args);
    } else if (_entryController.activeEvents.isNotEmpty) {
      _selectedEvent = _entryController.activeEvents.first;
      _selectedEventId = _selectedEvent?.id;
    }

    // Default 1 attendee
    _addDefaultAttendee();
  }

  void _addDefaultAttendee() {
    _attendees.add(_AttendeeFormItem(
      personType: "father",
      nameController: TextEditingController(),
      mobileController: TextEditingController(),
      whatsappController: TextEditingController(),
      aadhaarController: TextEditingController(),
    ));
  }

  @override
  void dispose() {
    _studentSearchController.dispose();
    _gateNameController.dispose();
    _remarksController.dispose();
    for (var att in _attendees) {
      att.dispose();
    }
    super.dispose();
  }

  void _onStudentSelected(EventStudentItem student) {
    setState(() {
      _selectedStudent = student;
      _studentSearchResults = [];

      // Auto-fill attendee details from student info
      if (_attendees.isNotEmpty) {
        for (int i = 0; i < _attendees.length; i++) {
          if (i == 0) {
            if (student.fatherName != null && student.fatherName!.isNotEmpty) {
              _updateAttendeeDataByPersonType(0, "father");
            } else if (student.motherName != null && student.motherName!.isNotEmpty) {
              _updateAttendeeDataByPersonType(0, "mother");
            } else {
              _updateAttendeeDataByPersonType(0, "student");
            }
          } else {
            _updateAttendeeDataByPersonType(i, _attendees[i].personType);
          }
        }
      }
    });
  }

  String _formatAadhaarString(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    final trimmed = digits.length > 12 ? digits.substring(0, 12) : digits;
    final buffer = StringBuffer();
    for (int i = 0; i < trimmed.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(trimmed[i]);
    }
    return buffer.toString();
  }

  String _clean10DigitPhone(String? raw) {
    if (raw == null) return '';
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 10) {
      if (digits.startsWith('91') && digits.length == 12) {
        return digits.substring(2);
      }
      if (digits.startsWith('0') && digits.length == 11) {
        return digits.substring(1);
      }
      return digits.substring(digits.length - 10);
    }
    return digits;
  }

  void _updateAttendeeDataByPersonType(int index, String newType) {
    if (index >= _attendees.length) return;
    final att = _attendees[index];
    att.personType = newType;

    if (_selectedStudent != null) {
      final st = _selectedStudent!;
      if (newType == "father") {
        att.nameController.text = st.fatherName ?? '';
        att.mobileController.text = _clean10DigitPhone(st.fatherMobile ?? st.whatsappNo);
        att.whatsappController.text = _clean10DigitPhone(st.whatsappNo ?? st.fatherMobile);
        att.aadhaarController.text = _formatAadhaarString(st.fatherAadhaar ?? '');
      } else if (newType == "mother") {
        att.nameController.text = st.motherName ?? '';
        att.mobileController.text = _clean10DigitPhone(st.motherMobile ?? st.whatsappNo);
        att.whatsappController.text = _clean10DigitPhone(st.whatsappNo ?? st.motherMobile);
        att.aadhaarController.text = _formatAadhaarString(st.motherAadhaar ?? '');
      } else if (newType == "student") {
        att.nameController.text = st.studentName ?? '';
        att.mobileController.text = _clean10DigitPhone(st.whatsappNo ?? st.fatherMobile);
        att.whatsappController.text = _clean10DigitPhone(st.whatsappNo);
        att.aadhaarController.text = _formatAadhaarString(st.studentAadhaar ?? '');
      } else {
        // guardian, guest, other -> allow custom typing
        att.nameController.clear();
        att.mobileController.clear();
        att.whatsappController.clear();
        att.aadhaarController.clear();
      }
    }
  }

  Future<void> _searchStudents(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty || _selectedEvent?.id == null) {
      setState(() {
        _studentSearchResults = [];
        _isSearchingStudent = false;
      });
      return;
    }

    setState(() {
      _isSearchingStudent = true;
    });

    try {
      final res = await _eventService.searchEventStudents(
        eventId: _selectedEvent!.id!,
        query: trimmed,
      );
      setState(() {
        _studentSearchResults = res.data ?? [];
      });
    } catch (_) {
      setState(() {
        _studentSearchResults = [];
      });
    } finally {
      setState(() {
        _isSearchingStudent = false;
      });
    }
  }

  Future<void> _pickAttendeePhoto(int index, ImageSource source) async {
    try {
      final XFile? photo = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );
      if (photo != null) {
        final croppedResult = await Get.to(() => ImageCropScreen(
              imageFile: File(photo.path),
              title: "Crop Attendee Photo",
            ));
        if (croppedResult != null && croppedResult is XFile) {
          setState(() {
            _attendees[index].photoFile = File(croppedResult.path);
          });
        }
      }
    } catch (e) {
      Get.snackbar(
        "Image Error",
        "Failed to select photo: $e",
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
      );
    }
  }

  void _showImageSourceDialog(int index) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Select Photo Source",
                style: AppTextStyles.h2.copyWith(color: AppColors.primary, fontSize: 16),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        Get.back();
                        _pickAttendeePhoto(index, ImageSource.camera);
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                        ),
                        child: Column(
                          children: const [
                            Icon(Icons.camera_alt_rounded, size: 32, color: AppColors.primary),
                            SizedBox(height: 8),
                            Text(
                              "Camera",
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        Get.back();
                        _pickAttendeePhoto(index, ImageSource.gallery);
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                        ),
                        child: Column(
                          children: const [
                            Icon(Icons.photo_library_rounded, size: 32, color: AppColors.primary),
                            SizedBox(height: 8),
                            Text(
                              "Gallery",
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextButton(
                onPressed: () => Get.back(),
                child: const Text("CANCEL", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _addAttendeeCard() {
    final maxLimit = _selectedEvent?.maxGuestsPerStudent;
    if (maxLimit != null && maxLimit > 0 && _attendees.length >= maxLimit) {
      Get.snackbar(
        "Attendee Limit Reached",
        "Maximum $maxLimit attendee(s) allowed per student for this event.",
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.amber.shade800,
        colorText: Colors.white,
      );
      return;
    }

    setState(() {
      _attendees.add(_AttendeeFormItem(
        personType: "guest",
        nameController: TextEditingController(),
        mobileController: TextEditingController(),
        whatsappController: TextEditingController(),
        aadhaarController: TextEditingController(),
      ));
    });
  }

  Future<void> _submitWalkInPass() async {
    if (_selectedEvent?.id == null) {
      Get.snackbar("Select Event", "Please select an active event.",
          snackPosition: SnackPosition.TOP, backgroundColor: Colors.red.shade600, colorText: Colors.white);
      return;
    }

    if (_selectedStudent?.id == null) {
      Get.snackbar("Select Student", "Please search and select a student.",
          snackPosition: SnackPosition.TOP, backgroundColor: Colors.red.shade600, colorText: Colors.white);
      return;
    }

    if (_attendees.isEmpty) {
      Get.snackbar("Add Attendee", "At least 1 attendee is required.",
          snackPosition: SnackPosition.TOP, backgroundColor: Colors.red.shade600, colorText: Colors.white);
      return;
    }

    final maxLimit = _selectedEvent?.maxGuestsPerStudent;
    if (maxLimit != null && maxLimit > 0 && _attendees.length > maxLimit) {
      Get.snackbar(
        "Attendee Limit Exceeded",
        "Maximum $maxLimit attendee(s) allowed per student for this event.",
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
      );
      return;
    }

    for (int i = 0; i < _attendees.length; i++) {
      final att = _attendees[i];
      final name = att.nameController.text.trim();
      final mobile = att.mobileController.text.trim();
      final whatsapp = att.whatsappController.text.trim();

      if (name.isEmpty) {
        Get.snackbar("Validation Error", "Attendee #${i + 1} name is required.",
            snackPosition: SnackPosition.TOP, backgroundColor: Colors.red.shade600, colorText: Colors.white);
        return;
      }
      if (mobile.isEmpty) {
        Get.snackbar("Validation Error", "Attendee #${i + 1} mobile number is required.",
            snackPosition: SnackPosition.TOP, backgroundColor: Colors.red.shade600, colorText: Colors.white);
        return;
      }
      if (mobile.length != 10) {
        Get.snackbar("Validation Error", "Attendee #${i + 1} mobile number must be exactly 10 digits.",
            snackPosition: SnackPosition.TOP, backgroundColor: Colors.red.shade600, colorText: Colors.white);
        return;
      }
      if (whatsapp.isNotEmpty && whatsapp.length != 10) {
        Get.snackbar("Validation Error", "Attendee #${i + 1} WhatsApp number must be exactly 10 digits.",
            snackPosition: SnackPosition.TOP, backgroundColor: Colors.red.shade600, colorText: Colors.white);
        return;
      }
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final reqAttendees = _attendees.map((a) {
        String? existingPath;
        if (a.photoFile == null && _selectedStudent != null) {
          if (a.personType == "father") {
            existingPath = _selectedStudent?.fatherPhotoPath ?? _selectedStudent?.fatherPhotoUrl;
          } else if (a.personType == "mother") {
            existingPath = _selectedStudent?.motherPhotoPath ?? _selectedStudent?.motherPhotoUrl;
          } else if (a.personType == "student") {
            existingPath = _selectedStudent?.studentPhotoPath ?? _selectedStudent?.studentPhotoUrl;
          }
        }
        return EventWalkInAttendeeRequest(
          personType: a.personType,
          name: a.nameController.text.trim(),
          mobileNo: a.mobileController.text.trim(),
          whatsappNo: a.whatsappController.text.trim(),
          aadhaarNumber: a.aadhaarController.text.trim().replaceAll(' ', ''),
          photoFile: a.photoFile,
          existingPhotoPath: existingPath,
        );
      }).toList();

      final request = EventIssueWalkInRequest(
        eventId: _selectedEvent!.id!,
        studentId: _selectedStudent!.id!,
        autoApprove: _autoApprove,
        autoCheckin: _autoCheckin,
        gateName: _gateNameController.text.trim(),
        remarks: _remarksController.text.trim(),
        attendees: reqAttendees,
      );

      final response = await _eventService.issueWalkInPass(request);

      if (response.success == true || response.data != null) {
        final passData = response.data;
        _showSuccessPassDialog(response.message ?? "Walk-in pass issued successfully!", passData);
      } else {
        throw response.message ?? "Failed to issue walk-in pass";
      }
    } catch (e) {
      Get.snackbar(
        "Issue Failed",
        e.toString(),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  void _showSuccessPassDialog(String message, EventWalkInPassData? passData) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.verified_rounded, color: Colors.white, size: 40),
              ),
              const SizedBox(height: 14),
              Text(
                "Pass Issued Successfully!",
                textAlign: TextAlign.center,
                style: AppTextStyles.h2.copyWith(color: AppColors.primary, fontSize: 18),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: Colors.black87),
              ),
              if (passData?.passNumber != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.confirmation_number_outlined, color: AppColors.primary, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        passData!.passNumber!,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Get.back(); // close dialog
                    Get.back(); // return to event entry screen
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text("DONE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  @override
  Widget build(BuildContext context) {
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
          title: "EVENT CREATE ENTRY",
          showBack: true,
          backgroundColor: Colors.transparent,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. SELECT EVENT
                _buildSectionCard(
                  title: "1. SELECT EVENT",
                  icon: Icons.event_rounded,
                  child: Obx(() {
                    final Map<int, ActiveEventItem> uniqueEvents = {};
                    for (final event in _entryController.activeEvents) {
                      if (event.id != null) {
                        uniqueEvents[event.id!] = event;
                      }
                    }

                    if (_selectedEvent != null && _selectedEvent!.id != null) {
                      uniqueEvents.putIfAbsent(_selectedEvent!.id!, () => _selectedEvent!);
                    }

                    final eventList = uniqueEvents.values.toList();

                    int? currentSelectedId = _selectedEventId;
                    if (currentSelectedId != null && !uniqueEvents.containsKey(currentSelectedId)) {
                      currentSelectedId = eventList.isNotEmpty ? eventList.first.id : null;
                      _selectedEventId = currentSelectedId;
                      _selectedEvent = currentSelectedId != null ? uniqueEvents[currentSelectedId] : null;
                    } else if (currentSelectedId == null && eventList.isNotEmpty) {
                      currentSelectedId = eventList.first.id;
                      _selectedEventId = currentSelectedId;
                      _selectedEvent = uniqueEvents[currentSelectedId];
                    }

                    return DropdownButtonFormField<int>(
                      value: currentSelectedId,
                      isExpanded: true,
                      dropdownColor: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primary, size: 24),
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        prefixIcon: const Icon(Icons.event_available_rounded, color: AppColors.primary, size: 20),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: AppColors.primary.withValues(alpha: 0.2)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: AppColors.primary.withValues(alpha: 0.2)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      hint: const Text("Select Active Event", style: TextStyle(fontSize: 13, color: Colors.grey)),
                      selectedItemBuilder: (context) {
                        return eventList.map((event) {
                          return Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              event.title ?? "Event",
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList();
                      },
                      items: eventList.map((event) {
                        return DropdownMenuItem<int>(
                          value: event.id!,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  event.title ?? "Event",
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (event.venue != null && event.venue!.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    "Venue: ${event.venue}",
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey.shade600,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedEventId = val;
                          _selectedEvent = val != null ? uniqueEvents[val] : null;
                          _selectedStudent = null;
                          _studentSearchResults = [];
                          _studentSearchController.clear();
                        });
                      },
                    );
                  }),
                ),

                const SizedBox(height: 12),

                // 2. SELECT STUDENT
                _buildSectionCard(
                  title: "2. SELECT STUDENT",
                  icon: Icons.person_search_rounded,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_selectedStudent == null) ...[
                        TextField(
                          controller: _studentSearchController,
                          onChanged: (val) => _searchStudents(val),
                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                          decoration: InputDecoration(
                            hintText: "Type student name, student ID, admission no...",
                            hintStyle: TextStyle(
                              fontSize: 12.5,
                              color: AppColors.black.withValues(alpha: 0.4),
                            ),
                            prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary, size: 20),
                            suffixIcon: _isSearchingStudent
                                ? const Padding(
                                    padding: EdgeInsets.all(12),
                                    child: SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                                    ),
                                  )
                                : (_studentSearchController.text.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.primary),
                                        onPressed: () {
                                          _studentSearchController.clear();
                                          _searchStudents('');
                                        },
                                      )
                                    : null),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: AppColors.primary.withValues(alpha: 0.2)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: AppColors.primary.withValues(alpha: 0.2)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                        ),

                        if (_studentSearchResults.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Material(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            clipBehavior: Clip.antiAlias,
                            child: Container(
                              constraints: const BoxConstraints(maxHeight: 220),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                              ),
                              child: ListView.separated(
                              shrinkWrap: true,
                              itemCount: _studentSearchResults.length,
                              separatorBuilder: (context, index) => const Divider(height: 1),
                              itemBuilder: (context, index) {
                                final st = _studentSearchResults[index];
                                final classSec = [st.className, st.sectionName]
                                    .where((s) => s != null && s.isNotEmpty)
                                    .join(' - ');
                                final stuIdStr = st.studentUniqueId ?? (st.id != null ? "STU-${st.id}" : null);
                                return ListTile(
                                  dense: true,
                                  leading: Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withValues(alpha: 0.08),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: (st.formattedStudentPhotoUrl != null && st.formattedStudentPhotoUrl!.isNotEmpty)
                                        ? CachedNetworkImage(
                                            imageUrl: st.formattedStudentPhotoUrl!,
                                            fit: BoxFit.cover,
                                            errorWidget: (c, u, e) => _buildInitialsAvatar(st.studentName),
                                          )
                                        : _buildInitialsAvatar(st.studentName),
                                  ),
                                  title: Text(
                                    st.studentName ?? "Student",
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                                  ),
                                  subtitle: Text(
                                    "${stuIdStr != null ? 'ID: $stuIdStr • ' : ''}Adm: ${st.admissionNumber ?? '-'} ${classSec.isNotEmpty ? '• $classSec' : ''}",
                                    style: TextStyle(fontSize: 11.5, color: Colors.grey.shade700),
                                  ),
                                  onTap: () => _onStudentSelected(st),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                      ] else ...[
                        // Selected Student Display (Enlarged & Prominent Card)
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.primary.withValues(alpha: 0.25), width: 1.2),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 70,
                                height: 70,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.25), width: 1.2),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.06),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: (_selectedStudent!.formattedStudentPhotoUrl != null &&
                                        _selectedStudent!.formattedStudentPhotoUrl!.isNotEmpty)
                                    ? CachedNetworkImage(
                                        imageUrl: _selectedStudent!.formattedStudentPhotoUrl!,
                                        fit: BoxFit.cover,
                                        placeholder: (context, url) => const Center(
                                          child: CircularProgressIndicator(
                                              strokeWidth: 2, color: AppColors.primary),
                                        ),
                                        errorWidget: (context, url, error) =>
                                            _buildInitialsAvatar(_selectedStudent!.studentName),
                                      )
                                    : _buildInitialsAvatar(_selectedStudent!.studentName),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _selectedStudent!.studentName ?? "Student",
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        "Student ID: ${_selectedStudent!.studentUniqueId ?? _selectedStudent!.id ?? '-'} | Adm: ${_selectedStudent!.admissionNumber ?? '-'}",
                                        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.primary),
                                      ),
                                    ),
                                    if (_selectedStudent!.fatherName != null &&
                                        _selectedStudent!.fatherName!.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        "Father: ${_selectedStudent!.fatherName}",
                                        style: TextStyle(fontSize: 12, color: Colors.grey.shade700, fontWeight: FontWeight.w500),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.change_circle_rounded,
                                    color: AppColors.primary, size: 28),
                                tooltip: "Change Student",
                                onPressed: () {
                                  setState(() {
                                    _selectedStudent = null;
                                    _studentSearchController.clear();
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // 3. PASS SETTINGS (Auto Approve / Checkin / Gate / Remarks)
                _buildSectionCard(
                  title: "3. PASS SETTINGS",
                  icon: Icons.tune_rounded,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Auto Approve Pass",
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                            Switch(
                              value: _autoApprove,
                              activeColor: AppColors.primary,
                              onChanged: (val) => setState(() => _autoApprove = val),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Auto Check-in Pass",
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                            Switch(
                              value: _autoCheckin,
                              activeColor: AppColors.primary,
                              onChanged: (val) => setState(() => _autoCheckin = val),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _gateNameController,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                        decoration: _inputDecoration("Gate Name", Icons.door_sliding_rounded),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _remarksController,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                        decoration: _inputDecoration("Remarks", Icons.note_alt_outlined),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // 4. ATTENDEES LIST
                _buildSectionCard(
                  title: "4. ATTENDEES (${_attendees.length}${_selectedEvent?.maxGuestsPerStudent != null ? ' / ${_selectedEvent!.maxGuestsPerStudent}' : ''})",
                  icon: Icons.groups_rounded,
                  child: Column(
                    children: [
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _attendees.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 12),
                        itemBuilder: (context, index) => _buildAttendeeCard(index),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: OutlinedButton.icon(
                          onPressed: _addAttendeeCard,
                          icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                          label: Text(
                            _selectedEvent?.maxGuestsPerStudent != null
                                ? "ADD ANOTHER ATTENDEE (MAX ${_selectedEvent!.maxGuestsPerStudent})"
                                : "ADD ANOTHER ATTENDEE",
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.primary, width: 1.2),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // SUBMIT BUTTON
                Container(
                  width: double.infinity,
                  height: 52,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      if (!_isSubmitting)
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                    ],
                  ),
                  child: ElevatedButton.icon(
                    onPressed: _isSubmitting ? null : _submitWalkInPass,
                    icon: _isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                          )
                        : const Icon(Icons.check_circle_outline_rounded, color: Colors.white, size: 22),
                    label: Text(
                      _isSubmitting ? "CREATING ENTRY..." : "CREATE ENTRY",
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.8,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAttendeeCard(int index) {
    final att = _attendees[index];

    final bool isAutoFilledCategory = _selectedStudent != null &&
        (att.personType == "father" || att.personType == "mother" || att.personType == "student");

    final bool isNameReadOnly = isAutoFilledCategory && att.nameController.text.trim().isNotEmpty;
    final bool isMobileReadOnly = isAutoFilledCategory && att.mobileController.text.trim().isNotEmpty;
    final bool isWhatsappReadOnly = isAutoFilledCategory && att.whatsappController.text.trim().isNotEmpty;
    final bool isAadhaarReadOnly = isAutoFilledCategory && att.aadhaarController.text.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Attendee #${index + 1}${isAutoFilledCategory ? ' (Auto-filled)' : ''}",
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary),
              ),
              if (_attendees.length > 1)
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 20),
                  onPressed: () {
                    setState(() {
                      att.dispose();
                      _attendees.removeAt(index);
                    });
                  },
                ),
            ],
          ),
          const SizedBox(height: 10),

          // Person Type Dropdown (Vertical)
          DropdownButtonFormField<String>(
            value: att.personType,
            dropdownColor: Colors.white,
            borderRadius: BorderRadius.circular(14),
            isExpanded: true,
            icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primary, size: 22),
            decoration: _inputDecoration("Person Type *", Icons.badge_outlined),
            items: const [
              DropdownMenuItem(
                value: "father",
                child: Row(
                  children: [
                    Icon(Icons.face_rounded, size: 16, color: AppColors.primary),
                    SizedBox(width: 8),
                    Text("Father", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              DropdownMenuItem(
                value: "mother",
                child: Row(
                  children: [
                    Icon(Icons.face_3_rounded, size: 16, color: AppColors.primary),
                    SizedBox(width: 8),
                    Text("Mother", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              DropdownMenuItem(
                value: "student",
                child: Row(
                  children: [
                    Icon(Icons.school_rounded, size: 16, color: AppColors.primary),
                    SizedBox(width: 8),
                    Text("Student", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              DropdownMenuItem(
                value: "guardian",
                child: Row(
                  children: [
                    Icon(Icons.shield_outlined, size: 16, color: AppColors.primary),
                    SizedBox(width: 8),
                    Text("Guardian", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              DropdownMenuItem(
                value: "guest",
                child: Row(
                  children: [
                    Icon(Icons.people_outline_rounded, size: 16, color: AppColors.primary),
                    SizedBox(width: 8),
                    Text("Guest", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              DropdownMenuItem(
                value: "other",
                child: Row(
                  children: [
                    Icon(Icons.person_outline_rounded, size: 16, color: AppColors.primary),
                    SizedBox(width: 8),
                    Text("Other", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
            onChanged: (val) {
              if (val != null) {
                setState(() => _updateAttendeeDataByPersonType(index, val));
              }
            },
          ),

          const SizedBox(height: 10),

          // Full Name
          TextField(
            controller: att.nameController,
            readOnly: isNameReadOnly,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isNameReadOnly ? Colors.grey.shade700 : Colors.black,
            ),
            decoration: _inputDecoration("Full Name *", Icons.person_outline_rounded, isReadOnly: isNameReadOnly),
          ),

          const SizedBox(height: 10),

          // Mobile No
          TextField(
            controller: att.mobileController,
            readOnly: isMobileReadOnly,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isMobileReadOnly ? Colors.grey.shade700 : Colors.black,
            ),
            decoration: _inputDecoration("Mobile No (10 Digits) *", Icons.phone_android_rounded, isReadOnly: isMobileReadOnly),
          ),

          const SizedBox(height: 10),

          // WhatsApp No
          TextField(
            controller: att.whatsappController,
            readOnly: isWhatsappReadOnly,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isWhatsappReadOnly ? Colors.grey.shade700 : Colors.black,
            ),
            decoration: _inputDecoration(
              "WhatsApp No (10 Digits)",
              Icons.chat_rounded,
              isReadOnly: isWhatsappReadOnly,
              prefixWidget: Padding(
                padding: const EdgeInsets.only(left: 12, right: 8, top: 12, bottom: 12),
                child: FaIcon(
                  FontAwesomeIcons.whatsapp,
                  color: isWhatsappReadOnly ? Colors.grey.shade500 : const Color(0xFF25D366),
                  size: 18,
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),

          // Aadhaar No
          TextField(
            controller: att.aadhaarController,
            readOnly: isAadhaarReadOnly,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              AadhaarNumberFormatter(),
            ],
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isAadhaarReadOnly ? Colors.grey.shade700 : Colors.black,
            ),
            decoration: _inputDecoration("Aadhaar No (12 Digits)", Icons.credit_card_rounded, isReadOnly: isAadhaarReadOnly),
          ),

          const SizedBox(height: 10),

          // Database Photo / Capture Field (Small square box on left)
          Builder(
            builder: (context) {
              final String? dbPhotoUrl = isAutoFilledCategory
                  ? (att.personType == "father"
                      ? _selectedStudent?.formattedFatherPhotoUrl
                      : att.personType == "mother"
                          ? _selectedStudent?.formattedMotherPhotoUrl
                          : _selectedStudent?.formattedStudentPhotoUrl)
                  : null;

              final bool hasDbPhoto = dbPhotoUrl != null && dbPhotoUrl.isNotEmpty;

              return Row(
                children: [
                  // Left Side: Small Square Box for Image
                  InkWell(
                    onTap: hasDbPhoto ? null : () => _showImageSourceDialog(index),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: att.photoFile != null || hasDbPhoto
                              ? (hasDbPhoto ? Colors.green.shade400 : Colors.green)
                              : AppColors.primary.withValues(alpha: 0.25),
                          width: 1.2,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: att.photoFile != null
                          ? Image.file(
                              att.photoFile!,
                              width: 68,
                              height: 68,
                              fit: BoxFit.cover,
                            )
                          : (hasDbPhoto
                              ? CachedNetworkImage(
                                  imageUrl: dbPhotoUrl,
                                  width: 68,
                                  height: 68,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => const Center(
                                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                                  ),
                                  errorWidget: (context, url, error) => const Center(
                                    child: Icon(Icons.person_rounded, size: 36, color: AppColors.primary),
                                  ),
                                )
                              : Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: const [
                                    Icon(Icons.camera_alt_rounded, size: 22, color: AppColors.primary),
                                    SizedBox(height: 2),
                                    Text("Photo", style: TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.bold)),
                                  ],
                                )),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Right Side: Status or Action Button
                  Expanded(
                    child: hasDbPhoto
                        ? Container(
                            height: 48,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.green.shade300, width: 1.2),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.verified_rounded, color: Colors.green.shade700, size: 20),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    "Photo Available in Database (Locked)",
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green.shade700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : InkWell(
                            onTap: () => _showImageSourceDialog(index),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              height: 48,
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              decoration: BoxDecoration(
                                color: att.photoFile != null ? Colors.green.shade50 : Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: att.photoFile != null ? Colors.green : AppColors.primary.withValues(alpha: 0.25),
                                  width: 1.2,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    att.photoFile != null ? Icons.check_circle_rounded : Icons.camera_alt_rounded,
                                    color: att.photoFile != null ? Colors.green : AppColors.primary,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      att.photoFile != null ? "Photo Captured (Tap to Retake)" : "Capture Attendee Photo",
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: att.photoFile != null ? Colors.green : AppColors.primary,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(
    String label,
    IconData icon, {
    bool isReadOnly = false,
    Color? iconColor,
    Widget? prefixWidget,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(fontSize: 11.5, color: isReadOnly ? Colors.grey.shade600 : AppColors.black.withValues(alpha: 0.6)),
      prefixIcon: isReadOnly
          ? Icon(icon, size: 18, color: Colors.grey.shade500)
          : (prefixWidget ?? Icon(icon, size: 18, color: iconColor ?? AppColors.primary)),
      suffixIcon: isReadOnly ? Icon(Icons.lock_outline_rounded, size: 15, color: Colors.grey.shade400) : null,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      filled: true,
      fillColor: isReadOnly ? const Color(0xFFF1F5F9) : Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: isReadOnly ? Colors.grey.shade300 : AppColors.primary.withValues(alpha: 0.2)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.08),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _buildInitialsAvatar(String? name) {
    final String initial = (name != null && name.trim().isNotEmpty)
        ? name.trim()[0].toUpperCase()
        : "S";
    return Center(
      child: Text(
        initial,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

class _AttendeeFormItem {
  String personType;
  TextEditingController nameController;
  TextEditingController mobileController;
  TextEditingController whatsappController;
  TextEditingController aadhaarController;
  File? photoFile;

  _AttendeeFormItem({
    required this.personType,
    required this.nameController,
    required this.mobileController,
    required this.whatsappController,
    required this.aadhaarController,
    this.photoFile,
  });

  void dispose() {
    nameController.dispose();
    mobileController.dispose();
    whatsappController.dispose();
    aadhaarController.dispose();
  }
}

class AadhaarNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digitsOnly = newValue.text.replaceAll(RegExp(r'\D'), '');
    final trimmedDigits = digitsOnly.length > 12 ? digitsOnly.substring(0, 12) : digitsOnly;
    final buffer = StringBuffer();
    for (int i = 0; i < trimmedDigits.length; i++) {
      if (i > 0 && i % 4 == 0) {
        buffer.write(' ');
      }
      buffer.write(trimmedDigits[i]);
    }
    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class WhatsAppOfficialIcon extends StatelessWidget {
  final double size;
  const WhatsAppOfficialIcon({super.key, this.size = 20});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _WhatsAppPainter(),
      ),
    );
  }
}

class _WhatsAppPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // Green Background Circle
    final bgPaint = Paint()
      ..color = const Color(0xFF25D366)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w / 2, h / 2), w / 2, bgPaint);

    // White Speech Bubble Outer Ring & Tail
    final strokePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.08
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final Path bubblePath = Path();
    final Rect ringRect = Rect.fromCircle(center: Offset(w * 0.5, h * 0.48), radius: w * 0.32);
    bubblePath.addArc(ringRect, 0.75, 4.95);
    bubblePath.lineTo(w * 0.22, h * 0.78);
    bubblePath.lineTo(w * 0.33, h * 0.71);

    canvas.drawPath(bubblePath, strokePaint);

    // White Phone Receiver inside
    final phonePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    canvas.save();
    canvas.translate(w * 0.51, h * 0.47);
    canvas.rotate(-0.35);

    final Path phonePath = Path();
    phonePath.moveTo(-w * 0.12, -h * 0.14);
    phonePath.quadraticBezierTo(-w * 0.15, -h * 0.08, -w * 0.10, -h * 0.02);
    phonePath.lineTo(-w * 0.04, h * 0.04);
    phonePath.quadraticBezierTo(0, h * 0.08, w * 0.06, h * 0.12);
    phonePath.quadraticBezierTo(w * 0.12, h * 0.15, w * 0.15, h * 0.08);
    phonePath.lineTo(w * 0.12, 0);
    phonePath.lineTo(w * 0.04, -h * 0.02);
    phonePath.quadraticBezierTo(0, -h * 0.04, -w * 0.04, -h * 0.08);
    phonePath.quadraticBezierTo(-w * 0.08, -h * 0.12, -w * 0.10, -h * 0.14);
    phonePath.close();

    canvas.drawPath(phonePath, phonePaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
