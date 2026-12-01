import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../../service/http/http_service.dart';
import '../model/trade_customer_model.dart';
import '../model/trade_sales_transaction_model.dart';
import '../model/trade_outstanding_model.dart';

class TradeSalesLedgerRepository {
  final HttpService _httpService = Get.find();

  /// Upload a customer document (website parity: Document row titled
  /// "Customer Document - {name}" with the selected document category),
  /// returns the created document id.
  Future<int> uploadCustomerDocument({
    required String filePath,
    required String title,
    required String category,
    required String description,
  }) async {
    try {
      final file = await http.MultipartFile.fromPath('file', filePath);
      final response = await _httpService.postMultipart(
        '/documents/',
        fields: {'title': title, 'category': category, 'description': description},
        files: {'file': file},
      );
      final body = json.decode(response.body);
      final id = body['id'];
      if (id is int) return id;
      if (id is num) return id.toInt();
      throw Exception('Document upload failed');
    } catch (e) {
      throw Exception('Failed to upload document: $e');
    }
  }

  Future<TradeCustomerListResponse> getCustomers({
    int page = 1,
    int pageSize = 20,
    String? status,
    String? search,
  }) async {
    try {
      var query = '?page=$page&page_size=$pageSize';
      if (status != null && status.isNotEmpty && status != 'All') {
        query += '&status=$status';
      }
      if (search != null && search.isNotEmpty) {
        query += '&search=$search';
      }
      final response = await _httpService.get('/customers/$query');
      return TradeCustomerListResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load customers: $e');
    }
  }

  Future<TradeCustomer> getCustomer(int id) async {
    try {
      final response = await _httpService.get('/customers/$id/');
      return TradeCustomer.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load customer: $e');
    }
  }

  Future<TradeCustomer> createCustomer(TradeCustomer customer) async {
    try {
      final response = await _httpService.post('/customers/', customer.toJson());
      if (response.statusCode >= 400) {
        final body = json.decode(response.body);
        final messages = <String>[];
        body.forEach((field, errors) {
          if (errors is List) {
            for (final err in errors) {
              messages.add('$field: $err');
            }
          }
        });
        throw Exception(messages.isNotEmpty ? messages.join('\n') : 'Failed to create customer');
      }
      return TradeCustomer.fromJson(json.decode(response.body));
    } catch (e) {
      if (e is Exception && !e.toString().contains('Failed to create customer')) {
        rethrow;
      }
      throw Exception('Failed to create customer: $e');
    }
  }

  Future<TradeCustomer> updateCustomer(int id, TradeCustomer customer) async {
    try {
      final response = await _httpService.put('/customers/$id/', customer.toJson());
      if (response.statusCode >= 400) {
        final body = json.decode(response.body);
        final messages = <String>[];
        body.forEach((field, errors) {
          if (errors is List) {
            for (final err in errors) {
              messages.add('$field: $err');
            }
          }
        });
        throw Exception(messages.isNotEmpty ? messages.join('\n') : 'Failed to update customer');
      }
      return TradeCustomer.fromJson(json.decode(response.body));
    } catch (e) {
      if (e is Exception && !e.toString().contains('Failed to update customer')) {
        rethrow;
      }
      throw Exception('Failed to update customer: $e');
    }
  }

  Future<TradeSalesTransactionListResponse> getCustomerTransactions({
    required int customerId,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final query = '?page=$page&page_size=$pageSize';
      final response = await _httpService.get(
        '/customers/$customerId/transactions/$query',
      );
      return TradeSalesTransactionListResponse.fromJson(
        json.decode(response.body),
      );
    } catch (e) {
      throw Exception('Failed to load customer transactions: $e');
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

  Future<TradeOutstandingListResponse> getCustomerOutstandings({
    required int customerId,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final query = '?page=$page&page_size=$pageSize';
      final response = await _httpService.get(
        '/customers/$customerId/outstandings/$query',
      );
      return TradeOutstandingListResponse.fromJson(
        json.decode(response.body),
      );
    } catch (e) {
      throw Exception('Failed to load customer outstandings: $e');
    }
  }

  Future<void> deleteCustomer(int id) async {
    try {
      await _httpService.delete('/customers/$id/');
    } catch (e) {
      throw Exception('Failed to delete customer: $e');
    }
  }
}
