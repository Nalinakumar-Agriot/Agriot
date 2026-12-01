import 'package:argiot/src/app/widgets/custom_app_bar.dart';
import 'package:argiot/src/core/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../widgets/page_loading.dart';
import '../../controller/notification_controller.dart';
import '../widgets/notification_list.dart';

class NotificationView extends GetView<NotificationController> {
  const NotificationView({super.key});

  void _confirmClearAll() {
    Get.defaultDialog(
      title: 'Clear all notifications?',
      middleText: 'This removes every notification from your list.',
      textConfirm: 'Clear',
      textCancel: 'Cancel',
      confirmTextColor: Colors.white,
      buttonColor: AppColors.primary,
      onConfirm: () {
        Get.back();
        controller.clearAll();
      },
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: CustomAppBar(
      titleText: 'Notifications',
      showBackButton: true,
      actions: [
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, color: AppColors.heading),
          color: Colors.white,
          onSelected: (value) {
            if (value == 'mark_all') {
              controller.markAllAsRead();
            } else if (value == 'clear_all') {
              _confirmClearAll();
            }
          },
          itemBuilder: (_) => const [
            PopupMenuItem(
              value: 'mark_all',
              child: Text(
                'Mark all as read',
                style: TextStyle(fontSize: 14, color: AppColors.heading),
              ),
            ),
            PopupMenuItem(
              value: 'clear_all',
              child: Text(
                'Clear all',
                style: TextStyle(fontSize: 14, color: AppColors.heading),
              ),
            ),
          ],
        ),
      ],
    ),
    body: Obx(() {
      if (controller.isLoading.value) {
        return const PageLoading();
      }

      if (controller.error.isNotEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                controller.error.value,
                style: const TextStyle(color: AppColors.slate),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: controller.refreshNotifications,
                child: const Text('Retry'),
              ),
            ],
          ),
        );
      }

      return NotificationList(controller: controller);
    }),
  );
}
