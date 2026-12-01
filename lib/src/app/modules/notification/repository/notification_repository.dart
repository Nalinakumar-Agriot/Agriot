import 'dart:convert';
import 'package:get/get.dart';
import '../../../service/http/http_service.dart';
import '../model/notification_count.dart';
import '../model/notification_item.dart';
import '../model/notification_page.dart';

class NotificationRepository {
  final HttpService _httpService = Get.find();

  Future<NotificationPage> getNotifications({
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await _httpService.get(
        '/notifications/?page=$page&page_size=$pageSize',
      );
      final Map<String, dynamic> jsonMap = json.decode(response.body);
      final List<dynamic> notificationsJson = jsonMap['notifications'] ?? [];
      return NotificationPage(
        items: notificationsJson
            .map((item) => NotificationItem.fromJson(item))
            .toList(),
        count: jsonMap['count'] as int? ?? notificationsJson.length,
      );
    } catch (e) {
      throw Exception('Failed to load notifications: $e');
    }
  }

  Future<NotificationCount> getNotificationCount() async {
    try {
      final response = await _httpService.get('/notifications/unread-count/');
      final Map<String, dynamic> jsonMap = json.decode(response.body);
      return NotificationCount.fromJson(jsonMap);
    } catch (_) {
      return NotificationCount(total: 0, read: 0, unread: 0);
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _httpService.post('/notifications/read-all/', {});
    } catch (_) {}
  }

  Future<void> markAsRead(int id) async {
    await _httpService.post('/notifications/$id/read/', {});
  }

  Future<void> clearAll() async {
    await _httpService.post('/notifications/clear-all/', {});
  }
}
