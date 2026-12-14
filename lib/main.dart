import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:teacher_app_attendance/scanner/scanner_screen.dart';
import 'package:teacher_app_attendance/view/add_homework_screen_v2.dart';
import 'package:teacher_app_attendance/view/add_syllabus_screen.dart';
import 'package:teacher_app_attendance/view/app_blocked_screen.dart';
import 'package:teacher_app_attendance/view/attendance_screen.dart';
import 'package:teacher_app_attendance/view/class_list_screen.dart';
import 'package:teacher_app_attendance/view/homework_detail_screen.dart';
import 'package:teacher_app_attendance/view/main_screen.dart';
import 'package:teacher_app_attendance/view/marks_entry.dart';
import 'package:teacher_app_attendance/view/pdf_viewer_screen.dart';
import 'package:teacher_app_attendance/view/screens/auth/login_screen.dart';
import 'package:teacher_app_attendance/view/screens/auth/splash_screen.dart';
import 'package:teacher_app_attendance/view/screens/auth/verify_otp_screen.dart';
import 'package:teacher_app_attendance/view/student_performance.dart';
import 'package:teacher_app_attendance/view/syllabus_screen.dart';
import 'package:teacher_app_attendance/view/syllabus_tracker.dart';
import 'package:teacher_app_attendance/view/upload_syllabus_screen.dart';
import 'package:teacher_app_attendance/view/homework_screen.dart';
import 'package:teacher_app_attendance/view/view_marks_screen.dart';
import 'package:teacher_app_attendance/view/update_student_data_screen.dart';
import 'package:teacher_app_attendance/view/update_student_list_screen.dart';
import 'package:teacher_app_attendance/view/update_student_details_screen.dart';
import 'package:teacher_app_attendance/view/date_sheet_screen.dart';
import 'package:teacher_app_attendance/view/date_sheet_detail_screen.dart';
import 'modules/attendance_module.dart';
import 'modules/auth_module.dart';
import 'modules/homework_module.dart';
import 'modules/main_module.dart';
import 'modules/marks_module.dart';
import 'modules/scanner_module.dart';
import 'modules/splash_module.dart';
import 'modules/syllabus_module.dart';
import 'modules/image_update_module.dart';
import 'services/device_service.dart';
import 'services/fcm_services.dart';
import 'view/banner_screen.dart';
import 'view/banner_detail_screen.dart';
import 'view/announcement_list_screen.dart';
import 'view/add_announcement_screen.dart';
import 'view/get_pass_screen.dart';
import 'view/request_gate_pass_screen.dart';
import 'modules/banner_module.dart';
import 'modules/announcement_module.dart';
import 'modules/date_sheet_module.dart';
import 'view/time_table_screen.dart';
import 'modules/time_table_module.dart';
import 'modules/gate_pass_module.dart';
import 'modules/invigilator_module.dart';
import 'view/invigilator_duties_screen.dart';
import 'view/invigilator_duty_detail_screen.dart';
import 'view/admit_card_scanner_screen.dart';
import 'view/admit_card_detail_screen.dart';
import 'modules/admit_card_scanner_module.dart';
import 'view/leaves_screen.dart';
import 'view/fee_management_screen.dart';
import 'view/student_fee_detail_screen.dart';
import 'modules/fee_module.dart';
import 'view/events_screen.dart';
import 'view/event_pass_detail_screen.dart';
import 'view/event_entry_screen.dart';
import 'view/event_student_search_screen.dart';
import 'view/event_create_entry_screen.dart';
import 'view/admission_screen.dart';
import 'view/admission_detail_screen.dart';
import 'view/test_verify_screen.dart';
import 'view/test_results_screen.dart';
import 'view/test_evaluation_detail_screen.dart';
import 'view/test_evaluation_form_screen.dart';
import 'modules/admission_enquiry_module.dart';
import 'modules/leave_module.dart';
import 'modules/event_module.dart';
import 'view/student_leave_screen.dart';
import 'view/notification_screen.dart';
import 'modules/notification_module.dart';
import 'modules/student_leave_module.dart';
import 'view/student_qr_scanner_screen.dart';
import 'view/teacher_leave_screen.dart';
import 'view/apply_leave_screen.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Ensure Firebase is initialized
  await Firebase.initializeApp();
  
  // If the message contains a notification object, the OS will handle it on Android.
  // If it is a data-only message, we can show it manually:
  if (message.notification == null && message.data.isNotEmpty) {
    await FcmService.showLocalNotification(
      title: message.data['title'] ?? "New Notification",
      body: message.data['body'] ?? "You have received a new update.",
    );
  }

  debugPrint("Handling a background message: ${message.messageId}");
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: Colors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));

  try {
    await Firebase.initializeApp();
    
    // Register background handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    
    // Initialize FCM and other services without awaiting them to avoid blocking UI
    FcmService.initialize();
    _initializeServices();
  } catch (e) {
    debugPrint("App Initialization Error: $e");
  }

  runApp(const MyApp());
}

Future<void> _initializeServices() async {
  try {
    final deviceInfo = await DeviceService.getDeviceInfo();
    debugPrint("DEVICE UUID => ${deviceInfo['device_uuid']}");
    
    final token = await FirebaseMessaging.instance.getToken().timeout(const Duration(seconds: 5));
    debugPrint("FCM token : $token");
    
    // Also register token to server
    await FcmService.registerFcmToken();
  } catch (e) {
    debugPrint("Service Initialization Error: $e");
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  static const screenshotChannel = MethodChannel('com.smartaig.teachers/screenshot');

  @override
  void initState() {
    super.initState();
    _initScreenshotListener();
  }

  void _initScreenshotListener() {
    screenshotChannel.setMethodCallHandler((call) async {
      if (call.method == "onScreenshotTaken") {
        _showScreenshotSnackbar();
      }
    });
  }

  void _showScreenshotSnackbar() {
    Get.rawSnackbar(
      titleText: const Text(
        "Security Alert",
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
      ),
      messageText: const Text(
        "Suraksha ke liye screenshot lena mana hai.",
        style: TextStyle(color: Colors.white, fontSize: 14),
      ),
      snackPosition: SnackPosition.TOP,
      backgroundColor: const Color(0xFFEF4444),
      margin: EdgeInsets.zero,
      borderRadius: 0,
      icon: const Icon(Icons.security_rounded, color: Colors.white, size: 28),
      duration: const Duration(seconds: 4),
      shouldIconPulse: true,
      isDismissible: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          elevation: 0,
          scrolledUnderElevation: 0,
          surfaceTintColor: Colors.transparent,
        ),
      ),
      initialRoute: '/splash',
      getPages: [
        GetPage(
          name: '/splash',
          page: () => SplashScreen(),
          binding: SplashBinding(),
        ),
        GetPage(
          name: '/login',
          page: () => LoginScreen(),
          binding: AuthBinding(),
        ),
        GetPage(
          name: '/verifyOtp',
          page: () => OtpVerify(),
          binding: AuthBinding(),
        ),
        GetPage(
          name: '/dashboard',
          page: () => const MainScreen(),
          binding: MainBinding(),
        ),
        GetPage(
          name: '/scanner',
          page: () => ScannerScreen(),
          binding: ScannerBinding(),
        ),
        GetPage(
          name: '/attendance',
          page: () => AttendanceScreen(),
          binding: AttendanceBinding(),
        ),
        GetPage(
          name: '/classList',
          page: () => const ClassListScreen(),
        ),
        GetPage(
          name: '/uploadHomework',
          page: () => const HomeworkScreen(),
          binding: HomeworkBinding(),
        ),
        GetPage(
          name: '/addHomework',
          page: () => const NewAddHomeworkScreen(),
          binding: HomeworkBinding(),
        ),
        GetPage(
          name: '/homeworkDetail',
          page: () => const HomeworkDetailScreen(),
          binding: HomeworkBinding(),
        ),
        GetPage(
          name: '/marksEntry',
          page: () => const MarksEntryScreen(),
          binding: MarksBinding(),
        ),
        GetPage(
          name: '/syllabus',
          page: () => const SyllabusScreen(),
          binding: SyllabusBinding(),
        ),
        GetPage(
          name: '/uploadSyllabus',
          page: () => const UploadSyllabusScreen(),
          binding: SyllabusBinding(),
        ),
        GetPage(
          name: '/syllabusTracker',
          page: () => const SyllabusTrackerScreen(),
          binding: SyllabusBinding(),
        ),
        GetPage(
          name: '/addSyllabus',
          page: () => const AddSyllabusScreen(),
          binding: SyllabusBinding(),
        ),
        GetPage(
          name: '/studentPerformance',
          page: () => const StudentPerformanceScreen(),
        ),
        GetPage(
          name: '/viewMarks',
          page: () => const ViewMarksScreen(),
          binding: MarksBinding(),
        ),
        GetPage(
          name: '/banners',
          page: () => const BannerScreen(),
          binding: BannerBinding(),
        ),
        GetPage(
          name: '/announcements',
          page: () => const AnnouncementListScreen(),
          binding: AnnouncementBinding(),
        ),
        GetPage(
          name: '/notifications',
          page: () => const NotificationScreen(),
          binding: NotificationBinding(),
        ),
        GetPage(
          name: '/bannerDetail',
          page: () => const BannerDetailScreen(),
        ),
        GetPage(
          name: '/getPass',
          page: () => const GetPassScreen(),
          binding: GatePassBinding(),
        ),
        GetPage(
          name: '/requestGatePass',
          page: () => const RequestGatePassScreen(),
          binding: GatePassBinding(),
        ),
        GetPage(
          name: '/addAnnouncement',
          page: () => const AddAnnouncementScreen(),
          binding: AnnouncementBinding(),
        ),
        GetPage(
          name: '/updateStudentData',
          page: () => const UpdateStudentDataScreen(),
          binding: ImageUpdateBinding(),
        ),
        GetPage(
          name: '/updateStudentList',
          page: () => const UpdateStudentListScreen(),
          binding: ImageUpdateBinding(),
        ),
        GetPage(
          name: '/updateStudentDetails',
          page: () => const UpdateStudentDetailsScreen(),
          binding: ImageUpdateBinding(),
        ),
        GetPage(
          name: '/pdfViewer',
          page: () => const PdfViewerScreen(),
        ),
        GetPage(
          name: '/blocked',
          page: () => AppBlockedScreen(message: Get.arguments ?? "Access Blocked"),
        ),
        GetPage(
          name: '/dateSheet',
          page: () => const DateSheetScreen(),
          binding: DateSheetBinding(),
        ),
        GetPage(
          name: '/dateSheetDetail',
          page: () => const DateSheetDetailScreen(),
        ),
        GetPage(
          name: '/timeTable',
          page: () => const TimeTableScreen(),
          binding: TimeTableBinding(),
        ),
        GetPage(
          name: '/invigilatorDuties',
          page: () => const InvigilatorDutiesScreen(),
          binding: InvigilatorBinding(),
        ),
        GetPage(
          name: '/invigilatorDutyDetail',
          page: () => const InvigilatorDutyDetailScreen(),
          binding: InvigilatorBinding(),
        ),
        GetPage(
          name: '/admitCardScanner',
          page: () => const AdmitCardScannerScreen(),
          binding: AdmitCardScannerBinding(),
        ),
        GetPage(
          name: '/admitCardDetail',
          page: () => const AdmitCardDetailScreen(),
        ),
        GetPage(
          name: '/leaves',
          page: () => const LeavesScreen(),
          binding: LeaveBinding(),
        ),
        GetPage(
          name: '/studentLeaves',
          page: () => const StudentLeaveScreen(),
          binding: StudentLeaveBinding(),
        ),
        GetPage(
          name: '/studentLeave',
          page: () => const StudentLeaveScreen(),
          binding: StudentLeaveBinding(),
        ),
        GetPage(
          name: '/studentQrScanner',
          page: () => const StudentQrScannerScreen(),
        ),
        GetPage(
          name: '/teacherLeave',
          page: () => const TeacherLeaveScreen(),
          binding: LeaveBinding(),
        ),
        GetPage(
          name: '/applyLeave',
          page: () => const ApplyLeaveScreen(),
          binding: LeaveBinding(),
        ),
        GetPage(
          name: '/events',
          page: () => const EventsScreen(),
          binding: EventBinding(),
        ),
        GetPage(
          name: '/eventPassDetail',
          page: () => const EventPassDetailScreen(),
        ),
        GetPage(
          name: '/eventEntry',
          page: () => const EventEntryScreen(),
        ),
        GetPage(
          name: '/eventStudentSearch',
          page: () => const EventStudentSearchScreen(),
        ),
        GetPage(
          name: '/eventCreateEntry',
          page: () => const EventCreateEntryScreen(),
        ),
        GetPage(
          name: '/admission',
          page: () => const AdmissionScreen(),
          binding: AdmissionEnquiryBinding(),
        ),
        GetPage(
          name: '/admissionDetail',
          page: () => const AdmissionDetailScreen(),
        ),
        GetPage(
          name: '/testVerify',
          page: () => const TestVerifyScreen(),
        ),
        GetPage(
          name: '/testResults',
          page: () => const TestResultsScreen(),
        ),
        GetPage(
          name: '/testEvaluationDetail',
          page: () => const TestEvaluationDetailScreen(),
        ),
        GetPage(
          name: '/testEvaluationForm',
          page: () => const TestEvaluationFormScreen(),
        ),
        GetPage(
          name: '/feeManagement',
          page: () => const FeeManagementScreen(),
          binding: FeeBinding(),
        ),
        GetPage(
          name: '/studentFeeDetail',
          page: () => const StudentFeeDetailScreen(),
          binding: FeeBinding(),
        ),
      ],
    );
  }
}
