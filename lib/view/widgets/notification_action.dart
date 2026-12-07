import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controller/notification_controller.dart';
import '../../themes/appColors_&_styles/app_Colors.dart';

class NotificationAction extends StatelessWidget {
  final Color? iconColor;
  const NotificationAction({super.key, this.iconColor});

  @override
  Widget build(BuildContext context) {
    final notificationController = Get.isRegistered<NotificationController>()
        ? Get.find<NotificationController>()
        : Get.put(NotificationController());

    return Obx(() {
      final count = notificationController.calculatedUnreadCount;
      final showBadge = count > 0 || notificationController.hasNewNotifications.value;
      final badgeText = count > 99 ? '99+' : (count > 0 ? '$count' : '1');

      return Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          IconButton(
            onPressed: () {
              notificationController.markAsRead();
              notificationController.fetchNotifications(isRefresh: true);
              Get.toNamed('/notifications');
            },
            icon: Icon(Icons.notifications_none_rounded, color: iconColor ?? AppColors.primary, size: 28),
          ),
          if (showBadge)
            Positioned(
              right: 6,
              top: 6,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Color(0xFFDC2626),
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(
                  minWidth: 16,
                  minHeight: 16,
                ),
                child: Center(
                  child: Text(
                    badgeText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      height: 1.0,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
        ],
      );
    });
  }
}
