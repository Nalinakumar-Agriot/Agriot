import 'dart:convert';
import 'package:get/get.dart';
import '../../../service/http/http_service.dart';
import '../model/payroll_model.dart';

class PayrollRepository {
  final HttpService _httpService = Get.find();

  Future<PayrollListResponse> getPayrolls({
    int page = 1,
    int pageSize = 20,
    int? staff,
    String? start,
    String? end,
  }) async {
    try {
      final params = <String>[
        'page=$page',
        'page_size=$pageSize',
        if (staff != null) 'staff=$staff',
        if (start != null) 'start=${Uri.encodeQueryComponent(start)}',
        if (end != null) 'end=${Uri.encodeQueryComponent(end)}',
      ].join('&');
      final response = await _httpService.get('/payrolls/?$params');
      return PayrollListResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load payrolls: $e');
    }
  }

  Future<PendingPayoutResponse> getPendingPayouts({
    required int staffId,
  }) async {
    try {
      final response = await _httpService.get(
        '/payrolls/pending_payouts/?staff_id=$staffId',
      );
      return PendingPayoutResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load pending payouts: $e');
    }
  }

  Future<PayrollRunSheetResponse> getRunSheet({
    required DateTime fromDate,
    required DateTime toDate,
  }) async {
    try {
      final response = await _httpService.get(
        '/payrolls/run_sheet/?from_date=${_dateParam(fromDate)}'
        '&to_date=${_dateParam(toDate)}',
      );
      return PayrollRunSheetResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load payroll run sheet: $e');
    }
  }

  Future<void> executePaycheck({
    required int staffId,
    required double presentDays,
    required String gross,
    required String advance,
    required String incentive,
    required String netPay,
    required String method,
    required DateTime fromDate,
    required DateTime toDate,
    required DateTime paymentDate,
  }) async {
    try {
      await _httpService.post('/payrolls/execute_paycheck/', {
        'staff_id': staffId,
        'present': presentDays,
        'gross': gross,
        'advance': advance,
        'incentive': incentive,
        'net_pay': netPay,
        'method': method,
        'from_date': _dateParam(fromDate),
        'to_date': _dateParam(toDate),
        'payment_date': _dateParam(paymentDate),
      });
    } catch (e) {
      throw Exception('Failed to execute paycheck: $e');
    }
  }

  Future<Map<String, dynamic>> bulkExecutePaycheck({
    required List<Map<String, dynamic>> items,
    required String method,
    required DateTime fromDate,
    required DateTime toDate,
    required DateTime paymentDate,
  }) async {
    try {
      final response = await _httpService
          .post('/payrolls/bulk_execute_paycheck/', {
            'items': items,
            'method': method,
            'from_date': _dateParam(fromDate),
            'to_date': _dateParam(toDate),
            'payment_date': _dateParam(paymentDate),
          });
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to bulk execute paycheck: $e');
    }
  }

  String _dateParam(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  Future<void> updateEmployeeRate({
    required int staffId,
    required String rate,
    required String frequency,
  }) async {
    try {
      await _httpService.post('/payrolls/update_employee_rate/', {
        'staff_id': staffId,
        'rate': rate,
        'frequency': frequency,
      });
    } catch (e) {
      throw Exception('Failed to update rate: $e');
    }
  }
}
