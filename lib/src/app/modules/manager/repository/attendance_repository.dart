import 'dart:convert';
import 'package:get/get.dart';
import '../../../service/http/http_service.dart';
import '../model/attendance_grid_model.dart';

class AttendanceRepository {
  final HttpService _httpService = Get.find();

  Future<AttendanceGridResponse> getMonthlyGrid({int? month, int? year}) async {
    try {
      String endpoint = '/attendance/monthly_grid/';
      if (month != null && year != null) {
        endpoint += '?month=$month&year=$year';
      }
      final response = await _httpService.get(endpoint);
      return AttendanceGridResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load attendance grid: $e');
    }
  }

  Future<AttendanceItem> createAttendance({
    required String date,
    required String status,
    required int staff,
  }) async {
    try {
      final response = await _httpService.post('/attendance/', {
        'date': date,
        'status': status,
        'is_paid': false,
        'staff': staff,
      });
      return AttendanceItem.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to create attendance: $e');
    }
  }

  Future<AttendanceItem> updateAttendance({
    required int id,
    required String status,
  }) async {
    try {
      final response = await _httpService.patch('/attendance/$id/', {
        'status': status,
      });
      return AttendanceItem.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to update attendance: $e');
    }
  }

  Future<void> deleteAttendance({required int id}) async {
    try {
      await _httpService.delete('/attendance/$id/');
    } catch (e) {
      throw Exception('Failed to clear attendance: $e');
    }
  }

  Future<Map<String, int>> bulkUpdateAttendance({
    required String date,
    required String status,
  }) async {
    try {
      final response = await _httpService.post('/attendance/bulk_update/', {
        'date': date,
        'status': status,
      });
      final body = json.decode(response.body);
      if (body is! Map<String, dynamic>) {
        throw const FormatException('Invalid bulk attendance response.');
      }

      int readCount(String key) {
        final value = body[key];
        if (value is int) return value;
        if (value is num) return value.toInt();
        if (value is String) {
          final parsed = int.tryParse(value);
          if (parsed != null) return parsed;
        }
        throw FormatException('Missing or invalid "$key" in response.');
      }

      return {
        'count': readCount('count'),
        'skipped_joining': readCount('skipped_joining'),
        'skipped_paid': readCount('skipped_paid'),
      };
    } catch (e) {
      throw Exception('Failed to bulk update attendance: $e');
    }
  }
}
