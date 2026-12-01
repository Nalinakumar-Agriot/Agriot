import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../../service/http/http_service.dart';
import '../model/harvest_stock_model.dart';
import '../model/inventory_model.dart';

class InventoryRepository {
  final HttpService _httpService = Get.find();

  Future<InventoryPaginatedResponse> getInventory({
    int page = 1,
    int pageSize = 20,
    String? tab,
    String? search,
  }) async {
    try {
      final params = <String>[
        'page=$page',
        'page_size=$pageSize',
      ];
      if (tab != null && tab.isNotEmpty) params.add('tab=$tab');
      if (search != null && search.isNotEmpty) {
        params.add('search=${Uri.encodeComponent(search)}');
      }
      final response = await _httpService.get(
        '/inventory/?${params.join('&')}',
      );
      final jsonData = json.decode(response.body);
      return InventoryPaginatedResponse.fromJson(jsonData);
    } catch (e) {
      throw Exception('Failed to load inventory: $e');
    }
  }

  Future<Map<String, dynamic>> getStats() async {
    try {
      final response = await _httpService.get('/inventory/stats/');
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to load inventory stats: $e');
    }
  }

  Future<Map<String, dynamic>> toggleRental({
    required int itemId,
    required bool available,
    String? rentalPrice,
    String? rentalUnit,
  }) async {
    try {
      final data = <String, dynamic>{
        'item_id': itemId,
        'rental_available': available,
      };
      if (rentalPrice != null) data['rental_price'] = rentalPrice;
      if (rentalUnit != null) data['rental_unit'] = rentalUnit;
      final response = await _httpService.post(
        '/inventory/toggle_rental/',
        data,
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to update rental status: $e');
    }
  }

  Future<Map<String, dynamic>> updateStatus({
    required int itemId,
    required String status,
  }) async {
    try {
      final response = await _httpService.post(
        '/inventory/update_status/',
        {'item_id': itemId, 'status': status},
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to update status: $e');
    }
  }

  Future<void> deleteInventory(int id) async {
    try {
      await _httpService.delete('/inventory/$id/');
    } catch (e) {
      throw Exception('Failed to delete inventory item: $e');
    }
  }

  Future<void> updateInventoryWithFiles({
    required int id,
    required Map<String, String> fields,
    Map<String, http.MultipartFile>? files,
  }) async {
    if (files != null && files.isNotEmpty) {
      await _httpService.patchMultipart(
        '/inventory/$id/',
        fields: fields,
        files: files,
      );
    } else {
      final decoded = <String, dynamic>{};
      for (final entry in fields.entries) {
        if (entry.value.isEmpty) {
          // Nullable fields clear their value; empty strings are not valid
          // for integer/decimal fields, and non-nullable fields are skipped
          // so the PATCH keeps the stored value.
          if (_nullableFields.contains(entry.key)) {
            decoded[entry.key] = null;
          }
          continue;
        }
        decoded[entry.key] = _tryDecode(entry.value);
      }
      await _httpService.patch('/inventory/$id/', decoded);
    }
  }

  /// FarmerInventory fields that allow null (see apps/farmer/models.py).
  static const _nullableFields = {
    'farm',
    'license_plate',
    'fuel_type',
    'last_service_date',
    'purchase_date',
    'next_service_date',
    'description',
    'rental_price',
    'rental_unit',
    'insurance_expiry',
    'rc_expiry',
    'pollution_expiry',
  };

  static dynamic _tryDecode(String value) {
    if (value == 'true') return true;
    if (value == 'false') return false;
    final asInt = int.tryParse(value);
    if (asInt != null) return asInt;
    final asDouble = double.tryParse(value);
    if (asDouble != null) return asDouble;
    if (value.startsWith('[') || value.startsWith('{')) {
      try {
        return json.decode(value);
      } catch (_) {}
    }
    return value;
  }

  Future<InventoryPaginatedResponse> getAllItems({int pageSize = 500}) async {
    try {
      final response = await _httpService.get(
        '/inventory/?page=1&page_size=$pageSize',
      );
      final jsonData = json.decode(response.body);
      return InventoryPaginatedResponse.fromJson(jsonData);
    } catch (e) {
      throw Exception('Failed to load inventory: $e');
    }
  }

  Future<void> createInventory(Map<String, dynamic> data) async {
    try {
      await _httpService.post('/inventory/', data);
    } catch (e) {
      throw Exception('Failed to create inventory: $e');
    }
  }

  Future<void> createInventoryWithFiles({
    required Map<String, String> fields,
    Map<String, http.MultipartFile>? files,
  }) async {
    await _httpService.postMultipart(
      '/inventory/',
      fields: fields,
      files: files ?? {},
    );
  }

  Future<Map<String, dynamic>> getDropdownOptions() async {
    try {
      final response = await _httpService.get('/inventory/dropdown-options/');
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to load dropdown options: $e');
    }
  }

  Future<Map<String, dynamic>> quickAddLocation(String name) async {
    try {
      final response = await _httpService.post(
        '/inventory/quick-add-location/',
        {'name': name},
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to add location: $e');
    }
  }

  Future<Map<String, dynamic>> quickAddInventoryType(String name) async {
    try {
      final response = await _httpService.post(
        '/inventory/quick-add-type/',
        {'name': name},
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to add inventory type: $e');
    }
  }

  Future<Map<String, dynamic>> quickAddCategory(String name, {String layoutType = 'Warehouse'}) async {
    try {
      final response = await _httpService.post(
        '/inventory/quick-add-category/',
        {'name': name, 'layout_type': layoutType},
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to add category: $e');
    }

  }

  Future<Map<String, dynamic>> quickAddVendor(String name) async {
    try {
      final response = await _httpService.post(
        '/dropdowns/quick-add-expense-vendor/',
        {'vendor_name': name},
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to add vendor: $e');
    }
  }

  Future<Map<String, dynamic>> quickAddUnit(String name) async {
    try {
      final response = await _httpService.post(
        '/expenses/quick-add-expense-unit/',
        {'name': name},
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to add unit: $e');
    }
  }

  Future<Map<String, dynamic>> addStockLog({
    required int itemId,
    required String action,
    required double quantity,
    required String logDate,
    String notes = '',
  }) async {
    try {
      final response = await _httpService.post(
        '/inventory/stock_log/',
        {
          'item_id': itemId,
          'action': action,
          'quantity': quantity,
          'log_date': logDate,
          'notes': notes,
        },
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to add stock log: $e');
    }
  }

  Future<Map<String, dynamic>> getStockLogs(int itemId) async {
    try {
      final response = await _httpService.get(
        '/inventory/stock_logs/?item_id=$itemId',
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to load stock logs: $e');
    }
  }

  // ── Harvest Produce & Stock (website inventory harvest tab parity) ──

  Future<HarvestStockPage> getHarvestStock({
    int page = 1,
    int pageSize = 20,
    String? search,
    int? farmId,
    String? status,
  }) async {
    try {
      final params = <String>['page=$page', 'page_size=$pageSize'];
      if (search != null && search.isNotEmpty) {
        params.add('search=${Uri.encodeComponent(search)}');
      }
      if (farmId != null) params.add('farm_id=$farmId');
      if (status != null && status.isNotEmpty) {
        params.add('status=${Uri.encodeComponent(status)}');
      }
      final response = await _httpService.get(
        '/inventory/harvest-stock/?${params.join('&')}',
      );
      final jsonData = json.decode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200 || response.statusCode == 201) {
        return HarvestStockPage.fromJson(jsonData);
      }
      throw Exception(jsonData['error'] ?? 'Unable to fetch harvest stock');
    } catch (e) {
      throw Exception(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<Map<String, dynamic>> recordHarvestLoss({
    required int splitId,
    required double quantity,
    String? reason,
    String? date,
    double? estimatedValue,
    String? notes,
  }) async {
    try {
      final response = await _httpService.post('/inventory/harvest-loss/', {
        'split_id': splitId,
        'loss_quantity': quantity,
        if (reason != null && reason.isNotEmpty) 'loss_reason': reason,
        if (date != null && date.isNotEmpty) 'loss_date': date,
        if (estimatedValue != null) 'estimated_loss_value': estimatedValue,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      });
      final jsonData = json.decode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonData;
      }
      throw Exception(jsonData['error'] ?? 'Unable to record loss');
    } catch (e) {
      throw Exception(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<List<HarvestLossRecord>> getHarvestLossHistory({int? splitId}) async {
    try {
      final response = await _httpService.get(
        '/inventory/harvest-loss/history/${splitId != null ? '?split_id=$splitId' : ''}',
      );
      final jsonData = json.decode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200 || response.statusCode == 201) {
        return (jsonData['results'] as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(HarvestLossRecord.fromJson)
            .toList();
      }
      throw Exception(jsonData['error'] ?? 'Unable to fetch loss history');
    } catch (e) {
      throw Exception(e.toString().replaceFirst('Exception: ', ''));
    }
  }
}
