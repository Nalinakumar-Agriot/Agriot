import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../../service/http/http_service.dart';
import '../model/vendor_model.dart';
import '../../trade_sales_ledger/model/trade_sales_transaction_model.dart';
import '../../trade_sales_ledger/model/trade_outstanding_model.dart';

class VendorRepository {
  final HttpService _httpService = Get.find();

  Future<VendorListResponse> getVendors({
    int page = 1,
    int pageSize = 20,
    String? search,
  }) async {
    try {
      var query = '?page=$page&page_size=$pageSize';
      if (search != null && search.isNotEmpty) {
        query += '&search=$search';
      }
      final response = await _httpService.get('/vendors/$query');
      return VendorListResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load vendors: $e');
    }
  }

  Future<Vendor> getVendor(int id) async {
    try {
      final response = await _httpService.get('/vendors/$id/');
      return Vendor.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load vendor: $e');
    }
  }

  Future<Vendor> createVendor(Vendor vendor, {String? filePath}) async {
    try {
      final fields = vendor.toJson().map((k, v) => MapEntry(k, v.toString()));
      final files = <String, http.MultipartFile>{};
      if (filePath != null && filePath.isNotEmpty) {
        files['document_file'] = await http.MultipartFile.fromPath('document_file', filePath);
      }
      final response = await _httpService.postMultipart('/vendors/', fields: fields, files: files);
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
        throw Exception(
          messages.isNotEmpty ? messages.join('\n') : 'Failed to create vendor',
        );
      }
      return Vendor.fromJson(json.decode(response.body));
    } catch (e) {
      if (e is Exception && !e.toString().contains('Failed to create vendor')) {
        rethrow;
      }
      throw Exception('Failed to create vendor: $e');
    }
  }

  Future<Vendor> updateVendor(int id, Vendor vendor, {String? filePath}) async {
    try {
      final fields = vendor.toJson().map((k, v) => MapEntry(k, v.toString()));
      final files = <String, http.MultipartFile>{};
      if (filePath != null && filePath.isNotEmpty) {
        files['document_file'] = await http.MultipartFile.fromPath('document_file', filePath);
      }
      // Detail routes only allow GET/PUT/PATCH/DELETE — POST returned 405.
      final response = await _httpService.patchMultipart('/vendors/$id/', fields: fields, files: files);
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
        throw Exception(
          messages.isNotEmpty ? messages.join('\n') : 'Failed to update vendor',
        );
      }
      return Vendor.fromJson(json.decode(response.body));
    } catch (e) {
      if (e is Exception && !e.toString().contains('Failed to update vendor')) {
        rethrow;
      }
      throw Exception('Failed to update vendor: $e');
    }
  }

  Future<void> deleteVendor(int id) async {
    try {
      await _httpService.delete('/vendors/$id/');
    } catch (e) {
      throw Exception('Failed to delete vendor: $e');
    }
  }

  Future<TradeSalesTransactionListResponse> getVendorTransactions({
    required int vendorId,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final query = '?page=$page&page_size=$pageSize';
      final response = await _httpService.get(
        '/vendors/$vendorId/transactions/$query',
      );
      return TradeSalesTransactionListResponse.fromJson(
        json.decode(response.body),
      );
    } catch (e) {
      throw Exception('Failed to load vendor transactions: $e');
    }
  }

  Future<TradeOutstandingListResponse> getVendorOutstandings({
    required int vendorId,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final query = '?page=$page&page_size=$pageSize';
      final response = await _httpService.get(
        '/vendors/$vendorId/outstandings/$query',
      );
      return TradeOutstandingListResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load vendor outstandings: $e');
    }
  }

  Future<Map<String, dynamic>> settleVendorOutstanding({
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
}
