import 'dart:convert';
import 'package:get/get.dart';
import '../../../service/http/http_service.dart';
import '../model/trade_outstanding_model.dart';

class OutstandingRepository {
  final HttpService _httpService = Get.find();

  Future<TradeOutstandingListResponse> getCustomerOutstandings({
    int page = 1,
    int pageSize = 50,
    String? status,
  }) async {
    try {
      var query = '?page=$page&page_size=$pageSize&type=customer';
      if (status != null && status.isNotEmpty && status != 'All') {
        query += '&status=$status';
      }
      final response = await _httpService.get('/outstanding/$query');
      return TradeOutstandingListResponse.fromJson(
        json.decode(response.body),
      );
    } catch (e) {
      throw Exception('Failed to load outstandings: $e');
    }
  }

  Future<Map<String, dynamic>> getOutstandingSummary() async {
    try {
      final response = await _httpService.get('/outstanding/summary/');
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to load summary: $e');
    }
  }

  Future<Map<String, dynamic>> settleOutstanding({
    required int outstandingId,
    required String paymentType,
    required double amountPaid,
    String paymentMethod = 'Cash',
    String notes = '',
  }) async {
    try {
      final body = <String, dynamic>{
        'payment_type': paymentType,
        'amount_paid': amountPaid,
        'payment_method': paymentMethod,
        'notes': notes,
      };
      final response = await _httpService.post(
        '/outstanding/$outstandingId/pay/',
        body,
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to settle outstanding: $e');
    }
  }

  Future<Map<String, dynamic>> addInvoice({
    int? customerId,
    String? invoiceNo,
    required String dueDate,
    required double amountTotal,
  }) async {
    try {
      final body = <String, dynamic>{
        'due_date': dueDate,
        'amount_total': amountTotal,
      };
      if (customerId != null) body['customer_id'] = customerId;
      if (invoiceNo != null && invoiceNo.isNotEmpty) {
        body['invoice_no'] = invoiceNo;
      }
      final response = await _httpService.post(
        '/outstanding/add_invoice/',
        body,
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to add invoice: $e');
    }
  }
}
