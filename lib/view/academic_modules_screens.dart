import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../themes/appColors_&_styles/app_Colors.dart';
import '../controller/banner_controller.dart';
import '../controller/homework_controller.dart';
import '../controller/marks_controller.dart';
import '../controller/announcement_controller.dart';
import '../controller/syllabus_controller.dart';
import '../controller/date_sheet_controller.dart';
import '../controller/time_table_controller.dart';
import '../controller/gate_pass_controller.dart';
import '../controller/invigilator_controller.dart';
import '../controller/leave_controller.dart';
import '../controller/student_leave_controller.dart';
import '../controller/dashboard_controller.dart';
import 'grid_module_item.dart';
import '../themes/appColors_&_styles/text_styles.dart';

class ModuleCategory {
  final String title;
  final IconData icon;
  final Color color;
  final List<ModuleItem> items;

  ModuleCategory({
    required this.title,
    required this.icon,
    this.color = AppColors.primary,
    required this.items,
  });
}

class AcademicModuleGrid extends StatelessWidget {
  const AcademicModuleGrid({super.key});

  @override
  Widget build(BuildContext context) {
    // Ensure controllers are registered (if not already)
    final homeworkController = Get.isRegistered<HomeworkController>() ? Get.find<HomeworkController>() : Get.put(HomeworkController());
    final marksController = Get.isRegistered<MarksController>() ? Get.find<MarksController>() : Get.put(MarksController());
    final bannerController = Get.isRegistered<BannerController>() ? Get.find<BannerController>() : Get.put(BannerController());
    final announcementController = Get.isRegistered<AnnouncementController>() ? Get.find<AnnouncementController>() : Get.put(AnnouncementController());
    final syllabusController = Get.isRegistered<SyllabusController>() ? Get.find<SyllabusController>() : Get.put(SyllabusController());
    final dateSheetController = Get.isRegistered<DateSheetController>() ? Get.find<DateSheetController>() : Get.put(DateSheetController());
    final timeTableController = Get.isRegistered<TimeTableController>() ? Get.find<TimeTableController>() : Get.put(TimeTableController());
    final gatePassController = Get.isRegistered<GatePassController>() ? Get.find<GatePassController>() : Get.put(GatePassController());
    final invigilatorController = Get.isRegistered<InvigilatorController>() ? Get.find<InvigilatorController>() : Get.put(InvigilatorController());
    final leaveController = Get.isRegistered<LeaveController>() ? Get.find<LeaveController>() : Get.put(LeaveController());
    final studentLeaveController = Get.isRegistered<StudentLeaveController>() ? Get.find<StudentLeaveController>() : Get.put(StudentLeaveController());

    return Obx(() {
      final categories = [
        ModuleCategory(
          title: "Attendance Management",
          icon: Icons.school_rounded,
          color: const Color(0xFF2563EB),
          items: [
            ModuleItem(
              title: "Attendance",
              icon: Icons.assignment_turned_in_rounded,
              color: const Color(0xFF2563EB),
              isEnabled: true,
              onTap: () {
                Get.toNamed('/classList');
              },
            ),
            ModuleItem(
              title: "Scan Attendance",
              icon: Icons.qr_code_scanner_rounded,
              color: const Color(0xFF16A34A),
              isEnabled: true,
              onTap: () {
                Get.toNamed('/studentQrScanner');
              },
            ),
            ModuleItem(
              title: "Student Leave",
              icon: Icons.event_note_rounded,
              color: const Color(0xFFE11D48),
              isEnabled: true,
              badgeCount: studentLeaveController.leavesList.isNotEmpty
                  ? studentLeaveController.leavesList.where((l) => (l.status ?? '').toLowerCase() == 'pending').length
                  : (Get.isRegistered<DashboardController>()
                      ? (Get.find<DashboardController>().dashboard.value?.data?.studentLeaves?.totalPendingCount ?? 0)
                      : 0),
              onTap: () {
                Get.toNamed('/studentLeave');
              },
            ),
            ModuleItem(
              title: "Teacher Leave",
              icon: Icons.time_to_leave_rounded,
              color: const Color(0xFFD97706),
              isEnabled: true,
              badgeCount: leaveController.leaves.where((l) => (l.status ?? '').toLowerCase() == 'pending').length,
              onTap: () {
                Get.toNamed('/teacherLeave');
              },
            ),
            ModuleItem(
              title: "Time Table",
              icon: Icons.schedule_rounded,
              color: const Color(0xFF7C3AED),
              isEnabled: true,
              badgeCount: timeTableController.timeTables.length,
              onTap: () {
                Get.toNamed('/timeTable');
              },
            ),
            ModuleItem(
              title: "Date Sheet",
              icon: Icons.calendar_month_rounded,
              color: const Color(0xFF0284C7),
              isEnabled: true,
              badgeCount: dateSheetController.dateSheets.length,
              onTap: () {
                Get.toNamed('/dateSheet');
              },
            ),
          ],
        ),
        ModuleCategory(
          title: "Academic Management",
          icon: Icons.menu_book_rounded,
          color: const Color(0xFF0D9488),
          items: [
            ModuleItem(
              title: "Syllabus",
              icon: Icons.library_books_rounded,
              color: const Color(0xFF9333EA),
              isEnabled: true,
              badgeCount: syllabusController.teacherSyllabusList.length,
              onTap: () {
                Get.toNamed('/syllabus');
              },
            ),
            ModuleItem(
              title: "Homework",
              icon: Icons.menu_book_rounded,
              color: const Color(0xFFEA580C),
              isEnabled: true,
              badgeCount: homeworkController.homeworkList.length,
              onTap: () {
                Get.toNamed('/uploadHomework');
              },
            ),
            ModuleItem(
              title: "Marks Entry",
              icon: Icons.edit_note_rounded,
              color: const Color(0xFF059669),
              isEnabled: true,
              badgeCount: marksController.marksEntries.length,
              onTap: () {
                Get.toNamed('/viewMarks');
              },
            ),
            ModuleItem(
              title: "Fee Collection",
              icon: Icons.account_balance_wallet_rounded,
              color: const Color(0xFFD97706),
              isEnabled: true,
              onTap: () {
                Get.toNamed('/feeManagement');
              },
            ),
          ],
        ),
        ModuleCategory(
          title: "Admission Management",
          icon: Icons.person_add_alt_1_rounded,
          color: const Color(0xFF6366F1),
          items: [
            ModuleItem(
              title: "Add Inquiry",
              icon: Icons.person_add_alt_1_rounded,
              color: const Color(0xFF6366F1),
              isEnabled: true,
              onTap: () {
                Get.toNamed('/admission');
              },
            ),
            ModuleItem(
              title: "Test Verify",
              icon: Icons.verified_user_rounded,
              color: const Color(0xFF0EA5E9),
              isEnabled: true,
              onTap: () {
                Get.toNamed('/testVerify');
              },
            ),
            ModuleItem(
              title: "Test Results",
              icon: Icons.fact_check_rounded,
              color: const Color(0xFF10B981),
              isEnabled: true,
              onTap: () {
                Get.toNamed('/testResults');
              },
            ),
          ],
        ),
        ModuleCategory(
          title: "Exam & Administration",
          icon: Icons.manage_accounts_rounded,
          color: const Color(0xFF8B5CF6),
          items: [
            ModuleItem(
              title: "Update Student Data",
              icon: Icons.manage_accounts_rounded,
              color: const Color(0xFFF43F5E),
              isEnabled: true,
              onTap: () {
                Get.toNamed('/updateStudentData');
              },
            ),
            ModuleItem(
              title: "Invigilator Duties",
              icon: Icons.assignment_ind_rounded,
              color: const Color(0xFF0F766E),
              isEnabled: true,
              badgeCount: invigilatorController.duties.value?.data?.fold<int>(0, (sum, item) => sum + (item.upcomingDuties ?? 0)) ?? 0,
              onTap: () {
                Get.toNamed('/invigilatorDuties');
              },
            ),
            ModuleItem(
              title: "Admit Card Scan",
              icon: Icons.qr_code_scanner_rounded,
              color: const Color(0xFF4F46E5),
              isEnabled: true,
              onTap: () {
                Get.toNamed('/admitCardScanner');
              },
            ),
          ],
        ),
        ModuleCategory(
          title: "Communication & Media",
          icon: Icons.campaign_rounded,
          color: const Color(0xFFEC4899),
          items: [
            ModuleItem(
              title: "Announcement",
              icon: Icons.campaign_rounded,
              color: const Color(0xFF0EA5E9),
              isEnabled: true,
              badgeCount: announcementController.announcements.value?.data?.length ?? 0,
              onTap: () {
                Get.toNamed('/announcements');
              },
            ),
            ModuleItem(
              title: "Banners",
              icon: Icons.image_rounded,
              color: const Color(0xFFEC4899),
              isEnabled: true,
              badgeCount: bannerController.banners.value?.banners?.length ?? 0,
              onTap: () {
                bannerController.fetchBanners();
                Get.toNamed('/banners');
              },
            ),
            ModuleItem(
              title: "Get Pass",
              icon: Icons.badge_rounded,
              color: const Color(0xFF10B981),
              isEnabled: true,
              badgeCount: gatePassController.gatePasses.length,
              onTap: () {
                Get.toNamed('/getPass');
              },
            ),
            ModuleItem(
              title: "Verify E-Pass",
              icon: Icons.event_rounded,
              color: const Color(0xFF8B5CF6),
              isEnabled: true,
              onTap: () {
                Get.toNamed('/events');
              },
            ),
            ModuleItem(
              title: "Event Entry",
              icon: Icons.confirmation_number_rounded,
              color: const Color(0xFFD946EF),
              isEnabled: true,
              onTap: () {
                Get.toNamed('/eventEntry');
              },
            ),
          ],
        ),
      ];

      final double screenWidth = MediaQuery.of(context).size.width;
      final bool isTablet = screenWidth >= 600;

      return Column(
        children: categories.map((category) => _buildCategoryCard(context, category, isTablet)).toList(),
      );
    });
  }

  Widget _buildCategoryCard(BuildContext context, ModuleCategory category, bool isTablet) {
    if (category.items.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: category.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  category.icon,
                  color: category.color,
                  size: 16,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  category.title.toUpperCase(),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                    color: AppColors.black.withValues(alpha: 0.85),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: category.items.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isTablet ? 4 : 3,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: isTablet ? 1.15 : 1.10,
            ),
            itemBuilder: (context, index) {
              final item = category.items[index];
              return _buildModuleItemCard(item, isTablet: isTablet);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildModuleItemCard(ModuleItem item, {required bool isTablet}) {
    final bool isEnabled = item.isEnabled;
    final int badgeCount = item.badgeCount;
    final bool showBadge = badgeCount > 0;
    final Color mainColor = isEnabled ? item.color : AppColors.grey;

    return Opacity(
      opacity: isEnabled ? 1.0 : 0.6,
      child: GestureDetector(
        onTap: isEnabled ? item.onTap : null,
        child: Container(
          decoration: BoxDecoration(
            color: mainColor.withValues(alpha: 0.11),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: mainColor.withValues(alpha: 0.28),
              width: 1.0,
            ),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        height: isTablet ? 38 : 34,
                        width: isTablet ? 38 : 34,
                        decoration: BoxDecoration(
                          color: mainColor.withValues(alpha: 0.16),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          item.icon,
                          color: mainColor,
                          size: isTablet ? 21 : 19,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        item.title,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: isTablet ? 12 : 11,
                          fontWeight: FontWeight.w800,
                          color: isEnabled
                              ? const Color(0xFF0F172A)
                              : AppColors.grey,
                          height: 1.1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (showBadge)
                Positioned(
                  top: 4,
                  right: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDC2626),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white, width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.red.withValues(alpha: 0.35),
                          blurRadius: 3,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Text(
                      "$badgeCount",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
