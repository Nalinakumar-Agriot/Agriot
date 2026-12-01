import 'dart:convert';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../service/http/http_service.dart';

class DashboardRepository {
  final HttpService _httpService = Get.find();

  /// Pin "today" to the device's local date — attendance rows are written
  /// with client dates, so the API must read them back for the same day.
  String get _date => DateFormat('yyyy-MM-dd').format(DateTime.now());

  Future<Map<String, dynamic>> _getSection(
    String path, {
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final start = DateFormat('yyyy-MM-dd').format(startDate);
    final end = DateFormat('yyyy-MM-dd').format(endDate);
    final response = await _httpService.get(
      '$path?date=$_date&start_date=$start&end_date=$end',
    );
    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    }
    return {};
  }

  /// Hero, KPI cards, farm status, weather, subscription.
  Future<Map<String, dynamic>> getOverview({
    required DateTime startDate,
    required DateTime endDate,
  }) => _getSection(
    '/dashboard/overview/',
    startDate: startDate,
    endDate: endDate,
  );

  /// Sales / expense / task analytics charts.
  Future<Map<String, dynamic>> getAnalytics({
    required DateTime startDate,
    required DateTime endDate,
  }) => _getSection(
    '/dashboard/analytics/',
    startDate: startDate,
    endDate: endDate,
  );

  /// Inventory & machinery, workforce, financials/payroll.
  Future<Map<String, dynamic>> getOperations({
    required DateTime startDate,
    required DateTime endDate,
  }) => _getSection(
    '/dashboard/operations/',
    startDate: startDate,
    endDate: endDate,
  );

  /// Nearby mandi prices + market picker lists.
  Future<Map<String, dynamic>> getMarket({
    required DateTime startDate,
    required DateTime endDate,
  }) =>
      _getSection('/dashboard/market/', startDate: startDate, endDate: endDate);
}
