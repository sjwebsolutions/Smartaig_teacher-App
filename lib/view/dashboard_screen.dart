import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

import 'package:webview_flutter/webview_flutter.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../models/active_event_model.dart';
import '../controller/dashboard_controller.dart';
import '../controller/banner_controller.dart';
import '../controller/announcement_controller.dart';
import '../controller/notification_controller.dart';
import '../controller/student_leave_controller.dart';
import '../controller/homework_controller.dart';
import '../controller/marks_controller.dart';
import '../controller/syllabus_controller.dart';
import '../controller/date_sheet_controller.dart';
import '../controller/time_table_controller.dart';
import '../controller/gate_pass_controller.dart';
import '../controller/invigilator_controller.dart';
import '../controller/leave_controller.dart';
import '../controller/event_entry_controller.dart';
import '../themes/appColors_&_styles/app_Colors.dart';
import '../themes/appColors_&_styles/text_styles.dart';
import '../themes/app_bar/app_top_bar.dart';
import 'academic_modules_screens.dart';
import 'widgets/dashboard_shimmer.dart';
import 'widgets/banner_widget.dart';
import 'widgets/custom_drawer.dart';
import 'widgets/notification_action.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return "Good Morning 🙏";
    if (hour < 17) return "Good Afternoon 🙏";
    return "Good Evening 🙏";
  }
  
  @override
  Widget build(BuildContext context) {
    final DashboardController dashboardController = Get.find<DashboardController>();
    final AnnouncementController announcementController = Get.put(AnnouncementController());
    final BannerController bannerController = Get.find<BannerController>();
    final NotificationController notificationController = Get.isRegistered<NotificationController>()
        ? Get.find<NotificationController>()
        : Get.put(NotificationController());
    final EventEntryController eventEntryController = Get.isRegistered<EventEntryController>()
        ? Get.find<EventEntryController>()
        : Get.put(EventEntryController());

    final mediaQuery = MediaQuery.of(context);
    final double screenWidth = mediaQuery.size.width;
    final bool isSmallScreen = screenWidth < 360;
    final double topHeaderHeight = mediaQuery.padding.top + kToolbarHeight + 90;

    const EdgeInsets kCardMargin = EdgeInsets.symmetric(
      horizontal: 12,
      vertical: 1,
    );
    final EdgeInsets kCardPadding = EdgeInsets.all(isSmallScreen ? 12 : 14);
    
    const bodyBgColor = Color(0xFFEBF5F7);
    const topHeaderGradient = LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [
        Color(0xFF009EA6), // Cyan / Teal
        Color(0xFF00A3E0), // Ocean Blue
      ],
    );

    return Obx(() {
      if (dashboardController.isInitialLoading.value) {
        return const DashboardShimmer();
      }

      final hasError = dashboardController.hasError.value;

      return Container(
        color: bodyBgColor,
        child: Stack(
          children: [
            // Top Curved Cyan-Blue Gradient Header (Dynamic Height for all devices & simulators)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: topHeaderHeight,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: topHeaderGradient,
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(28),
                  ),
                ),
              ),
            ),
            Scaffold(
              backgroundColor: Colors.transparent,
              drawerEnableOpenDragGesture: false,
              appBar: hasError
                  ? null
                  : AppTopBar(
                      backgroundColor: Colors.transparent,
                      showBack: false,
                      showDivider: false,
                      centerTitle: true,
                      customTitle: const Text(
                        "DASHBOARD",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                          letterSpacing: 0.8,
                        ),
                      ),
                      leadingWidgets: Builder(
                        builder: (context) => IconButton(
                          icon: const Icon(Icons.notes_rounded, color: Colors.white, size: 28),
                          onPressed: () {
                            Scaffold.of(context).openDrawer();
                          },
                        ),
                      ),
                      actions: const [
                        NotificationAction(iconColor: Colors.white),
                      ],
                    ),
          drawer: hasError ? null : const CustomDrawer(),
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: () async {
                await dashboardController.fetchDashboard(showLoading: false);
                if (Get.isRegistered<BannerController>()) {
                  await Get.find<BannerController>().fetchBanners(showLoading: false);
                }
                await announcementController.fetchAnnouncements();
                await notificationController.fetchUnreadCount();
                if (Get.isRegistered<StudentLeaveController>()) {
                  await Get.find<StudentLeaveController>().fetchStudentLeaves();
                }
                if (Get.isRegistered<HomeworkController>()) {
                  await Get.find<HomeworkController>().fetchHomeworkList();
                }
                if (Get.isRegistered<MarksController>()) {
                  await Get.find<MarksController>().fetchMarksEntries();
                }
                if (Get.isRegistered<SyllabusController>()) {
                  await Get.find<SyllabusController>().fetchTeacherSyllabus();
                }
                if (Get.isRegistered<DateSheetController>()) {
                  await Get.find<DateSheetController>().fetchDateSheets();
                }
                if (Get.isRegistered<TimeTableController>()) {
                  await Get.find<TimeTableController>().fetchTimeTable();
                }
                if (Get.isRegistered<GatePassController>()) {
                  await Get.find<GatePassController>().fetchGatePasses();
                }
                if (Get.isRegistered<InvigilatorController>()) {
                  await Get.find<InvigilatorController>().fetchInvigilatorDuties();
                }
                if (Get.isRegistered<LeaveController>()) {
                  await Get.find<LeaveController>().fetchLeaves();
                }
                await eventEntryController.fetchActiveEvents();
              },
              color: AppColors.primary,
              child: hasError
                  ? _buildCenteredErrorView(context, dashboardController)
                  : SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Container(
                        width: double.infinity,
                        color: Colors.transparent,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _getGreeting(),
                                    style: AppTextStyles.h2.copyWith(
                                      fontSize: 14,
                                      color: Colors.white.withValues(alpha: 0.9),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),

                                  Obx(() => Padding(
                                    padding: const EdgeInsets.only(left: 7,bottom: 2),
                                    child: Text.rich(
                                      TextSpan(
                                        children: [
                                          TextSpan(
                                            text: dashboardController.dashboard.value?.data?.teacher?.name ?? "",
                                            style: AppTextStyles.h1.copyWith(
                                              fontSize: 18,
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const WidgetSpan(
                                            alignment: PlaceholderAlignment.middle,
                                            child: Padding(
                                              padding: EdgeInsets.only(left: 4),
                                              child: Icon(
                                                Icons.verified,
                                                color: Colors.white,
                                                size: 18,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )),
                                ],
                              ),
                            ),
                            Obx(() {
                              final banners = bannerController.banners.value?.banners ?? [];
                              final isLoading = bannerController.isLoading.value;
                              if (banners.isEmpty && !isLoading) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: BannerWidget(margin: kCardMargin),
                              );
                            }),
                            const SizedBox(height: 10),
                            _buildTeacherInfoCard(context, dashboardController, kCardMargin, kCardPadding),
                            const SizedBox(height: 10),
                            _buildTeacherRatingCard(context, kCardMargin),
                            _buildLiveTelecastCard(context, eventEntryController, kCardMargin),
                            const SizedBox(height: 10),
                            _buildAttendanceCard(dashboardController, kCardMargin, kCardPadding),
                            _buildAnnouncementDropdownCard(context, announcementController, kCardMargin),
                            _buildStudentLeavesCard(dashboardController, kCardMargin),
                            _buildDutiesSection(dashboardController, kCardMargin),
                            const SizedBox(height: 10),
                            _buildAcademicModulesSection(),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ],
    ),
  );
});
  }

  String? _extractYouTubeVideoId(LiveTelecast? telecast) {
    if (telecast == null) return null;

    final videoId = telecast.youtubeVideoId?.trim();
    if (videoId != null && videoId.isNotEmpty) {
      return videoId;
    }

    final rawUrls = [telecast.embedUrl, telecast.youtubeUrl];
    for (final raw in rawUrls) {
      if (raw != null && raw.trim().isNotEmpty) {
        final regExp = RegExp(
          r'(?:https?:\/\/)?(?:www\.|m\.)?(?:youtube\.com\/(?:[^\/\n\s]+\/\S+\/|(?:v|e(?:mbed)?)\/|\S*?[?&]v=|live\/)|youtu\.be\/)([a-zA-Z0-9_-]{11})',
          caseSensitive: false,
        );
        final match = regExp.firstMatch(raw.trim());
        if (match != null && match.groupCount >= 1) {
          return match.group(1);
        }
      }
    }
    return null;
  }

  Widget _buildLiveTelecastCard(BuildContext context, EventEntryController controller, EdgeInsets margin) {
    return Obx(() {
      final liveEvents = controller.activeEvents.where((e) {
        final lt = e.liveTelecast;
        if (lt == null) return false;
        final bool isLive = lt.isLive == true;
        final bool hasVideo = (lt.youtubeVideoId != null && lt.youtubeVideoId!.trim().isNotEmpty) ||
            (lt.youtubeUrl != null && lt.youtubeUrl!.trim().isNotEmpty) ||
            (lt.embedUrl != null && lt.embedUrl!.trim().isNotEmpty);
        return isLive && hasVideo;
      }).toList();

      if (liveEvents.isEmpty) {
        controller.isInlinePlaying.value = false;
        return const SizedBox.shrink();
      }

      final event = liveEvents.first;
      final telecast = event.liveTelecast;
      final String title = telecast?.title ?? event.title ?? "Live Telecast";
      final String? bannerUrl = event.bannerUrl;
      final String? videoId = _extractYouTubeVideoId(telecast);
      final String? embedUrl = telecast?.embedUrl;
      final bool hasVideo = (videoId != null && videoId.isNotEmpty) ||
          (embedUrl != null && embedUrl.isNotEmpty) ||
          (telecast?.youtubeUrl != null && telecast!.youtubeUrl!.isNotEmpty);

      return Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Container(
            margin: margin,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.05),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header Row (Icon, Title, LIVE Pill Badge)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFE4E6),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.smart_display_rounded,
                          color: Color(0xFFE11D48),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            color: Color(0xFF0F172A),
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFE4E6),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: Color(0xFFE11D48),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            const Text(
                              "LIVE",
                              style: TextStyle(
                                color: Color(0xFFE11D48),
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Center Video Stream Frame (Embedded directly via native WebView / YoutubePlayer)
                Builder(
                  builder: (context) {
                    if (hasVideo) {
                      return AspectRatio(
                        aspectRatio: 16 / 9,
                        child: AppLiveVideoPlayer(
                          videoId: videoId,
                          embedUrl: embedUrl,
                        ),
                      );
                    } else if (bannerUrl != null && bannerUrl.isNotEmpty) {
                      return AspectRatio(
                        aspectRatio: 16 / 9,
                        child: CachedNetworkImage(
                          imageUrl: bannerUrl,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            color: Colors.black.withValues(alpha: 0.3),
                            child: const Center(
                              child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFFE11D48)),
                            ),
                          ),
                          errorWidget: (context, url, error) => _buildLiveBannerFallback(),
                        ),
                      );
                    } else {
                      return _buildLiveBannerFallback();
                    }
                  },
                ),

                // Bottom Footer Bar (Red dot + "Live Telecast" label & Fullscreen button)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFFE11D48),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            "Live Telecast",
                            style: TextStyle(
                              color: Color(0xFF334155),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      if (hasVideo)
                        GestureDetector(
                          onTap: () {
                            Get.to(
                              () => FullScreenLiveVideoPage(
                                title: title,
                                videoId: videoId,
                                embedUrl: embedUrl,
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.fullscreen_rounded,
                                  color: Color(0xFF475569),
                                  size: 18,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  "Full Screen",
                                  style: TextStyle(
                                    color: Color(0xFF475569),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
    });
  }

  Widget _buildLiveBannerFallback() {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1E1B4B), Color(0xFF312E81)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Icon(
            Icons.live_tv_rounded,
            size: 40,
            color: Colors.white.withValues(alpha: 0.3),
          ),
        ),
      ),
    );
  }

  Widget _buildTeacherInfoCard(BuildContext context, DashboardController controller, EdgeInsets margin, EdgeInsets padding) {
    final mediaQuery = MediaQuery.of(context);
    final double screenWidth = mediaQuery.size.width;
    final bool isSmallScreen = screenWidth < 360;
    final bool isTablet = screenWidth > 600;

    final double imageSize = isSmallScreen ? 62.0 : (isTablet ? 88.0 : 75.0);
    final double nameFontSize = isSmallScreen ? 13.5 : (isTablet ? 16.0 : 14.0);
    final double schoolFontSize = isSmallScreen ? 11.0 : (isTablet ? 13.0 : 12.0);

    return Container(
      margin: margin,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.05), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Obx(() {
          final teacher = controller.dashboard.value?.data?.teacher;
          final schoolName = controller.dashboard.value?.data?.school?.schoolName ?? "No school";

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Profile Image in Square Box
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        width: 1.5,
                      ),
                    ),
                    child: Container(
                      width: imageSize,
                      height: imageSize,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: AppColors.primary.withValues(alpha: 0.05),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.15),
                            blurRadius: 12,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Builder(
                        builder: (context) {
                          final localPath = controller.localProfileImagePath.value;
                          if (localPath.isNotEmpty && File(localPath).existsSync()) {
                            return Image.file(
                              File(localPath),
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity,
                              errorBuilder: (context, error, stackTrace) {
                                if (teacher?.image != null && teacher!.image!.isNotEmpty) {
                                  return CachedNetworkImage(
                                    imageUrl: teacher.image!,
                                    fit: BoxFit.cover,
                                    errorWidget: (context, url, err) => Center(
                                      child: Icon(Icons.person, color: AppColors.primary, size: isSmallScreen ? 28 : 36),
                                    ),
                                  );
                                }
                                return Center(
                                  child: Icon(Icons.person, color: AppColors.primary, size: isSmallScreen ? 28 : 36),
                                );
                              },
                            );
                          } else if (teacher?.image != null && teacher!.image!.isNotEmpty) {
                            return CachedNetworkImage(
                              imageUrl: teacher.image!,
                              fit: BoxFit.cover,
                              useOldImageOnUrlChange: true,
                              fadeInDuration: Duration.zero,
                              fadeOutDuration: Duration.zero,
                              memCacheWidth: 240,
                              memCacheHeight: 240,
                              maxWidthDiskCache: 480,
                              maxHeightDiskCache: 480,
                              placeholder: (context, url) => Container(
                                color: AppColors.primary.withValues(alpha: 0.05),
                                child: const Center(
                                  child: SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ),
                              errorWidget: (context, url, error) => Center(
                                child: Icon(Icons.person, color: AppColors.primary, size: isSmallScreen ? 28 : 36),
                              ),
                            );
                          } else {
                            return Center(
                              child: Icon(Icons.person, color: AppColors.primary, size: isSmallScreen ? 28 : 36),
                            );
                          }
                        },
                      ),
                    ),
                  ),
                  SizedBox(width: isSmallScreen ? 10 : 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: teacher?.name ?? "Teacher Name",
                                style: AppTextStyles.body.copyWith(
                                  color: AppColors.primary,
                                  fontSize: nameFontSize,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.2,
                                ),
                              ),
                              WidgetSpan(
                                alignment: PlaceholderAlignment.middle,
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 4),
                                  child: Icon(
                                    Icons.verified,
                                    color: const Color(0xFF1892FA),
                                    size: isSmallScreen ? 14 : 16,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          teacher?.staffType ?? "Teacher",
                          style: TextStyle(
                            color: AppColors.primary.withValues(alpha: 0.85),
                            fontSize: isSmallScreen ? 11.5 : 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Emp ID: ${teacher?.id ?? '-'}",
                          style: TextStyle(
                            color: AppColors.black.withValues(alpha: 0.65),
                            fontSize: isSmallScreen ? 11.0 : 12.0,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: schoolName,
                                style: TextStyle(
                                  color: AppColors.black.withValues(alpha: 0.7),
                                  fontSize: schoolFontSize,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              WidgetSpan(
                                alignment: PlaceholderAlignment.middle,
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 4),
                                  child: Icon(
                                    Icons.verified,
                                    color: const Color(0xFF1892FA),
                                    size: isSmallScreen ? 11 : 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildTeacherRatingCard(BuildContext context, EdgeInsets margin) {
    return Container(
      margin: margin,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFF59E0B),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF59E0B).withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: Color(0xFFFEF3C7),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.star_rounded,
              color: Color(0xFFD97706),
              size: 20,
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            "Teacher Rating",
            style: TextStyle(
              color: Color(0xFF0F172A),
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
            ),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ...List.generate(
                  5,
                  (index) => const Padding(
                    padding: EdgeInsets.only(right: 1),
                    child: Icon(
                      Icons.star_rounded,
                      color: Color(0xFFF59E0B),
                      size: 15,
                    ),
                  ),
                ),
                const SizedBox(width: 3),
                const Text(
                  "5.0",
                  style: TextStyle(
                    color: Color(0xFFF59E0B),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF16A34A),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              "Excellent",
              style: TextStyle(
                color: Colors.white,
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnnouncementDropdownCard(BuildContext context, AnnouncementController controller, EdgeInsets margin) {
    return Obx(() {
      final announcementList = controller.announcements.value?.data ?? [];
      if (announcementList.isEmpty) return const SizedBox.shrink();

      final List<Map<String, Color>> itemThemes = [
        {
          'bg': const Color(0xFFEEF2FF),
          'border': const Color(0xFFC7D2FE),
          'tag': const Color(0xFF4F46E5),
          'iconBg': const Color(0xFFE0E7FF),
        },
        {
          'bg': const Color(0xFFFFFBEB),
          'border': const Color(0xFFFDE68A),
          'tag': const Color(0xFFD97706),
          'iconBg': const Color(0xFFFEF3C7),
        },
        {
          'bg': const Color(0xFFECFDF5),
          'border': const Color(0xFFA7F3D0),
          'tag': const Color(0xFF059669),
          'iconBg': const Color(0xFFD1FAE5),
        },
        {
          'bg': const Color(0xFFFFF1F2),
          'border': const Color(0xFFFECDD3),
          'tag': const Color(0xFFE11D48),
          'iconBg': const Color(0xFFFFE4E6),
        },
        {
          'bg': const Color(0xFFF0FDF4),
          'border': const Color(0xFFBBF7D0),
          'tag': const Color(0xFF16A34A),
          'iconBg': const Color(0xFFDCFCE7),
        },
      ];

      return Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Container(
            margin: margin,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.05),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...announcementList.asMap().entries.map((entry) {
                  final index = entry.key;
                  final item = entry.value;
                  final theme = itemThemes[index % itemThemes.length];
                  final hasImage = item.imageUrl != null && item.imageUrl!.isNotEmpty;
                  final isLast = index == announcementList.length - 1;

                  return Column(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: theme['bg']!,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: theme['border']!,
                            width: 1,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    (item.type ?? "ANNOUNCEMENT").toUpperCase(),
                                    style: TextStyle(
                                      color: theme['tag']!,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  Text(
                                    item.fromDate ?? "",
                                    style: TextStyle(
                                      color: AppColors.black.withValues(alpha: 0.45),
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  GestureDetector(
                                    onTap: hasImage
                                        ? () => _showFullScreenImage(
                                              context,
                                              item.imageUrl!,
                                              title: item.title,
                                              description: item.description,
                                            )
                                        : null,
                                    child: Container(
                                      width: 52,
                                      height: 52,
                                      decoration: BoxDecoration(
                                        color: theme['iconBg']!,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      clipBehavior: Clip.antiAlias,
                                      child: hasImage
                                          ? CachedNetworkImage(
                                              imageUrl: item.imageUrl!,
                                              fit: BoxFit.cover,
                                              width: 52,
                                              height: 52,
                                              fadeInDuration: Duration.zero,
                                              fadeOutDuration: Duration.zero,
                                              placeholder: (context, url) => Container(
                                                color: theme['iconBg']!,
                                                child: Center(
                                                  child: CircularProgressIndicator(
                                                    strokeWidth: 2,
                                                    color: theme['tag']!,
                                                  ),
                                                ),
                                              ),
                                              errorWidget: (context, url, error) => Icon(
                                                Icons.campaign_rounded,
                                                color: theme['tag']!,
                                                size: 26,
                                              ),
                                            )
                                          : Center(
                                              child: Icon(
                                                Icons.campaign_rounded,
                                                color: theme['tag']!,
                                                size: 26,
                                              ),
                                            ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.title ?? "Announcement",
                                          style: const TextStyle(
                                            color: AppColors.black,
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            height: 1.2,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          item.description ?? "",
                                          style: TextStyle(
                                            color: AppColors.black.withValues(alpha: 0.6),
                                            fontSize: 12,
                                            height: 1.3,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (!isLast) const SizedBox(height: 10),
                    ],
                  );
                }),
              ],
            ),
          ),
        );
    });
  }

  void _showFullScreenImage(BuildContext context, String imageUrl, {String? title, String? description}) {
    final RxBool isSharing = false.obs;

    Future<void> shareImage() async {
      try {
        isSharing.value = true;
        final directory = await getTemporaryDirectory();
        final filePath = "${directory.path}/announcement_share_${DateTime.now().millisecondsSinceEpoch}.png";
        await Dio().download(imageUrl, filePath);
        await Share.shareXFiles([XFile(filePath)]);
      } catch (e) {
        Get.snackbar(
          "Error",
          "Failed to share image: $e",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      } finally {
        isSharing.value = false;
      }
    }

    Get.to(
      () => Container(
        decoration: BoxDecoration(
          gradient: AppGradients.mainGradient,
        ),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: Center(
              child: GestureDetector(
                onTap: () => Get.back(),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 18,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ),
              ),
            ),
          ),
          body: SafeArea(
            child: Stack(
              children: [
                Center(
                  child: InteractiveViewer(
                    minScale: 0.5,
                    maxScale: 4.0,
                    child: CachedNetworkImage(
                      imageUrl: imageUrl,
                      fit: BoxFit.contain,
                      width: double.infinity,
                      height: double.infinity,
                      placeholder: (context, url) => const Center(
                        child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2),
                      ),
                      errorWidget: (context, url, error) => const Icon(
                        Icons.broken_image_rounded,
                        color: AppColors.primary,
                        size: 60,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 24,
                  left: 20,
                  right: 20,
                  child: Obx(
                    () => SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: isSharing.value ? null : shareImage,
                        icon: isSharing.value
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                              )
                            : const Icon(Icons.share_rounded, color: Colors.white, size: 20),
                        label: Text(
                          isSharing.value ? "PREPARING..." : "SHARE ANNOUNCEMENT",
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            letterSpacing: 0.5,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          elevation: 6,
                          shadowColor: AppColors.primary.withValues(alpha: 0.4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDutiesSection(DashboardController controller, EdgeInsets margin) {
    return Obx(() {
      final duties = controller.dashboard.value?.data?.todayTomorrowDuties ?? [];
      if (duties.isEmpty) return const SizedBox.shrink();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              "Examination Duties",
              style: AppTextStyles.body.copyWith(
                color: AppColors.black.withValues(alpha: 0.8),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            margin: margin,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.05), width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 14, right: 14, top: 14),
                  child: Text(
                    duties.first.datesheet?.name ?? "Exam Duty",
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const Divider(height: 20, thickness: 0.5, indent: 14, endIndent: 14),
                ...List.generate(duties.length, (index) {
                  final duty = duties[index];
                  final isToday = duty.status?.toLowerCase() == 'today';

                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: (isToday ? AppColors.green : AppColors.primary).withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      duty.status?.toUpperCase() ?? "",
                                      style: TextStyle(
                                        color: isToday ? AppColors.green : AppColors.primary,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    duty.formattedDate ?? "",
                                    style: TextStyle(
                                      color: AppColors.black.withValues(alpha: 0.5),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  flex: 6,
                                  child: Row(
                                    children: [
                                      Icon(Icons.access_time_rounded, size: 14, color: AppColors.primary.withValues(alpha: 0.6)),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          "${duty.timing ?? ""} ${duty.session != null ? '(${duty.session})' : ''}",
                                          style: TextStyle(fontSize: 12, color: AppColors.black.withValues(alpha: 0.7)),
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 1,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 4,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Icon(Icons.meeting_room_rounded, size: 14, color: AppColors.primary.withValues(alpha: 0.6)),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          "Room: ${duty.room?.name ?? '-'}",
                                          style: TextStyle(fontSize: 12, color: AppColors.black.withValues(alpha: 0.7)),
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 1,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    "Classes: ${duty.classes?.join(', ') ?? '-'}",
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: AppColors.black.withValues(alpha: 0.6),
                                      fontStyle: FontStyle.italic,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (duty.seatingPlan != null) ...[
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      "Plan: ${duty.seatingPlan?.name ?? '-'}",
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: AppColors.primary.withValues(alpha: 0.7),
                                        fontWeight: FontWeight.bold,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (index < duties.length - 1)
                        const Divider(height: 16, thickness: 0.5, indent: 14, endIndent: 14),
                      if (index == duties.length - 1)
                        const SizedBox(height: 6),
                    ],
                  );
                }),
              ],
            ),
          ),
        ],
      );
    });
  }

  Widget _buildAssignedSubjectsSection(DashboardController controller, EdgeInsets margin) {
    return Obx(() {
      final subjects = controller.dashboard.value?.data?.assignedSubjects ?? [];
      if (subjects.isEmpty) return const SizedBox.shrink();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              "Assigned Subjects",
              style: AppTextStyles.body.copyWith(
                color: AppColors.black.withValues(alpha: 0.8),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(
            height: 110,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              scrollDirection: Axis.horizontal,
              itemCount: subjects.length,
              itemBuilder: (context, index) {
                final item = subjects[index];
                return Container(
                  width: 150,
                  margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.05),
                      width: 1,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          item.subject?.name ?? "Subject",
                          style: AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: AppColors.primary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(Icons.class_rounded, size: 12, color: AppColors.black.withValues(alpha: 0.5)),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                "Class: ${item.classData?.name ?? '-'}",
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.black.withValues(alpha: 0.6),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(Icons.grid_view_rounded, size: 12, color: AppColors.black.withValues(alpha: 0.5)),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                "Section: ${item.section?.name?.toUpperCase() ?? '-'}",
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.black.withValues(alpha: 0.6),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      );
    });
  }

  Widget _buildAttendanceCard(DashboardController controller, EdgeInsets margin, EdgeInsets padding) {
    return Obx(() {
      final isLoading = controller.isLoading.value;
      final data = controller.dashboard.value?.data;
      final attendance = data?.todayAttendance;
      final todayHoliday = data?.todayHoliday;
      final isWeeklyOff = data?.isWeeklyOff == true;

      final now = DateTime.now();
      final isSunday = now.weekday == DateTime.sunday;
      final dayName = DateFormat('EEEE').format(now).toLowerCase();
      final weeklyOffDays = data?.attendanceSettings?.weeklyOffDays?.map((d) => d.toLowerCase()).toList() ?? [];

      final isWeeklyOffDay = isWeeklyOff || isSunday || weeklyOffDays.contains(dayName);

      final String? statusCode = attendance?.statusCode?.toUpperCase();
      final String? status = attendance?.status?.toLowerCase();
      final String? statusLabel = attendance?.statusLabel;
      final bool isMarked = attendance?.isMarked ?? false;
      final bool localClockedIn = controller.isMarked.value || controller.clockInTime.value != null;

      final bool isHoliday = isWeeklyOffDay ||
          status == "holiday" ||
          status == "weekly_off" ||
          statusCode == "H" ||
          statusCode == "WO" ||
          (statusLabel != null && (statusLabel.toLowerCase().contains("holiday") || statusLabel.toLowerCase().contains("weekly off") || statusLabel.toLowerCase().contains("sunday"))) ||
          (todayHoliday != null && todayHoliday.toString().isNotEmpty && todayHoliday != false);

      // --- HOLIDAY / WEEKLY OFF HERO CARD VIEW ---
      if (isHoliday) {
        String holidayTitle = "School Holiday";
        String holidayDesc = "Today is a school holiday.";
        String? holidayDate;

        if (todayHoliday != null) {
          if (todayHoliday is String && todayHoliday.toString().trim().isNotEmpty) {
            holidayTitle = todayHoliday.toString().trim();
          } else if (todayHoliday is Map) {
            final name = todayHoliday['name'] ?? todayHoliday['title'] ?? todayHoliday['holiday_name'] ?? todayHoliday['reason'] ?? todayHoliday['event_name'];
            if (name != null && name.toString().trim().isNotEmpty) {
              holidayTitle = name.toString().trim();
            }
            final desc = todayHoliday['description'] ?? todayHoliday['remarks'] ?? todayHoliday['detail'] ?? todayHoliday['note'] ?? todayHoliday['message'];
            if (desc != null && desc.toString().trim().isNotEmpty) {
              holidayDesc = desc.toString().trim();
            }
            final dateVal = todayHoliday['date'] ?? todayHoliday['from_date'] ?? todayHoliday['formatted_date'];
            if (dateVal != null && dateVal.toString().trim().isNotEmpty) {
              holidayDate = dateVal.toString().trim();
            }
          }
        } else if (isWeeklyOffDay) {
          holidayTitle = isSunday ? "Sunday - Weekly Off" : "Weekly Off";
          holidayDesc = "Today is ${isSunday ? 'Sunday' : 'a weekly off day'}. School is closed and attendance is not required. Enjoy your weekend!";
        } else if (statusLabel != null && statusLabel.trim().isNotEmpty) {
          holidayTitle = statusLabel.trim();
        }

        if (holidayDesc == "Today is a school holiday." && attendance?.remarks != null && attendance!.remarks!.trim().isNotEmpty) {
          holidayDesc = attendance.remarks!.trim();
        }

        // App Theme Matched Colors
        final Color themeColor = isWeeklyOffDay ? const Color(0xFF009EA6) : const Color(0xFFD97706);
        final Color themeColorDark = isWeeklyOffDay ? const Color(0xFF007A87) : const Color(0xFFB45309);
        final Color badgeBg = isWeeklyOffDay ? const Color(0xFFE0F2FE) : const Color(0xFFFEF3C7);
        final Color iconBgStart = isWeeklyOffDay ? const Color(0xFF009EA6) : const Color(0xFFF59E0B);
        final Color iconBgEnd = isWeeklyOffDay ? const Color(0xFF00A3E0) : const Color(0xFFD97706);

        return Container(
          margin: margin,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.08),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
            border: Border.all(color: themeColor.withValues(alpha: 0.25), width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Header Row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: themeColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.fact_check_rounded,
                            color: themeColor,
                            size: 17,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "Daily Attendance",
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.black.withValues(alpha: 0.8),
                            fontSize: 15.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          isWeeklyOffDay ? (isSunday ? "SUNDAY OFF" : "WEEKLY OFF") : "HOLIDAY",
                          style: TextStyle(
                            color: themeColorDark,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                            letterSpacing: 0.5,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, thickness: 0.6, color: Color(0xFFE2E8F0)),
              
              // Main Content
              Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [iconBgStart, iconBgEnd],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: themeColor.withValues(alpha: 0.25),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Icon(
                        isWeeklyOffDay ? Icons.weekend_rounded : Icons.celebration_rounded,
                        color: Colors.white,
                        size: 25,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            holidayTitle,
                            style: const TextStyle(
                              color: Color(0xFF0F172A),
                              fontSize: 15.5,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_month_rounded,
                                size: 13,
                                color: themeColor,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                holidayDate ?? DateFormat('EEEE, dd MMMM yyyy').format(DateTime.now()),
                                style: const TextStyle(
                                  color: Color(0xFF64748B),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
                            ),
                            child: Text(
                              holidayDesc,
                              style: const TextStyle(
                                color: Color(0xFF334155),
                                fontSize: 12.5,
                                height: 1.35,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              // Bottom Footer Ribbon
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [iconBgStart, iconBgEnd],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(11),
                    bottomRight: Radius.circular(11),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.stars_rounded,
                      color: Colors.white,
                      size: 15,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        isWeeklyOffDay
                            ? "Sunday Weekly Off • Enjoy your weekend!"
                            : "Official School Holiday • Enjoy your day off!",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }

      // --- WORKING DAY ATTENDANCE CARD VIEW ---
      String statusText;
      Color statusColor;

      if (isLoading && attendance == null && todayHoliday == null && !isWeeklyOffDay) {
        statusText = "Checking...";
        statusColor = Colors.grey;
      } else if (status == "leave" || statusCode == "L" || (statusLabel != null && statusLabel.toLowerCase().contains("leave"))) {
        statusText = statusLabel ?? "On Leave";
        statusColor = Colors.orange;
      } else if (status == "present" || statusCode == "P" || localClockedIn || (isMarked && (status == "present" || attendance?.clockIn != null))) {
        statusText = statusLabel ?? "Present";
        statusColor = AppColors.green;
      } else if (status == "absent" || statusCode == "A") {
        statusText = statusLabel ?? "Absent";
        statusColor = AppColors.red;
      } else if (status == "half_day" || status == "halfday" || statusCode == "HD" || (statusLabel != null && statusLabel.toLowerCase().contains("half"))) {
        statusText = statusLabel ?? "Half Day";
        statusColor = Colors.purple;
      } else if (statusLabel != null && statusLabel.isNotEmpty) {
        statusText = statusLabel;
        statusColor = isMarked ? AppColors.green : Colors.orange;
      } else {
        statusText = "Not marked yet";
        statusColor = Colors.orange;
      }
      Color bgColor = statusColor.withValues(alpha: 0.1);

      final clockIn = controller.clockInTime.value;
      final clockOut = controller.clockOutTime.value;

      return Container(
        margin: margin,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.08),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.05), width: 1),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.fact_check_rounded,
                          color: AppColors.primary,
                          size: 17,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "Daily Attendance",
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.black.withValues(alpha: 0.8),
                          fontSize: 15.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        statusText.toUpperCase(),
                        style: AppTextStyles.body.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                          letterSpacing: 0.5,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              IntrinsicHeight(
                child: Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: GestureDetector(
                        onTap: () => controller.handleScannerTap(),
                        behavior: HitTestBehavior.opaque,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isMarked
                                    ? const Color(0xFFFFF1F2)
                                    : const Color(0xFFF0FDF4),
                                border: Border.all(
                                  color: isMarked
                                      ? const Color(0xFFFECDD3)
                                      : const Color(0xFFBBF7D0),
                                  width: 1.8,
                                ),
                              ),
                              child: Container(
                                width: 54,
                                height: 54,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.white,
                                  border: Border.all(
                                    color: isMarked
                                        ? const Color(0xFFFDA4AF)
                                        : const Color(0xFF86EFAC),
                                    width: 1.8,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: (isMarked ? const Color(0xFFE11D48) : const Color(0xFF16A34A)).withValues(alpha: 0.12),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Icon(
                                    Icons.qr_code_scanner_rounded,
                                    color: isMarked ? const Color(0xFFE11D48) : const Color(0xFF16A34A),
                                    size: 30,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                              decoration: BoxDecoration(
                                color: isMarked
                                    ? const Color(0xFFFFF1F2)
                                    : const Color(0xFFF0FDF4),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isMarked
                                      ? const Color(0xFFFECDD3)
                                      : const Color(0xFFBBF7D0),
                                  width: 1.5,
                                ),
                              ),
                              child: Text(
                                isMarked ? "CLOCK OUT" : "CLOCK IN",
                                style: TextStyle(
                                  color: isMarked
                                      ? const Color(0xFFBE123C)
                                      : const Color(0xFF15803D),
                                  fontWeight: FontWeight.w900,
                                  fontSize: 11,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: VerticalDivider(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        thickness: 1.2,
                        width: 24,
                      ),
                    ),
                    Expanded(
                      flex: 5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildTimingCard(
                            icon: Icons.login_rounded,
                            label: "Clock-In",
                            time: clockIn,
                            titleColor: const Color(0xFF15803D),
                            iconColor: const Color(0xFF16A34A),
                            iconBgColor: const Color(0xFFDCFCE7),
                            bgColor: const Color(0xFFF0FDF4),
                            borderColor: const Color(0xFFBBF7D0),
                          ),
                          const SizedBox(height: 8),
                          _buildTimingCard(
                            icon: Icons.logout_rounded,
                            label: "Clock-Out",
                            time: clockOut,
                            titleColor: const Color(0xFFBE123C),
                            iconColor: const Color(0xFFE11D48),
                            iconBgColor: const Color(0xFFFFE4E6),
                            bgColor: const Color(0xFFFFF1F2),
                            borderColor: const Color(0xFFFECDD3),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildTimingCard({
    required IconData icon,
    required String label,
    required DateTime? time,
    required Color titleColor,
    required Color iconColor,
    required Color iconBgColor,
    required Color bgColor,
    required Color borderColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: iconColor, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: titleColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  time != null ? DateFormat('hh:mm a').format(time) : "--:--",
                  style: TextStyle(
                    color: time != null ? iconColor : Colors.black45,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAcademicModulesSection() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 12),
      child: AcademicModuleGrid(),
    );
  }

  Widget _buildStudentLeavesCard(DashboardController controller, EdgeInsets margin) {
    return Obx(() {
      final studentLeaves = controller.dashboard.value?.data?.studentLeaves;
      if (studentLeaves == null) return const SizedBox.shrink();

      final totalPending = studentLeaves.totalPendingCount ?? 0;
      final todayPending = studentLeaves.todayPendingCount ?? 0;

      if (totalPending == 0 && todayPending == 0) return const SizedBox.shrink();

      return Padding(
        padding: const EdgeInsets.only(top: 10),
        child: GestureDetector(
            onTap: () => Get.toNamed('/studentLeave'),
            child: Container(
              margin: margin,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFE11D48).withValues(alpha: 0.06),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
              border: Border.all(
                color: const Color(0xFFE11D48).withValues(alpha: 0.18),
                width: 1,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFFE11D48).withValues(alpha: 0.15),
                          const Color(0xFFE11D48).withValues(alpha: 0.05),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.event_note_rounded,
                        color: Color(0xFFE11D48),
                        size: 22,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                "Student Leave Requests",
                                style: AppTextStyles.body.copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: AppColors.black.withValues(alpha: 0.85),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE11D48),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFE11D48).withValues(alpha: 0.3),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Text(
                                "$totalPending Pending",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: Color(0xFFE11D48),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: "Today: ",
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.black.withValues(alpha: 0.6),
                                      ),
                                    ),
                                    TextSpan(
                                      text: "$todayPending pending",
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFFE11D48),
                                      ),
                                    ),
                                    TextSpan(
                                      text: "   •   Total: ",
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.black.withValues(alpha: 0.6),
                                      ),
                                    ),
                                    TextSpan(
                                      text: "$totalPending pending",
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.black.withValues(alpha: 0.8),
                                      ),
                                    ),
                                  ],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
  });
}

  Widget _buildCenteredErrorView(BuildContext context, DashboardController controller) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Container(
        width: double.infinity,
        height: MediaQuery.of(context).size.height * 0.75,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.wifi_off_rounded,
                size: 40,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              "Server or Network Error",
              style: AppTextStyles.h1.copyWith(
                fontSize: 18,
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Obx(() => Text(
              controller.errorMessage.value.isNotEmpty
                  ? controller.errorMessage.value
                  : "Unable to connect to server. Please check your internet connection and try again.",
              style: AppTextStyles.body.copyWith(
                fontSize: 13,
                color: AppColors.black.withValues(alpha: 0.6),
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            )),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () async {
                await controller.fetchDashboard(showLoading: true);
                if (Get.isRegistered<BannerController>()) {
                  Get.find<BannerController>().fetchBanners(showLoading: false);
                }
                if (Get.isRegistered<AnnouncementController>()) {
                  Get.find<AnnouncementController>().fetchAnnouncements();
                }
              },
              icon: const Icon(Icons.refresh_rounded, size: 20, color: Colors.white),
              label: const Text(
                "Refresh",
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AppLiveVideoPlayer extends StatefulWidget {
  final String? videoId;
  final String? embedUrl;

  const AppLiveVideoPlayer({
    super.key,
    this.videoId,
    this.embedUrl,
  });

  @override
  State<AppLiveVideoPlayer> createState() => _AppLiveVideoPlayerState();
}

class _AppLiveVideoPlayerState extends State<AppLiveVideoPlayer> {
  YoutubePlayerController? _youtubeController;
  WebViewController? _webController;
  bool _isLoadingWeb = true;

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  @override
  void didUpdateWidget(covariant AppLiveVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoId != widget.videoId || oldWidget.embedUrl != widget.embedUrl) {
      _disposeCurrent();
      _initPlayer();
    }
  }

  void _disposeCurrent() {
    _youtubeController?.dispose();
    _youtubeController = null;
    _webController = null;
  }

  @override
  void dispose() {
    _disposeCurrent();
    super.dispose();
  }

  void _initPlayer() {
    final vId = widget.videoId?.trim();
    if (vId != null && vId.isNotEmpty) {
      _youtubeController = YoutubePlayerController(
        initialVideoId: vId,
        flags: const YoutubePlayerFlags(
          autoPlay: true,
          mute: true,
          isLive: true,
          forceHD: false,
          enableCaption: false,
        ),
      );
      return;
    }

    final safeUrl = (widget.embedUrl ?? '').trim();
    if (safeUrl.isNotEmpty) {
      _webController = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(Colors.black)
        ..setNavigationDelegate(
          NavigationDelegate(
            onPageStarted: (String url) {
              if (mounted) setState(() => _isLoadingWeb = true);
            },
            onPageFinished: (String url) {
              if (mounted) setState(() => _isLoadingWeb = false);
            },
            onNavigationRequest: (NavigationRequest request) {
              return NavigationDecision.prevent;
            },
          ),
        )
        ..loadRequest(
          Uri.parse(safeUrl),
          headers: const {'Referer': 'https://www.youtube.com'},
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_youtubeController != null) {
      return YoutubePlayer(
        controller: _youtubeController!,
        showVideoProgressIndicator: true,
        progressIndicatorColor: const Color(0xFFE11D48),
        progressColors: const ProgressBarColors(
          playedColor: Color(0xFFE11D48),
          handleColor: Color(0xFFE11D48),
        ),
      );
    }

    if (_webController != null) {
      return Container(
        color: Colors.black,
        child: Stack(
          children: [
            WebViewWidget(controller: _webController!),
            if (_isLoadingWeb)
              const Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Color(0xFFE11D48),
                ),
              ),
          ],
        ),
      );
    }

    return Container(color: Colors.black);
  }
}

class FullScreenLiveVideoPage extends StatelessWidget {
  final String title;
  final String? videoId;
  final String? embedUrl;

  const FullScreenLiveVideoPage({
    super.key,
    required this.title,
    this.videoId,
    this.embedUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: AppLiveVideoPlayer(
              videoId: videoId,
              embedUrl: embedUrl,
            ),
          ),
        ),
      ),
    );
  }
}
