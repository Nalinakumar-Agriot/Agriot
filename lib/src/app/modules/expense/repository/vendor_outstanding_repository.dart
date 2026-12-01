import 'dart:convert';
import 'package:get/get.dart';
import '../../../service/http/http_service.dart';
import '../../trade_sales_ledger/model/trade_outstanding_model.dart';
import '../model/vendor_model.dart';

class VendorOutstandingRepository {
  final HttpService _httpService = Get.find();

  Future<TradeOutstandingListResponse> getVendorOutstandings({
    int page = 1,
    int pageSize = 50,
    String? status,
  }) async {
    try {
      var query = '?page=$page&page_size=$pageSize&type=vendor';
      if (status != null && status.isNotEmpty && status != 'All') {
        query += '&status=$status';
      }
      final response = await _httpService.get('/outstanding/$query');
      return TradeOutstandingListResponse.fromJson(
        json.decode(response.body),
      );
    } catch (e) {
      throw Exception('Failed to load vendor outstandings: $e');
    }
  }

  Future<Map<String, dynamic>> getVendorOutstandingSummary() async {
    try {
      final response = await _httpService.get('/outstanding/vendor_summary/');
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to load vendor summary: $e');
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

  Future<Map<String, dynamic>> addVendorInvoice({
    String? invoiceNo,
    required String dueDate,
    required double amountTotal,
    String status = 'Unpaid',
  }) async {
    try {
      final body = <String, dynamic>{
        'due_date': dueDate,
        'amount_total': amountTotal,
        'status': status,
      };
      if (invoiceNo != null && invoiceNo.isNotEmpty) {
        body['invoice_no'] = 'Vendor: $invoiceNo';
      } else {
        body['invoice_no'] = 'Vendor: GEN-${DateTime.now().millisecondsSinceEpoch}';
      }
      final response = await _httpService.post(
        '/outstanding/add_invoice/',
        body,
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to add vendor invoice: $e');
    }
  }

  Future<void> deleteOutstanding(int outstandingId) async {
    try {
      await _httpService.delete('/outstanding/$outstandingId/');
    } catch (e) {
      throw Exception('Failed to delete outstanding: $e');
    }
  }

  Future<VendorListResponse> getVendors() async {
    try {
      final response = await _httpService.get('/vendors/?page_size=100');
      return VendorListResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load vendors: $e');
    }
  }
}
