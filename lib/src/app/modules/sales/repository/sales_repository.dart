import 'dart:convert';
import 'package:get/get.dart';
import '../../../service/http/http_service.dart';
import '../model/sales_transaction_model.dart';

class SalesRepository {
  final HttpService _httpService = Get.find();

  Future<SalesTransactionListResponse> getTransactions({
    int page = 1,
    int pageSize = 20,
    String? category,
    String? customer,
    String? paymentMethod,
    String? farmId,
    String? farmName,
    String? dateFilter,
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
      if (farmId != null && farmId.isNotEmpty) {
        query += '&farm_id=$farmId';
      }
      if (farmName != null && farmName.isNotEmpty) {
        query += '&farm_name=${Uri.encodeQueryComponent(farmName)}';
      }
      if (dateFilter != null && dateFilter.isNotEmpty) {
        query += '&date_filter=$dateFilter';
      }
      if (search != null && search.trim().isNotEmpty) {
        query += '&search=${Uri.encodeQueryComponent(search.trim())}';
      }
      final response = await _httpService.get('/transactions/$query');
      return SalesTransactionListResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load transactions: $e');
    }
  }

  Future<SalesTransaction> getTransactionDetail(int id) async {
    try {
      final response = await _httpService.get('/transactions/$id/');
      return SalesTransaction.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load transaction details: $e');
    }
  }

  Future<SalesTransaction> updateTransaction({
    required int id,
    required Map<String, dynamic> data,
  }) async {
    try {
      final response = await _httpService.put('/transactions/$id/', data);
      return SalesTransaction.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to update transaction: $e');
    }
  }

  Future<Map<String, dynamic>> createSale({
    required String description,
    String? category,
    String? customItemName,
    int? farmId,
    int? cropSplitId,
    String? grade,
    String? loadWeight,
    String? unit,
    required double amount,
    String gstRate = '0',
    double customGstRate = 0,
    double discount = 0,
    String discountType = 'amount',
    double commission = 0,
    String commissionType = 'amount',
    String paymentMethod = 'Bank Transfer',
    required String closeDate,
    required double paidAmount,
    String? dueDate,
    bool hasSaleExpenses = false,
    List<SaleExpense>? saleExpenses,
  }) async {
    try {
      final body = <String, dynamic>{
        'description': description,
        'amount': amount.toString(),
        'close_date': closeDate,
        'paid_amount': paidAmount.toString(),
        'payment_method': paymentMethod,
        'gst_rate': gstRate,
        'discount': discount.toString(),
        'discount_type': discountType,
        'commission': commission.toString(),
        'commission_type': commissionType,
        'has_sale_expenses': hasSaleExpenses,
      };

      if (category != null) body['category'] = category;
      if (customItemName != null && customItemName.isNotEmpty) {
        body['custom_item_name'] = customItemName;
      }
      if (farmId != null) body['farm_id'] = farmId;
      if (cropSplitId != null) body['crop_split_id'] = cropSplitId;
      if (grade != null && grade.isNotEmpty) body['grade'] = grade;
      if (loadWeight != null && loadWeight.isNotEmpty)
        body['load_weight'] = loadWeight;
      if (unit != null) body['unit'] = unit;
      if (customGstRate > 0) body['custom_gst_rate'] = customGstRate.toString();
      if (dueDate != null) body['due_date'] = dueDate;
      if (hasSaleExpenses && saleExpenses != null && saleExpenses.isNotEmpty) {
        body['sale_expenses'] = saleExpenses.map((e) => e.toJson()).toList();
      }

      final response = await _httpService.post('/sales/create/', body);
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to create sale: $e');
    }
  }

  Future<List<HarvestedCrop>> getHarvestedCrops({
    int? farmId,
    int? splitId,
    String? grade,
  }) async {
    try {
      final params = <String>[];
      if (farmId != null) params.add('farm_id=$farmId');
      if (splitId != null) params.add('split_id=$splitId');
      if (grade != null && grade.isNotEmpty) {
        params.add('grade=${Uri.encodeQueryComponent(grade)}');
      }
      final query = params.isEmpty ? '' : '?${params.join('&')}';
      final response = await _httpService.get(
        '/dropdowns/harvested-crops/$query',
      );
      final List<dynamic> data = json.decode(response.body);
      return data.map((e) => HarvestedCrop.fromJson(e)).toList();
    } catch (e) {
      throw Exception('Failed to load harvested crops: $e');
    }
  }

  Future<List<CustomerTypeInfo>> getCustomerTypes() async {
    try {
      final response = await _httpService.get('/dropdowns/customer-types/');
      final List<dynamic> data = json.decode(response.body);
      return data.map((e) => CustomerTypeInfo.fromJson(e)).toList();
    } catch (e) {
      throw Exception('Failed to load customer types: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getCustomers() async {
    try {
      final response = await _httpService.get('/customers/');
      final data = json.decode(response.body);
      final List<dynamic> results = data['results'] ?? data;
      return results.cast<Map<String, dynamic>>();
    } catch (e) {
      throw Exception('Failed to load customers: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getVendors() async {
    try {
      final response = await _httpService.get('/vendors/');
      final data = json.decode(response.body);
      final List<dynamic> results = data['results'] ?? data;
      return results.cast<Map<String, dynamic>>();
    } catch (e) {
      throw Exception('Failed to load vendors: $e');
    }
  }

  Future<Map<String, dynamic>> getExpenseDropdowns() async {
    try {
      final response = await _httpService.get('/dropdowns/expenses/');
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to load expense dropdowns: $e');
    }
  }

  Future<Map<String, dynamic>> createCustomerType({
    required String name,
    String? description,
  }) async {
    try {
      final body = <String, dynamic>{'name': name};
      if (description != null && description.isNotEmpty) {
        body['description'] = description;
      }
      final response = await _httpService.post(
        '/dropdowns/customer-types/',
        body,
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to create customer type: $e');
    }
  }

  Future<Map<String, dynamic>> createCustomerQuick({
    required String name,
    String? companyName,
    String? contactNumber,
    int? customerTypeId,
  }) async {
    try {
      final body = <String, dynamic>{
        'name': name,
        'address': '',
        'status': 'Active',
      };
      if (companyName != null && companyName.isNotEmpty) {
        body['company_name'] = companyName;
      }
      if (contactNumber != null && contactNumber.isNotEmpty) {
        body['contact_number'] = contactNumber;
      }
      if (customerTypeId != null) {
        body['customer_type'] = customerTypeId;
      }
      final response = await _httpService.post('/customers/', body);
      if (response.statusCode >= 400) {
        final bodyMap = json.decode(response.body);
        final messages = <String>[];
        bodyMap.forEach((field, errors) {
          if (errors is List) {
            for (final err in errors) {
              messages.add('$field: $err');
            }
          }
        });
        throw Exception(
          messages.isNotEmpty
              ? messages.join('\n')
              : 'Failed to create customer',
        );
      }
      return json.decode(response.body);
    } catch (e) {
      if (e is Exception &&
          !e.toString().contains('Failed to create customer')) {
        rethrow;
      }
      throw Exception('Failed to create customer: $e');
    }
  }

  Future<Map<String, dynamic>> createTransaction({
    required int farmId,
    required String description,
    required String amount,
    required String category,
    String? buyerName,
    String? balanceAmount,
    required String closeDate,
    String? paymentMethod,
    String? quantity,
    String? unit,
    int? cropSplitId,
    String? documentType,
  }) async {
    try {
      final body = {
        'farm': farmId,
        'description': description,
        'amount': amount,
        'category': category,
        'category_color': _saleColor(category),
        'tags': 'Inflow',
        'status': 'Sale',
        'close_date': closeDate,
      };
      if (buyerName != null && buyerName.isNotEmpty) {
        body['vendor_name_text'] = buyerName;
      }
      if (balanceAmount != null) {
        body['balance_amount'] = balanceAmount;
      }
      if (paymentMethod != null && paymentMethod.isNotEmpty) {
        body['payment_method'] = paymentMethod;
      }
      if (quantity != null && quantity.isNotEmpty) {
        body['quantity'] = quantity;
      }
      if (unit != null) {
        body['unit'] = unit;
      }
      if (cropSplitId != null) {
        body['crop_split'] = cropSplitId.toString();
      }
      if (documentType != null) {
        body['document_type'] = documentType;
      }

      final response = await _httpService.post('/transactions/', body);
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to create transaction: $e');
    }
  }

  Future<Map<String, dynamic>> getDropdowns() async {
    try {
      final response = await _httpService.get('/dropdowns/expenses/');
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to load dropdowns: $e');
    }
  }

  String _saleColor(String category) {
    switch (category) {
      case 'Produce':
        return '#10B981';
      case 'Seeds':
        return '#3B82F6';
      case 'Fertilizers':
        return '#8B5CF6';
      case 'Equipment':
        return '#F59E0B';
      default:
        return '#10B981';
    }
  }
}
