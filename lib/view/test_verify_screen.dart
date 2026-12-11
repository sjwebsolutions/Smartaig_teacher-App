import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controller/entrance_test_queue_controller.dart';
import '../models/entrance_test_queue_model.dart';
import '../themes/appColors_&_styles/app_Colors.dart';
import '../themes/app_bar/app_top_bar.dart';
import '../utils/app_snackbar.dart';
import 'test_verify_scanner_screen.dart';

class TestVerifyScreen extends StatefulWidget {
  const TestVerifyScreen({super.key});

  @override
  State<TestVerifyScreen> createState() => _TestVerifyScreenState();
}

class _TestVerifyScreenState extends State<TestVerifyScreen> {
  late final TextEditingController _codeController;
  String _selectedVia = "code"; // 'code' or 'qr'

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController();
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  String _formatDateTime(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return "N/A";
    try {
      final dt = DateTime.parse(dateStr).toLocal();
      return DateFormat('dd MMM yyyy, hh:mm a').format(dt);
    } catch (_) {
      return dateStr;
    }
  }

  String _getStatusText(String? status, bool isPending) {
    if (status != null && status.isNotEmpty) {
      return status.replaceAll('_', ' ').toUpperCase();
    }
    return isPending ? "PENDING" : "VERIFIED";
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<EntranceTestQueueController>()
        ? Get.find<EntranceTestQueueController>()
        : Get.put(EntranceTestQueueController());

    return DefaultTabController(
      length: 3,
      child: Container(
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
            title: "Test Verify",
            showBack: true,
            showDivider: false,
          ),
          body: SafeArea(
            child: Column(
              children: [
                // Persistent Verification Form Top Section (Always Visible)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  child: Column(
                    children: [
                      _buildPersistentVerifyCard(context, controller),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),

                // Main Content Area with Queue & Tabs
                Expanded(
                  child: Obx(() {
                    if (controller.isLoading.value) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      );
                    }

                    if (controller.errorMessage.value.isNotEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: AppColors.red.withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.error_outline_rounded,
                                  color: AppColors.red,
                                  size: 40,
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                "Failed to Load Verification Data",
                                style: TextStyle(
                                  color: AppColors.red,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                controller.errorMessage.value,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Color(0xFF475569),
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 18),
                              ElevatedButton.icon(
                                onPressed: () => controller.fetchVerificationQueue(),
                                icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 18),
                                label: const Text(
                                  "Retry",
                                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    final data = controller.queueData;
                    if (data == null) {
                      return const Center(
                        child: Text(
                          "No data available",
                          style: TextStyle(color: Color(0xFF0F172A), fontSize: 15, fontWeight: FontWeight.w600),
                        ),
                      );
                    }

                    final pendingQueue = data.pendingQueue ?? [];
                    final recentVerified = data.recentVerified ?? [];

                    return Column(
                      children: [
                        // Stats & TabBar Header
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Column(
                            children: [
                              _buildOverviewCard(data),
                              const SizedBox(height: 8),

                              // TabBar Container
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.1)),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primary.withValues(alpha: 0.04),
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: TabBar(
                                  indicator: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    color: AppColors.primary,
                                  ),
                                  labelColor: Colors.white,
                                  unselectedLabelColor: const Color(0xFF64748B),
                                  labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                                  unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
                                  indicatorSize: TabBarIndicatorSize.tab,
                                  dividerColor: Colors.transparent,
                                  tabs: const [
                                    Tab(
                                      height: 36,
                                      text: "Pending",
                                    ),
                                    Tab(
                                      height: 36,
                                      text: "Verified",
                                    ),
                                    Tab(
                                      height: 36,
                                      text: "All",
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 4),

                        // TabBarView Area
                        Expanded(
                          child: TabBarView(
                            children: [
                              // Tab 1: Pending Queue View
                              RefreshIndicator(
                                onRefresh: () => controller.fetchVerificationQueue(isRefresh: true),
                                color: AppColors.primary,
                                child: SingleChildScrollView(
                                  physics: const AlwaysScrollableScrollPhysics(),
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      if (pendingQueue.isEmpty)
                                        _buildEmptyCard("No candidates in pending queue")
                                      else
                                        ...pendingQueue.map((item) => _buildCandidateCard(item, isPending: true)),
                                      const SizedBox(height: 20),
                                    ],
                                  ),
                                ),
                              ),

                              // Tab 2: Recent Verified View
                              RefreshIndicator(
                                onRefresh: () => controller.fetchVerificationQueue(isRefresh: true),
                                color: AppColors.primary,
                                child: SingleChildScrollView(
                                  physics: const AlwaysScrollableScrollPhysics(),
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      if (recentVerified.isEmpty)
                                        _buildEmptyCard("No recently verified candidates")
                                      else
                                        ...recentVerified.map((item) => _buildCandidateCard(item, isPending: false)),
                                      const SizedBox(height: 20),
                                    ],
                                  ),
                                ),
                              ),

                              // Tab 3: All View
                              RefreshIndicator(
                                onRefresh: () => controller.fetchVerificationQueue(isRefresh: true),
                                color: AppColors.primary,
                                child: SingleChildScrollView(
                                  physics: const AlwaysScrollableScrollPhysics(),
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      if (pendingQueue.isNotEmpty) ...[
                                        _buildSectionHeader(
                                          title: "Pending Queue",
                                          count: pendingQueue.length,
                                          icon: Icons.pending_actions_rounded,
                                          color: const Color(0xFFD97706),
                                        ),
                                        const SizedBox(height: 8),
                                        ...pendingQueue.map((item) => _buildCandidateCard(item, isPending: true)),
                                        const SizedBox(height: 14),
                                      ],
                                      if (recentVerified.isNotEmpty) ...[
                                        _buildSectionHeader(
                                          title: "Recent Verified",
                                          count: recentVerified.length,
                                          icon: Icons.verified_rounded,
                                          color: const Color(0xFF059669),
                                        ),
                                        const SizedBox(height: 8),
                                        ...recentVerified.map((item) => _buildCandidateCard(item, isPending: false)),
                                      ],
                                      if (pendingQueue.isEmpty && recentVerified.isEmpty)
                                        _buildEmptyCard("No verification candidates found"),
                                      const SizedBox(height: 20),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPersistentVerifyCard(BuildContext context, EntranceTestQueueController controller) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.1)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 38,
                  child: TextField(
                    controller: _codeController,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                      color: Color(0xFF0F172A),
                    ),
                    decoration: InputDecoration(
                      hintText: _selectedVia == 'code' ? "Enter Code (e.g. 450005)" : "Enter QR String...",
                      hintStyle: TextStyle(color: Colors.grey[400], fontSize: 12.5, letterSpacing: 0),
                      prefixIcon: Icon(
                        _selectedVia == 'code' ? Icons.pin_rounded : Icons.qr_code_2_rounded,
                        color: AppColors.primary,
                        size: 18,
                      ),
                      suffixIcon: _codeController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 16, color: Colors.grey),
                              onPressed: () {
                                _codeController.clear();
                                setState(() {});
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 38,
                child: Obx(() => ElevatedButton(
                      onPressed: controller.isVerifying.value
                          ? null
                          : () async {
                              final textVal = _codeController.text.trim();
                              if (textVal.isEmpty) {
                                AppSnackBar.error("Please enter verification code or QR token.");
                                return;
                              }
                              final success = await controller.verifyCandidate(
                                codeOrQr: textVal,
                                via: _selectedVia,
                              );
                              if (success) {
                                _codeController.clear();
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: controller.isVerifying.value
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              "VERIFY",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    )),
              ),
              const SizedBox(width: 6),
              SizedBox(
                height: 38,
                width: 38,
                child: IconButton(
                  onPressed: () async {
                    final scannedCode = await Get.to(() => const TestVerifyScannerScreen());
                    if (scannedCode != null && scannedCode.toString().isNotEmpty) {
                      final codeStr = scannedCode.toString();
                      _codeController.text = codeStr;
                      setState(() => _selectedVia = 'qr');
                      controller.verifyCandidate(codeOrQr: codeStr, via: 'qr');
                    }
                  },
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFF0284C7),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.qr_code_scanner_rounded, color: Colors.white, size: 18),
                ),
              ),
            ],
          ),

          // Verification Response Message Banner (When lastVerifyResult is available)
          Obx(() {
            final res = controller.lastVerifyResult.value;
            if (res == null) return const SizedBox.shrink();

            final isSuccess = res.success == true;
            final reg = res.data?.registration;

            return Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: isSuccess ? const Color(0xFFF0FDF4) : const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSuccess ? const Color(0xFF86EFAC) : const Color(0xFFFCA5A5),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        isSuccess ? Icons.check_circle_rounded : Icons.cancel_rounded,
                        color: isSuccess ? const Color(0xFF16A34A) : AppColors.red,
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          res.message ?? (isSuccess ? "Candidate Verified Successfully!" : "Verification Failed"),
                          style: TextStyle(
                            color: isSuccess ? const Color(0xFF15803D) : AppColors.red,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, size: 16, color: Colors.grey),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () {
                          controller.lastVerifyResult.value = null;
                        },
                      ),
                    ],
                  ),
                  if (reg != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      "Approved: ${reg.fullName ?? 'N/A'} (${reg.refNumber ?? 'N/A'}) - Class: ${reg.className ?? 'N/A'}",
                      style: const TextStyle(
                        color: Color(0xFF334155),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildOverviewCard(EntranceTestQueueData data) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildStatItem(
              label: "Pending",
              value: "${data.pendingCount ?? (data.pendingQueue?.length ?? 0)}",
              icon: Icons.hourglass_top_rounded,
              color: const Color(0xFFD97706),
            ),
          ),
          Container(height: 38, width: 1, color: const Color(0xFFF1F5F9)),
          Expanded(
            child: _buildStatItem(
              label: "Verified",
              value: "${data.recentVerified?.length ?? 0}",
              icon: Icons.verified_rounded,
              color: const Color(0xFF059669),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 12.5,
            fontWeight: FontWeight.bold,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF64748B),
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required int count,
    required IconData icon,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(7),
          ),
          child: Icon(icon, size: 16, color: color),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFF0F172A),
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          child: Text(
            "$count",
            style: TextStyle(
              color: color,
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyCard(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.06),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.inbox_outlined,
              size: 32,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCandidateCard(EntranceTestQueueItem item, {required bool isPending}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.08), width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row: Candidate Name & Badges + Status Badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.fullName?.isNotEmpty == true ? item.fullName! : "N/A",
                      style: const TextStyle(
                        color: Color(0xFF0F172A),
                        fontSize: 15.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (item.className != null && item.className!.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: const Color(0xFFBFDBFE)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.school_outlined, size: 12, color: Color(0xFF1D4ED8)),
                                const SizedBox(width: 4),
                                Text(
                                  item.className!,
                                  style: const TextStyle(
                                    color: Color(0xFF1D4ED8),
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (item.streamName != null && item.streamName!.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3E8FF),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: const Color(0xFFE9D5FF)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.menu_book_rounded, size: 12, color: Color(0xFF7E22CE)),
                                const SizedBox(width: 4),
                                Text(
                                  item.streamName!,
                                  style: const TextStyle(
                                    color: Color(0xFF7E22CE),
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Status Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: isPending
                      ? const Color(0xFFFEF3C7)
                      : const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(
                    color: isPending
                        ? const Color(0xFFFDE68A)
                        : const Color(0xFF86EFAC),
                  ),
                ),
                child: Text(
                  _getStatusText(item.status, isPending),
                  style: TextStyle(
                    color: isPending
                        ? const Color(0xFFB45309)
                        : const Color(0xFF15803D),
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Ref Number & Verification Code Banner
          if ((item.refNumber != null && item.refNumber!.isNotEmpty) ||
              (item.verificationCode != null && item.verificationCode!.isNotEmpty)) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F9FF),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFBAE6FD)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (item.refNumber != null && item.refNumber!.isNotEmpty)
                    Row(
                      children: [
                        const Icon(Icons.tag_rounded, size: 15, color: Color(0xFF0369A1)),
                        const SizedBox(width: 4),
                        Text(
                          "Ref: ${item.refNumber!}",
                          style: const TextStyle(
                            color: Color(0xFF0369A1),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  if (item.verificationCode != null && item.verificationCode!.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0284C7),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        "Code: ${item.verificationCode!}",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],

          // Information Details Container (Father Details, Assigned Teacher, Exam Pattern)
          if (item.fatherName != null ||
              item.assignedTeacher != null ||
              item.examPattern != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFF1F5F9)),
              ),
              child: Column(
                children: [
                  if (item.fatherName != null && item.fatherName!.isNotEmpty)
                    _buildDetailRow(
                      icon: Icons.person_outline_rounded,
                      label: "Father Name",
                      value: "${item.fatherName}${item.fatherMobile != null && item.fatherMobile!.isNotEmpty ? ' (${item.fatherMobile})' : ''}",
                    ),
                  if (item.assignedTeacher != null) ...[
                    if (item.fatherName != null && item.fatherName!.isNotEmpty) const SizedBox(height: 6),
                    _buildDetailRow(
                      icon: Icons.assignment_ind_outlined,
                      label: "Teacher",
                      value: "${item.assignedTeacher?.name ?? 'N/A'}${item.assignedTeacher?.uid != null ? ' (UID: ${item.assignedTeacher?.uid})' : ''}",
                    ),
                  ],
                  if (item.examPattern != null && item.examPattern!.isNotEmpty) ...[
                    if (item.fatherName != null || item.assignedTeacher != null) const SizedBox(height: 6),
                    _buildDetailRow(
                      icon: Icons.quiz_outlined,
                      label: "Exam Pattern",
                      value: "${item.examPattern}${item.durationMinutes != null ? ' (${item.durationMinutes} mins)' : ''}",
                    ),
                  ],
                ],
              ),
            ),
          ],

          // Footer Row: Via / Expires / Verified At
          if (item.verifiedAt != null || item.verifiedVia != null || item.expiresAt != null) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Divider(height: 1, thickness: 0.7, color: Color(0xFFF1F5F9)),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (item.verifiedVia != null)
                  Row(
                    children: [
                      const Icon(Icons.phonelink_setup_rounded, size: 13, color: Color(0xFF64748B)),
                      const SizedBox(width: 4),
                      Text(
                        "Via: ${item.verifiedVia}",
                        style: const TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                if (item.expiresAt != null)
                  Row(
                    children: [
                      const Icon(Icons.timer_outlined, size: 13, color: Color(0xFFD97706)),
                      const SizedBox(width: 4),
                      Text(
                        "Expires: ${_formatDateTime(item.expiresAt)}",
                        style: const TextStyle(
                          color: Color(0xFFD97706),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                if (item.verifiedAt != null)
                  Row(
                    children: [
                      const Icon(Icons.access_time_rounded, size: 13, color: Color(0xFF64748B)),
                      const SizedBox(width: 4),
                      Text(
                        _formatDateTime(item.verifiedAt),
                        style: const TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 14, color: const Color(0xFF64748B)),
        const SizedBox(width: 6),
        Text(
          "$label: ",
          style: const TextStyle(
            color: Color(0xFF64748B),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: Color(0xFF334155),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
