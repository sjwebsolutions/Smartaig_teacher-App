import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/event_entry_controller.dart';
import '../models/active_event_model.dart';
import '../models/event_pass_applications_model.dart';
import '../themes/appColors_&_styles/app_Colors.dart';
import '../themes/appColors_&_styles/text_styles.dart';
import '../themes/app_bar/app_top_bar.dart';

class EventEntryScreen extends StatefulWidget {
  const EventEntryScreen({super.key});

  @override
  State<EventEntryScreen> createState() => _EventEntryScreenState();
}

class _EventEntryScreenState extends State<EventEntryScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<EventEntryController>()
        ? Get.find<EventEntryController>()
        : Get.put(EventEntryController());

    return Container(
      decoration: BoxDecoration(
        gradient: AppGradients.primary(
          begin: Alignment.topLeft,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppTopBar(
          title: "EVENT ENTRY",
          showBack: true,
          backgroundColor: Colors.transparent,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(52),
            child: Container(
              height: 44,
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: AppColors.primary,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.25),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                labelColor: Colors.white,
                unselectedLabelColor: const Color(0xFF64748B),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                tabs: const [
                  Tab(
                    height: 36,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.event_available_rounded, size: 16),
                        SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            "Active Events",
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Tab(
                    height: 36,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.badge_outlined, size: 16),
                        SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            "Pass Applications",
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        floatingActionButton: _tabController.index == 1
            ? FloatingActionButton.extended(
                onPressed: () {
                  final events = controller.activeEvents;
                  final selectedEvent = controller.selectedEvent.value;
                  if (selectedEvent != null) {
                    Get.toNamed('/eventCreateEntry', arguments: selectedEvent);
                  } else if (events.isNotEmpty) {
                    if (events.length == 1) {
                      Get.toNamed('/eventCreateEntry', arguments: events.first);
                    } else {
                      _showEventSelectionBottomSheet(context, events);
                    }
                  } else {
                    Get.toNamed('/eventCreateEntry');
                  }
                },
                icon: const Icon(Icons.add_rounded, color: Colors.white),
                label: const Text(
                  "CREATE ENTRY",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                backgroundColor: AppColors.primary,
                elevation: 6,
              )
            : null,
        body: SafeArea(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildActiveEventsTab(context, controller),
              _buildPassApplicationsTab(context, controller),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActiveEventsTab(BuildContext context, EventEntryController controller) {
    return Obx(() {
      if (controller.isLoading.value && controller.activeEvents.isEmpty) {
        return const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        );
      }

      if (controller.errorMessage.value.isNotEmpty && controller.activeEvents.isEmpty) {
        return RefreshIndicator(
          onRefresh: () => controller.fetchActiveEvents(),
          color: AppColors.primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Container(
              height: MediaQuery.of(context).size.height * 0.7,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.red.withValues(alpha: 0.1),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.error_outline_rounded,
                      size: 48,
                      color: Colors.red,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Failed to Load Events",
                    style: AppTextStyles.h1.copyWith(
                      fontSize: 18,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    controller.errorMessage.value,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body.copyWith(
                      fontSize: 12.5,
                      color: AppColors.black.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () => controller.fetchActiveEvents(),
                    icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 18),
                    label: const Text(
                      "RETRY",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }

      final events = controller.activeEvents;

      if (events.isEmpty) {
        return RefreshIndicator(
          onRefresh: () => controller.fetchActiveEvents(),
          color: AppColors.primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Container(
              height: MediaQuery.of(context).size.height * 0.7,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.event_busy_rounded,
                      size: 48,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "No Active Events",
                    style: AppTextStyles.h1.copyWith(
                      fontSize: 18,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "There are currently no active events available.",
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body.copyWith(
                      fontSize: 12.5,
                      color: AppColors.black.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: () => controller.fetchActiveEvents(),
        color: AppColors.primary,
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          itemCount: events.length,
          separatorBuilder: (context, index) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final event = events[index];
            return _buildEventCard(event);
          },
        ),
      );
    });
  }

  Widget _buildEventCard(ActiveEventItem event) {
    final hasBanner = event.bannerUrl != null && event.bannerUrl!.trim().isNotEmpty;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: () {
          Get.toNamed('/eventStudentSearch', arguments: event);
        },
        borderRadius: BorderRadius.circular(14),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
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
          clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner Image Header (Only shown if banner image URL exists)
          if (hasBanner)
            Stack(
              children: [
                CachedNetworkImage(
                  imageUrl: event.bannerUrl!,
                  height: 140,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    height: 140,
                    color: AppColors.primary.withValues(alpha: 0.08),
                    child: const Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  errorWidget: (context, url, error) => const SizedBox.shrink(),
                ),

                // Gradient Overlay on Banner
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.35),
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.65),
                        ],
                      ),
                    ),
                  ),
                ),

                // Event Code Badge (Top Left)
                if (event.eventCode != null && event.eventCode!.isNotEmpty)
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.3),
                          width: 0.8,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.confirmation_number_outlined,
                            color: Colors.white,
                            size: 12,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            event.eventCode!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Title & Subtitle at bottom of Banner
                Positioned(
                  bottom: 10,
                  left: 10,
                  right: 10,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.title ?? "Event",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15.5,
                          fontWeight: FontWeight.bold,
                          shadows: [
                            Shadow(
                              blurRadius: 4,
                              color: Colors.black54,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (event.subTitle != null &&
                          event.subTitle!.trim().isNotEmpty &&
                          !_isDummyText(event.subTitle)) ...[
                        const SizedBox(height: 2),
                        Text(
                          event.subTitle!,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),

          // Details Body
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // If there's no banner image, show Title, Subtitle & Event Code Badge at the top of the card
                if (!hasBanner) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          event.title ?? "Event",
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      if (event.eventCode != null && event.eventCode!.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.2),
                              width: 0.8,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.confirmation_number_outlined,
                                color: AppColors.primary,
                                size: 12,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                event.eventCode!,
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (event.subTitle != null &&
                      event.subTitle!.trim().isNotEmpty &&
                      !_isDummyText(event.subTitle)) ...[
                    const SizedBox(height: 3),
                    Text(
                      event.subTitle!,
                      style: TextStyle(
                        color: AppColors.black.withValues(alpha: 0.6),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Divider(height: 1, color: Color(0xFFF1F5F9)),
                  ),
                ],

                // Venue Row
                if (event.venue != null && event.venue!.isNotEmpty)
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.08),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.location_on_rounded,
                          color: AppColors.primary,
                          size: 15,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "VENUE",
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: AppColors.black.withValues(alpha: 0.45),
                                letterSpacing: 0.4,
                              ),
                            ),
                            Text(
                              event.venue!,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.black.withValues(alpha: 0.85),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                if (event.venue != null && event.venue!.isNotEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Divider(height: 1, color: Color(0xFFF1F5F9)),
                  ),

                // Date & Time Row
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoItem(
                        icon: Icons.calendar_month_rounded,
                        label: "START DATE",
                        value: event.startDate ?? "-",
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildInfoItem(
                        icon: Icons.event_rounded,
                        label: "END DATE",
                        value: event.endDate ?? "-",
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                Row(
                  children: [
                    Expanded(
                      child: _buildInfoItem(
                        icon: Icons.access_time_rounded,
                        label: "TIMINGS",
                        value: "${event.startTime ?? ''} - ${event.endTime ?? ''}",
                      ),
                    ),
                    if (event.maxGuestsPerStudent != null) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildInfoItem(
                          icon: Icons.people_outline_rounded,
                          label: "MAX GUESTS",
                          value: "${event.maxGuestsPerStudent} per student",
                        ),
                      ),
                    ],
                  ],
                ),

                const SizedBox(height: 10),

                // Requirement Badges / Tags Row
                Wrap(
                  spacing: 5,
                  runSpacing: 5,
                  children: [
                    _buildRequirementBadge(
                      "Live Telecast: ${event.liveTelecast?.isLive == true ? 'True' : 'False'}",
                      Icons.live_tv_rounded,
                      event.liveTelecast?.isLive == true ? Colors.red : Colors.grey,
                    ),
                    if (event.requiresApproval == true)
                      _buildRequirementBadge("Approval Required", Icons.check_circle_outline, Colors.orange),
                    if (event.requireAadhaar == true)
                      _buildRequirementBadge("Aadhaar Required", Icons.badge_outlined, Colors.indigo),
                    if (event.requirePhoto == true)
                      _buildRequirementBadge("Photo Required", Icons.camera_alt_outlined, Colors.purple),
                    if (event.allowMultipleCheckins == true)
                      _buildRequirementBadge("Multiple Check-ins", Icons.sync, Colors.teal)
                    else
                      _buildRequirementBadge("Single Check-in", Icons.lock_clock, Colors.blueGrey),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  ),
);
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 15, color: AppColors.primary.withValues(alpha: 0.6)),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  color: AppColors.black.withValues(alpha: 0.45),
                  letterSpacing: 0.4,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.black.withValues(alpha: 0.8),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRequirementBadge(String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  void _showEventSelectionBottomSheet(BuildContext context, List<ActiveEventItem> events) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 20,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag Handle Indicator
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),

            // Header Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.event_available_rounded, color: AppColors.primary, size: 20),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      "SELECT ACTIVE EVENT",
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: AppColors.primary, size: 22),
                  onPressed: () => Get.back(),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            const SizedBox(height: 14),

            // Event List Items
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                physics: const BouncingScrollPhysics(),
                itemCount: events.length,
                separatorBuilder: (context, index) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final event = events[index];
                  return Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    clipBehavior: Clip.antiAlias,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.12),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.04),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.08),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.event_note_rounded, color: AppColors.primary, size: 20),
                      ),
                      title: Text(
                        event.title ?? "Event",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14.5,
                          color: AppColors.primary,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (event.venue != null && event.venue!.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                const Icon(Icons.location_on_rounded, size: 12, color: Colors.grey),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    event.venue!,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.black.withValues(alpha: 0.65),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                          if (event.startDate != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              "Date: ${event.startDate}${event.endDate != null ? ' - ${event.endDate}' : ''}",
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: AppColors.black.withValues(alpha: 0.45),
                              ),
                            ),
                          ],
                        ],
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: AppColors.primary),
                      ),
                      onTap: () {
                        Get.back();
                        Get.toNamed('/eventCreateEntry', arguments: event);
                      },
                    ),
                  ),
                );
                },
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _buildPassApplicationsTab(BuildContext context, EventEntryController controller) {
    return Obx(() {
      final activeEvents = controller.activeEvents;
      final selectedEvent = controller.selectedEvent.value;

      return Column(
        children: [
          const SizedBox(height: 10),

          // Event Selection Selector (if active events exist)
          if (activeEvents.isNotEmpty) ...[
            Container(
              height: 38,
              margin: const EdgeInsets.symmetric(horizontal: 14),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: activeEvents.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  final ev = activeEvents[idx];
                  final isSelected = selectedEvent?.id == ev.id;
                  return InkWell(
                    onTap: () => controller.selectEvent(ev),
                    borderRadius: BorderRadius.circular(20),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected ? AppColors.primary : AppColors.primary.withValues(alpha: 0.2),
                          width: 1.2,
                        ),
                        boxShadow: [
                          if (isSelected)
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.25),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.event_note_rounded,
                            size: 14,
                            color: isSelected ? Colors.white : AppColors.primary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            ev.title ?? "Event ${idx + 1}",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                              color: isSelected ? Colors.white : AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
          ],

          // Search Box
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Container(
              height: 46,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.2), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: controller.searchController,
                onChanged: (val) {
                  controller.applicationsSearchQuery.value = val;
                  controller.fetchPassApplications();
                },
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87),
                textAlignVertical: TextAlignVertical.center,
                decoration: InputDecoration(
                  hintText: "Search pass number, student name...",
                  hintStyle: TextStyle(fontSize: 12.5, color: Colors.grey.shade400, fontWeight: FontWeight.w500),
                  prefixIcon: const Icon(Icons.search_rounded, size: 20, color: AppColors.primary),
                  suffixIcon: controller.applicationsSearchQuery.value.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.cancel_rounded, size: 18, color: AppColors.primary),
                          onPressed: () => controller.clearSearch(),
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Total Count / Header bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Applications (${controller.filteredApplications.length})",
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                if (selectedEvent != null)
                  Text(
                    selectedEvent.title ?? '',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Colors.grey.shade700),
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),

          // Main Content List
          Expanded(
            child: _buildApplicationsList(context, controller),
          ),
        ],
      );
    });
  }

  Widget _buildApplicationsList(BuildContext context, EventEntryController controller) {
    if (controller.isLoadingApplications.value && controller.passApplications.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }

    if (controller.applicationsErrorMessage.value.isNotEmpty && controller.passApplications.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline_rounded, color: Colors.red, size: 44),
              const SizedBox(height: 10),
              Text(
                "Failed to Load Applications",
                style: AppTextStyles.h2.copyWith(fontSize: 16, color: AppColors.primary),
              ),
              const SizedBox(height: 6),
              Text(
                controller.applicationsErrorMessage.value,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
              const SizedBox(height: 14),
              ElevatedButton.icon(
                onPressed: () => controller.fetchPassApplications(isRefresh: true),
                icon: const Icon(Icons.refresh_rounded, size: 16, color: Colors.white),
                label: const Text("RETRY", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              ),
            ],
          ),
        ),
      );
    }

    final items = controller.filteredApplications;

    if (items.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => controller.fetchPassApplications(isRefresh: true),
        color: AppColors.primary,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Container(
            height: MediaQuery.of(context).size.height * 0.45,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: AppColors.primary.withValues(alpha: 0.08), blurRadius: 10),
                    ],
                  ),
                  child: const Icon(Icons.assignment_outlined, size: 44, color: AppColors.primary),
                ),
                const SizedBox(height: 14),
                Text(
                  "No Pass Applications",
                  style: AppTextStyles.h1.copyWith(fontSize: 16, color: AppColors.primary),
                ),
                const SizedBox(height: 6),
                Text(
                  "No pass applications found for this event.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => controller.fetchPassApplications(isRefresh: true),
      color: AppColors.primary,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 80),
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = items[index];
          return _buildPassApplicationCard(item);
        },
      ),
    );
  }

  bool _isDummyText(String? text) {
    if (text == null || text.trim().isEmpty) return true;
    final lower = text.toLowerCase().trim();
    return lower.contains("ut esse") ||
        lower.contains("fugiat") ||
        lower.contains("lorem") ||
        lower.contains("ipsum") ||
        lower.contains("dolore") ||
        lower.contains("sit amet") ||
        lower.contains("consectetur") ||
        lower.contains("adipiscing") ||
        lower.contains("eiusmod") ||
        lower.contains("tempor") ||
        lower.contains("incididunt") ||
        lower.contains("labore") ||
        lower.contains("aliqua") ||
        lower.contains("veniam") ||
        lower.contains("nostrud") ||
        lower.contains("exercitation") ||
        lower.contains("ullamco") ||
        lower.contains("laboris") ||
        lower.contains("aliquip") ||
        lower.contains("commodo") ||
        lower.contains("consequat") ||
        lower.contains("duis") ||
        lower.contains("aute") ||
        lower.contains("irure") ||
        lower.contains("voluptate") ||
        lower.contains("velit") ||
        lower.contains("cillum") ||
        lower.contains("pariatur") ||
        lower.contains("excepteur") ||
        lower.contains("sint") ||
        lower.contains("occaecat") ||
        lower.contains("cupidatat") ||
        lower.contains("officia") ||
        lower.contains("deserunt") ||
        lower.contains("mollit") ||
        lower.contains("anim") ||
        lower.contains("id est");
  }

  Widget _buildPassApplicationCard(EventPassApplicationItem item) {
    final student = item.student;
    final attendees = item.attendees ?? [];
    final bool isApproved = (item.approvalStatus ?? '').toLowerCase() == 'approved';
    final bool isRejected = (item.approvalStatus ?? '').toLowerCase() == 'rejected';

    Color checkinColor = Colors.grey.shade700;
    String checkinText = "Not Entered";
    IconData checkinIcon = Icons.do_not_disturb_on_outlined;

    final status = (item.checkinStatus ?? '').toLowerCase();
    if (status == 'partially_entered') {
      checkinColor = const Color(0xFFD97706); // Amber
      checkinText = "Partially Entered";
      checkinIcon = Icons.timelapse_rounded;
    } else if (status == 'checked_in' || status == 'entered') {
      checkinColor = const Color(0xFF059669); // Emerald
      checkinText = "Checked In";
      checkinIcon = Icons.check_circle_rounded;
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Pass Number & Status Badges (Responsive Wrap to prevent overflow)
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 4,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.confirmation_number_outlined, size: 13, color: AppColors.primary),
                    const SizedBox(width: 4),
                    Text(
                      item.passNumber ?? 'PASS-XXXX',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Checkin Status Chip
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
                    decoration: BoxDecoration(
                      color: checkinColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: checkinColor.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(checkinIcon, size: 11, color: checkinColor),
                        const SizedBox(width: 3),
                        Text(
                          checkinText,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: checkinColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  // Approval Status Chip
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
                    decoration: BoxDecoration(
                      color: isApproved
                          ? Colors.green.shade50
                          : (isRejected ? Colors.red.shade50 : Colors.amber.shade50),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: isApproved
                            ? Colors.green.shade400
                            : (isRejected ? Colors.red.shade400 : Colors.amber.shade400),
                      ),
                    ),
                    child: Text(
                      (item.approvalStatus ?? 'pending').toUpperCase(),
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
                        color: isApproved
                            ? Colors.green.shade800
                            : (isRejected ? Colors.red.shade800 : Colors.amber.shade900),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Student or Outsider Info Card
          if (student != null) ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.03),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.08)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: (student.photoUrl != null && student.photoUrl!.isNotEmpty)
                        ? CachedNetworkImage(
                            imageUrl: student.photoUrl!,
                            fit: BoxFit.cover,
                            errorWidget: (c, u, e) => _buildInitialsAvatar(student.name),
                          )
                        : _buildInitialsAvatar(student.name),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          student.name ?? 'Student',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Class: ${student.studentClass ?? '-'} • Sec: ${student.section ?? '-'}",
                          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Colors.grey.shade700),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Adm: ${student.admissionNumber ?? '-'} | Roll: ${student.rollNo ?? '-'}",
                          style: TextStyle(fontSize: 10.5, color: Colors.grey.shade600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            // Outsider / Alumni Card
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.purple.shade50.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.purple.shade200),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: Colors.purple.shade100,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.person_pin_rounded, color: Colors.purple, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Outsider / Guest Pass",
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.purple),
                        ),
                        if (item.adminRemarks != null &&
                            item.adminRemarks!.trim().isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            item.adminRemarks!,
                            style: TextStyle(fontSize: 11, color: Colors.purple.shade800),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 8),

          // Created & Action Meta (Responsive Wrap)
          Wrap(
            spacing: 6,
            runSpacing: 2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (item.createdAt != null &&
                  item.createdAt!.trim().isNotEmpty)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.access_time_rounded, size: 12, color: Colors.grey.shade600),
                    const SizedBox(width: 4),
                    Text(
                      item.createdAt!,
                      style: TextStyle(fontSize: 10.5, color: Colors.grey.shade700, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              if (item.actionByName != null &&
                  item.actionByName!.trim().isNotEmpty) ...[
                Text("•", style: TextStyle(color: Colors.grey.shade400, fontSize: 10)),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.person_outline_rounded, size: 12, color: Colors.grey.shade600),
                    const SizedBox(width: 3),
                    Text(
                      "${item.actionByName} (${item.actionByRole ?? ''})",
                      style: TextStyle(fontSize: 10.5, color: Colors.grey.shade700, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ],
            ],
          ),

          const SizedBox(height: 8),
          const Divider(height: 1),
          const SizedBox(height: 6),

          // Attendees Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "ATTENDEES (${attendees.length})",
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                  letterSpacing: 0.5,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  "${item.totalAttendeesApproved ?? attendees.length} Approved",
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary),
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          // Attendees List
          ...attendees.map((att) => _buildAttendeeTile(att)),

          // Action Buttons (Approve / Reject) for Pending Passes
          if ((item.approvalStatus ?? '').toLowerCase() == 'pending') ...[
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 38,
                    child: OutlinedButton.icon(
                      onPressed: () => _confirmAction(
                        context: context,
                        controller: Get.find<EventEntryController>(),
                        passId: item.id,
                        action: "reject",
                        passNumber: item.passNumber,
                      ),
                      icon: const Icon(Icons.cancel_outlined, size: 16, color: Colors.red),
                      label: const Text("REJECT", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 12)),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: Colors.red.shade300, width: 1.2),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 38,
                    child: ElevatedButton.icon(
                      onPressed: () => _confirmAction(
                        context: context,
                        controller: Get.find<EventEntryController>(),
                        passId: item.id,
                        action: "approve",
                        passNumber: item.passNumber,
                      ),
                      icon: const Icon(Icons.check_circle_outline_rounded, size: 16, color: Colors.white),
                      label: const Text("APPROVE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade700,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _confirmAction({
    required BuildContext context,
    required EventEntryController controller,
    required dynamic passId,
    required String action,
    String? passNumber,
  }) {
    if (passId == null) {
      Get.snackbar(
        "Error",
        "Invalid pass ID",
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
      );
      return;
    }

    final remarksController = TextEditingController(
      text: action == 'approve' ? "Approved by Gate In-Charge" : "Rejected by Gate In-Charge",
    );

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    action == 'approve' ? Icons.check_circle_rounded : Icons.cancel_rounded,
                    color: action == 'approve' ? Colors.green.shade700 : Colors.red,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    action == 'approve' ? "Approve Pass" : "Reject Pass",
                    style: AppTextStyles.h2.copyWith(
                      fontSize: 16,
                      color: action == 'approve' ? Colors.green.shade700 : Colors.red,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                "Are you sure you want to $action pass ${passNumber ?? '#$passId'}?",
                style: const TextStyle(fontSize: 13, color: Colors.black87),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: remarksController,
                decoration: InputDecoration(
                  labelText: "Remarks",
                  hintText: "Enter remarks...",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
                style: const TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Get.back(),
                    child: const Text("CANCEL", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () async {
                      Get.back();
                      await controller.updatePassStatus(
                        passId: passId,
                        action: action,
                        remarks: remarksController.text.trim(),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: action == 'approve' ? Colors.green.shade700 : Colors.red,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text(
                      action.toUpperCase(),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAttendeeTile(PassApplicationAttendee att) {
    final bool isCheckedIn = att.isCheckedIn == true;

    IconData personIcon = Icons.person_outline_rounded;
    final type = (att.personType ?? '').toLowerCase();
    if (type == 'father') personIcon = Icons.face_rounded;
    if (type == 'mother') personIcon = Icons.face_3_rounded;
    if (type == 'student') personIcon = Icons.school_rounded;
    if (type == 'guardian') personIcon = Icons.shield_outlined;
    if (type == 'guest') personIcon = Icons.people_outline_rounded;

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.02),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.07)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Attendee Photo or Icon Avatar
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            clipBehavior: Clip.antiAlias,
            child: (att.photoUrl != null && att.photoUrl!.isNotEmpty)
                ? CachedNetworkImage(
                    imageUrl: att.photoUrl!,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => Icon(personIcon, color: AppColors.primary, size: 18),
                  )
                : Icon(personIcon, color: AppColors.primary, size: 18),
          ),
          const SizedBox(width: 10),
          // Attendee Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        att.name ?? 'Attendee',
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Colors.black87),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        (att.personType ?? 'Guest').toUpperCase(),
                        style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.primary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Wrap(
                  spacing: 8,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (att.mobileNo != null && att.mobileNo!.isNotEmpty)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.phone_android_rounded, size: 11, color: Colors.grey.shade600),
                          const SizedBox(width: 3),
                          Text(
                            att.mobileNo!,
                            style: TextStyle(fontSize: 10.5, color: Colors.grey.shade700, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    if (att.aadhaarMasked != null && att.aadhaarMasked!.isNotEmpty)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.badge_outlined, size: 11, color: Colors.grey.shade600),
                          const SizedBox(width: 3),
                          Text(
                            att.aadhaarMasked!,
                            style: TextStyle(fontSize: 10.5, color: Colors.grey.shade700, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                // Check-in status badge (Expanded to guarantee no overflow)
                Row(
                  children: [
                    Icon(
                      isCheckedIn ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
                      size: 12,
                      color: isCheckedIn ? const Color(0xFF059669) : Colors.grey.shade500,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        isCheckedIn
                            ? "Entered${att.checkedInAt != null ? ' at ${att.checkedInAt}' : ''}"
                            : "Not Checked-In",
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: isCheckedIn ? const Color(0xFF059669) : Colors.grey.shade600,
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
    );
  }

  Widget _buildInitialsAvatar(String? name) {
    final initials = (name ?? 'S')
        .trim()
        .split(' ')
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();
    return Container(
      color: AppColors.primary.withValues(alpha: 0.12),
      alignment: Alignment.center,
      child: Text(
        initials.isEmpty ? 'S' : initials,
        style: const TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }
}
