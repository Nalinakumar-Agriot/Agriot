import 'package:flutter/material.dart';
import 'package:argiot/src/core/app_colors.dart';
import '../../controller/notification_controller.dart';
import 'notification_card.dart';

/// Scrollable notifications feed: date groups, lazy loading near the bottom
/// and a loading footer. Reads its state from the controller's reactive
/// fields (list is rendered inside the screen's Obx).
class NotificationList extends StatelessWidget {
  final NotificationController controller;

  const NotificationList({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final groups = controller.groupedNotifications;
    if (groups.isEmpty) return _buildEmptyState();

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: controller.refreshNotifications,
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          // Lazy loading: fetch the next page near the bottom.
          if (notification.metrics.axis == Axis.vertical) {
            final metrics = notification.metrics;
            if (metrics.pixels >= metrics.maxScrollExtent - 400) {
              controller.loadMore();
            }
          }
          return false;
        },
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
          itemCount:
              groups.length + (controller.isLoadingMore.value ? 1 : 0),
          itemBuilder: (context, index) {
            if (index >= groups.length) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              );
            }
            final group = groups[index];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    group.formattedDate,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: AppColors.heading,
                    ),
                  ),
                ),
                ...group.notifications.map(
                  (n) => NotificationCard(
                    notification: n,
                    onMarkRead: () => controller.markAsRead(n),
                  ),
                ),
                if (index < groups.length - 1)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Divider(height: 1, color: AppColors.trackInactive),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState() => const Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.notifications_none, size: 48, color: Color(0xFFCCCCCC)),
        SizedBox(height: 8),
        Text(
          'No notifications',
          style: TextStyle(fontSize: 14, color: Color(0xFF7B8D99)),
        ),
      ],
    ),
  );
}
