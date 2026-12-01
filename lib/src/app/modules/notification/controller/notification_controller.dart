import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../repository/notification_repository.dart';
import '../model/notification_item.dart';
import '../model/notification_model.dart';
import '../model/notification_count.dart';

class NotificationController extends GetxController {
  final NotificationRepository _repository = NotificationRepository();

  final RxList<NotificationItem> items = <NotificationItem>[].obs;
  final RxBool isLoading = true.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasMore = false.obs;
  final RxString error = ''.obs;
  final RxInt currentPage = 1.obs;
  final notificationCount = NotificationCount(total: 0, read: 0, unread: 0).obs;

  static const int _pageSize = 20;

  List<NotificationModel> get groupedNotifications {
    final Map<String, List<NotificationItem>> grouped = {};
    for (final item in items) {
      final dateKey = item.createdAt.split('T').first;
      grouped.putIfAbsent(dateKey, () => []).add(item);
    }
    final groups = grouped.entries
        .map(
          (entry) => NotificationModel(
            timeStamp: entry.key,
            notifications: entry.value,
          ),
        )
        .toList();
    groups.sort((a, b) => b.timeStamp.compareTo(a.timeStamp));
    return groups;
  }

  @override
  void onInit() {
    fetchAll();
    super.onInit();
  }

  @override
  void onClose() {
    markAllAsRead();
    super.onClose();
  }

  Future<void> fetchAll() async {
    try {
      isLoading(true);
      error('');
      currentPage.value = 1;
      final page = await _repository.getNotifications(
        page: 1,
        pageSize: _pageSize,
      );
      items.assignAll(page.items);
      hasMore(items.length < page.count);
      _syncCount();
    } catch (e) {
      error(_errorText(e));
    } finally {
      isLoading(false);
    }
  }

  Future<void> refreshNotifications() => fetchAll();

  Future<void> loadMore() async {
    if (isLoading.value || isLoadingMore.value || !hasMore.value) return;
    try {
      isLoadingMore(true);
      final next = currentPage.value + 1;
      final page = await _repository.getNotifications(
        page: next,
        pageSize: _pageSize,
      );
      items.addAll(page.items);
      currentPage.value = next;
      hasMore(items.length < page.count);
      _syncCount();
    } catch (_) {
      _showError('Could not load more notifications');
    } finally {
      isLoadingMore(false);
    }
  }

  Future<void> markAsRead(NotificationItem item) async {
    if (item.isRead) return;
    item.isRead = true;
    items.refresh();
    _syncCount();
    try {
      await _repository.markAsRead(item.id);
    } catch (_) {
      item.isRead = false;
      items.refresh();
      _syncCount();
      _showError('Could not mark notification as read');
    }
  }

  Future<void> markAllAsRead() async {
    if (items.isEmpty || items.every((n) => n.isRead)) return;
    for (final item in items) {
      item.isRead = true;
    }
    items.refresh();
    _syncCount();
    try {
      await _repository.markAllAsRead();
    } catch (_) {
      _showError('Could not mark all as read');
    }
  }

  Future<void> clearAll() async {
    try {
      await _repository.clearAll();
      items.clear();
      hasMore(false);
      currentPage.value = 1;
      notificationCount.value = NotificationCount(
        total: 0,
        read: 0,
        unread: 0,
      );
    } catch (_) {
      _showError('Could not clear notifications');
    }
  }

  void _syncCount() {
    final unread = items.where((item) => !item.isRead).length;
    notificationCount.value = NotificationCount(
      total: items.length,
      read: items.length - unread,
      unread: unread,
    );
  }

  String _errorText(Object error) =>
      error.toString().replaceFirst(RegExp(r'^Exception: '), '').trim();

  void _showError(String message) {
    Get.snackbar(
      'Error',
      message,
      backgroundColor: Colors.redAccent,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
