import 'dart:convert';
import 'package:get/get.dart';
import '../../../service/http/http_service.dart';
import '../model/trade_sales_transaction_model.dart';

class TradeSalesRepository {
  final HttpService _httpService = Get.find();

  Future<TradeSalesTransactionListResponse> getTransactions({
    int page = 1,
    int pageSize = 20,
    String? category,
    String? farmId,
    String? farmName,
    String? dateFilter,
    String? customer,
    String? paymentMethod,
    String? dateFrom,
    String? dateTo,
    bool outstandingOnly = false,
    String? search,
  }) async {
    try {
      // `view=sales` returns the website's financials_sales inflow list
      // (same rows + ordering as financials_sales.html).
      var query = '?page=$page&page_size=$pageSize&view=sales';
      if (category != null && category.isNotEmpty) {
        query += '&category=${Uri.encodeQueryComponent(category)}';
      }
      if (farmId != null && farmId.isNotEmpty) {
        query += '&farm_id=$farmId';
      }
      if (farmName != null && farmName.isNotEmpty) {
        query += '&farm_name=${Uri.encodeQueryComponent(farmName)}';
      }
      if (dateFilter != null && dateFilter.isNotEmpty) {
        query += '&date_filter=$dateFilter';
      }
      if (customer != null && customer.isNotEmpty) {
        query += '&customer=${Uri.encodeQueryComponent(customer)}';
      }
      if (paymentMethod != null && paymentMethod.isNotEmpty) {
        query += '&payment_method=${Uri.encodeQueryComponent(paymentMethod)}';
      }
      if (dateFrom != null && dateFrom.isNotEmpty) {
        query += '&date_from=$dateFrom';
      }
      if (dateTo != null && dateTo.isNotEmpty) {
        query += '&date_to=$dateTo';
      }
      if (outstandingOnly) query += '&outstanding_only=true';
      if (search != null && search.isNotEmpty) {
        query += '&search=${Uri.encodeQueryComponent(search)}';
      }
      final response = await _httpService.get('/transactions/$query');
      return TradeSalesTransactionListResponse.fromJson(
        json.decode(response.body),
      );
    } catch (e) {
      throw Exception('Failed to load transactions: $e');
    }
  }

  Future<TradeSalesTransaction> getTransactionDetail(int id) async {
    try {
      final response = await _httpService.get('/transactions/$id/');
      return TradeSalesTransaction.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load transaction details: $e');
    }
  }

  Future<void> deleteTransaction(int id) async {
    try {
      await _httpService.delete('/transactions/$id/');
    } catch (e) {
      throw Exception('Failed to delete transaction: $e');
    }
  }
}
