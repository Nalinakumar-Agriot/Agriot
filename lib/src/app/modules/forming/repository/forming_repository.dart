import 'dart:convert';
import 'dart:io';
import 'package:argiot/src/app/modules/expense/model/vendor_model.dart';
import 'package:argiot/src/app/modules/expense/model/expense_edit_history_model.dart';
import 'package:argiot/src/app/modules/forming/model/consumption_model.dart';
import 'package:argiot/src/app/modules/forming/model/consumption_utility_model.dart';
import 'package:argiot/src/app/modules/forming/model/customer_model.dart';
import 'package:argiot/src/app/modules/forming/model/transaction_model.dart';
import 'package:argiot/src/app/modules/forming/model/crew_task_model.dart';
import 'package:argiot/src/app/modules/forming/model/crop_split_model.dart';
import 'package:argiot/src/app/modules/forming/model/farm_activity_model.dart';
import 'package:argiot/src/app/modules/registration/model/dropdown_item.dart';
import 'package:argiot/src/app/modules/market/model/agri_location_model.dart';
import 'package:argiot/src/app/modules/market/model/labour_model.dart';
import 'package:argiot/src/app/modules/market/model/depot_model.dart';
import 'package:argiot/src/app/modules/market/model/equipment_model.dart';
import 'package:argiot/src/app/modules/market/model/market_index_model.dart';
import 'package:argiot/src/app/modules/market/model/daily_price_history_model.dart';
import 'package:argiot/src/app/modules/market/model/blueprint_model.dart';
import 'package:argiot/src/app/modules/smart_farming_guide/model/guideline_model.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../../controller/app_controller.dart';
import '../../../service/http/http_exception.dart';
import '../../../service/http/http_service.dart';
import '../model/land.dart';

class FormingRepository {
  final HttpService _httpService = Get.find();

  final AppDataController appDeta = Get.put(AppDataController());

  Future<List<Land>> getLandsWithCrops() async {
    try {
      final response = await _httpService.get('/farms/?page_size=100');
      final Map<String, dynamic> body = json.decode(response.body);
      final List<dynamic> jsonData = body['results'] as List<dynamic>? ?? [];
      return jsonData.map((x) => Land.fromJson(x)).toList();
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  /// Paginated farms list with server-side search/filters (lazy loading).
  Future<LandListResponse> getFarmsPage({
    int page = 1,
    int pageSize = 15,
    String? search,
    String? health,
    String? region,
  }) async {
    try {
      final params = StringBuffer('?page=$page&page_size=$pageSize');
      if (search != null && search.trim().isNotEmpty) {
        params.write('&search=${Uri.encodeQueryComponent(search.trim())}');
      }
      if (health != null && health.isNotEmpty) {
        params.write('&health=${Uri.encodeQueryComponent(health)}');
      }
      if (region != null && region.isNotEmpty) {
        params.write('&region=${Uri.encodeQueryComponent(region)}');
      }
      final response = await _httpService.get('/farms/$params');
      if (response.statusCode >= 400) {
        throw Exception('Failed to load farms');
      }
      return LandListResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load farms: $e');
    }
  }

  Future<Land> getLandDetails(int landId) async {
    try {
      final response = await _httpService.get('/farms/$landId/');
      return Land.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load farm details: $e');
    }
  }

  Future<Map<String, dynamic>> getFarmDetailJson(int farmId) async {
    try {
      final response = await _httpService.get('/farms/$farmId/');
      if (response.statusCode == 200) {
        return json.decode(response.body) as Map<String, dynamic>;
      }
      throw Exception('Failed to load farm details');
    } catch (e) {
      throw Exception('Failed to load farm details: $e');
    }
  }

  Future<CropSplitListResponse> getCropSplits({
    required int farmId,
    int page = 1,
    int pageSize = 20,
    String? stage,
    bool? isActive,
  }) async {
    try {
      var query = '?page=$page&page_size=$pageSize&farm_id=$farmId';
      if (stage != null) {
        query += '&stage=$stage';
      }
      if (isActive != null) {
        query += '&is_active=${isActive ? 'true' : 'false'}';
      }
      final response = await _httpService.get('/crop-splits/$query');
      return CropSplitListResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load crop splits: $e');
    }
  }

  Future<CropSplitListResponse> getAllCropSplits({
    int page = 1,
    int pageSize = 100,
  }) async {
    try {
      final response = await _httpService.get(
        '/crop-splits/?page=$page&page_size=$pageSize',
      );
      return CropSplitListResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load all crop splits: $e');
    }
  }

  Future<FarmActivityListResponse> getActivities({
    required int farmId,
    int page = 1,
    int pageSize = 20,
    String? activityType,
  }) async {
    try {
      var query = '?page=$page&page_size=$pageSize&farm_id=$farmId';
      if (activityType != null) {
        query += '&activity_type=$activityType';
      }
      final response = await _httpService.get('/activities/$query');
      return FarmActivityListResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load activities: $e');
    }
  }

  Future<ConsumptionListResponse> getConsumption({
    required int farmId,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final query = '?page=$page&page_size=$pageSize&farm_id=$farmId';
      final response = await _httpService.get('/consumption$query');
      return ConsumptionListResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load consumption: $e');
    }
  }

  Future<List<ConsumptionUtility>> getConsumptionUtilities() async {
    try {
      final response = await _httpService.get(
        '/dropdowns/consumption-utilities/',
      );
      final List<dynamic> body = json.decode(response.body);
      return body.map((x) => ConsumptionUtility.fromJson(x)).toList();
    } catch (e) {
      throw Exception('Failed to load consumption utilities: $e');
    }
  }

  Future<LandListResponse> getFarms() async {
    try {
      final response = await _httpService.get('/farms/');
      return LandListResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load farms: $e');
    }
  }

  /// Form dropdown source: active farms only.
  Future<LandListResponse> getActiveFarms() async {
    try {
      final response = await _httpService.get('/dropdowns/active-farms/');
      final List<dynamic> data = json.decode(response.body) as List<dynamic>;
      return LandListResponse.fromJson({
        'count': data.length,
        'next': null,
        'previous': null,
        'results': data,
      });
    } catch (e) {
      throw Exception('Failed to load active farms: $e');
    }
  }

  Future<Map<String, dynamic>> createConsumption({
    required int farmId,
    required String activityType,
    required String assetName,
    required String quantityMetric,
    required String operatorName,
    String? notes,
    required double amount,
    int? cropSplitId,
    int? inventoryItemId,
  }) async {
    try {
      final body = <String, dynamic>{
        'farm': farmId,
        'activity_type': activityType,
        'asset_name': assetName,
        'quantity_metric': quantityMetric,
        'operator_name': operatorName,
        'amount': amount,
      };
      if (notes != null && notes.isNotEmpty) {
        body['notes'] = notes;
      }
      if (cropSplitId != null) {
        body['crop_split_id'] = cropSplitId;
      }
      if (inventoryItemId != null) {
        body['inventory_item'] = inventoryItemId;
      }
      final response = await _httpService.post('/consumption/', body);
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to create consumption: $e');
    }
  }

  Future<void> deleteConsumption(int consumptionId) async {
    try {
      await _httpService.delete('/consumption/$consumptionId/');
    } catch (e) {
      throw Exception('Failed to delete consumption: $e');
    }
  }

  Future<CrewTaskListResponse> getTasks({
    int farmId = 0,
    int? cropSplitId,
    int page = 1,
    int pageSize = 20,
    String? dateFrom,
    String? dateTo,
  }) async {
    try {
      var query = '?page=$page&page_size=$pageSize';
      if (farmId > 0) query += '&farm_id=$farmId';
      if (cropSplitId != null && cropSplitId > 0) {
        query += '&crop_split_id=$cropSplitId';
      }
      if (dateFrom != null && dateFrom.isNotEmpty) {
        query += '&date_from=$dateFrom';
      }
      if (dateTo != null && dateTo.isNotEmpty) {
        query += '&date_to=$dateTo';
      }
      final response = await _httpService.get('/tasks/$query');
      return CrewTaskListResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load tasks: $e');
    }
  }

  Future<CrewTask> getTaskDetails(int taskId) async {
    try {
      final response = await _httpService.get('/tasks/$taskId/');
      return CrewTask.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load task details: $e');
    }
  }

  Future<TransactionListResponse> getTransactions({
    required int farmId,
    int page = 1,
    int pageSize = 10,
  }) async {
    try {
      final query = '?page=$page&page_size=$pageSize&farm_id=$farmId';
      final response = await _httpService.get('/transactions/$query');
      return TransactionListResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load transactions: $e');
    }
  }

  Future<TransactionListResponse> getExpenses({
    int page = 1,
    int pageSize = 10,
    String? search,
    String? category,
    String? farmName,
    String? dateFilter,
    String? paymentMethod,
    String? dateFrom,
    String? dateTo,
    bool outstandingOnly = false,
    String? inventoryQuery,
  }) async {
    try {
      var query = '?page=$page&page_size=$pageSize';
      if (search != null && search.trim().isNotEmpty) {
        query += '&search=${Uri.encodeQueryComponent(search.trim())}';
      }
      if (category != null && category.isNotEmpty) {
        query += '&category=${Uri.encodeQueryComponent(category)}';
      }
      if (farmName != null && farmName.isNotEmpty) {
        query += '&farm_name=${Uri.encodeQueryComponent(farmName)}';
      }
      if (dateFilter != null && dateFilter.isNotEmpty) {
        query += '&date_filter=$dateFilter';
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
      if (inventoryQuery != null && inventoryQuery.trim().isNotEmpty) {
        query +=
            '&inventory_query=${Uri.encodeQueryComponent(inventoryQuery.trim())}';
      }
      final response = await _httpService.get('/expenses/$query');
      return TransactionListResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load expenses: $e');
    }
  }

  Future<List<ExpenseEditLog>> getExpenseEditHistory(int expenseId) async {
    try {
      final response = await _httpService.get(
        '/expenses/$expenseId/edit-history/',
      );
      final body = json.decode(response.body);
      if (body is! Map<String, dynamic>) {
        throw const FormatException('Invalid expense edit history response.');
      }
      return ExpenseEditHistoryResponse.fromJson(body).logs;
    } catch (e) {
      throw Exception('Failed to load expense edit history: $e');
    }
  }

  Future<Map<String, dynamic>> createTransaction({
    required int farmId,
    required String description,
    required String amount,
    required String category,
    int? vendor,
    String? balanceAmount,
    String? closeDate,
    String? paymentMethod,
    String? quantity,
    String? unit,
    bool addToInventory = false,
    int? cropSplitId,
    bool isRecurring = false,
    String? repeatCycle,
    String? reminderType,
    String? reminderCustomDate,
    File? documentFile,
    String? documentType,
  }) async {
    try {
      final body = <String, dynamic>{
        'farm_id': farmId,
        'description': description,
        'amount': double.tryParse(amount) ?? 0,
        'category': category,
        'category_color': '#f69c55',
        'tags': 'Outflow',
        'status': 'Cost',
        'close_date':
            closeDate ?? DateTime.now().toIso8601String().split('T')[0],
      };
      if (vendor != null && vendor > 0) body['vendor'] = vendor;
      if (balanceAmount != null && balanceAmount.isNotEmpty) {
        body['balance_amount'] = double.tryParse(balanceAmount) ?? 0;
      }
      if (paymentMethod != null && paymentMethod.isNotEmpty) {
        body['payment_method'] = paymentMethod;
      }
      if (quantity != null && quantity.isNotEmpty) body['quantity'] = quantity;
      if (unit != null && unit.isNotEmpty) body['unit'] = unit;
      if (addToInventory) body['add_to_inventory'] = 'true';
      if (cropSplitId != null) body['crop_split_id'] = cropSplitId;
      if (isRecurring) {
        body['repeat_cycle'] = repeatCycle ?? 'Monthly';
        body['reminder_type'] = reminderType ?? 'On Due Date';
      }
      if (reminderCustomDate != null && reminderCustomDate.isNotEmpty) {
        body['reminder_custom_date'] = reminderCustomDate;
      }
      if (documentType != null && documentType.isNotEmpty) {
        body['document_type'] = documentType;
      }

      if (documentFile != null) {
        final multipartFile = await http.MultipartFile.fromPath(
          'document_file',
          documentFile.path,
        );
        final response = await _httpService.postMultipart(
          '/expenses/',
          fields: body.map((k, v) => MapEntry(k, v?.toString() ?? '')),
          files: {'document_file': multipartFile},
        );
        return json.decode(response.body);
      }

      final response = await _httpService.post('/expenses/', body);
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to create expense: $e');
    }
  }

  Future<List<Vendor>> getVendors() async {
    try {
      final response = await _httpService.get('/vendors/');
      return VendorListResponse.fromJson(json.decode(response.body)).results;
    } catch (e) {
      throw Exception('Failed to load vendors: $e');
    }
  }

  Future<Map<String, dynamic>> createTask({
    required int farmId,
    required String title,
    required String description,
    required String priority,
    required String workTimeline,
    String status = 'Pending',
    int? associatedSplit,
    int? assignedWorker,
    List<int>? assignedWorkers,
    int? taskCategory,
    String? startDate,
    String? endDate,
    String? startTime,
    String? endTime,
    double? totalHours,
    double? actualHours,
    String recurrenceType = 'Single Day',
    List<String>? selectedDates,
    List<int>? selectedWeekdays,
  }) async {
    try {
      final body = <String, dynamic>{
        'title': title,
        'description': description,
        'priority': priority,
        'work_timeline': workTimeline,
        'status': status,
        'farm': farmId,
        'recurrence_type': recurrenceType,
      };
      if (associatedSplit != null) body['associated_split'] = associatedSplit;
      if (assignedWorker != null) body['assigned_worker'] = assignedWorker;
      if (assignedWorkers != null && assignedWorkers.isNotEmpty) {
        body['assigned_workers'] = assignedWorkers;
      }
      if (taskCategory != null) body['task_category'] = taskCategory;
      if (startDate != null && startDate.isNotEmpty) {
        body['start_date'] = startDate;
      }
      if (endDate != null && endDate.isNotEmpty) body['end_date'] = endDate;
      if (startTime != null && startTime.isNotEmpty) {
        body['start_time'] = startTime;
      }
      if (endTime != null && endTime.isNotEmpty) body['end_time'] = endTime;
      if (totalHours != null) body['total_hours'] = totalHours;
      if (actualHours != null) body['actual_hours'] = actualHours;
      if (selectedDates != null) body['selected_dates'] = selectedDates;
      if (selectedWeekdays != null) {
        body['selected_weekdays'] = selectedWeekdays;
      }
      final response = await _httpService.post('/tasks/', body);
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to create task: $e');
    }
  }

  Future<Map<String, dynamic>> updateTask({
    required int taskId,
    required Map<String, dynamic> data,
  }) async {
    try {
      final response = await _httpService.put('/tasks/$taskId/', data);
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to update task: $e');
    }
  }

  Future<void> updateTaskStatus({
    required int taskId,
    required String status,
  }) async {
    try {
      await _httpService.patch('/tasks/$taskId/', {'status': status});
    } catch (e) {
      throw Exception('Failed to update task: $e');
    }
  }

  Future<List<AppDropdownItem>> getStates() async {
    try {
      final response = await _httpService.get('/dropdowns/states/');
      final list = json.decode(response.body) as List<dynamic>;
      return list.map((x) => AppDropdownItem.fromJson(x)).toList();
    } catch (e) {
      throw Exception('Failed to load states: $e');
    }
  }

  Future<List<AppDropdownItem>> getDistricts(int stateId) async {
    try {
      final response = await _httpService.get(
        '/dropdowns/districts/?state_id=$stateId',
      );
      final list = json.decode(response.body) as List<dynamic>;
      return list.map((x) => AppDropdownItem.fromJson(x)).toList();
    } catch (e) {
      throw Exception('Failed to load districts: $e');
    }
  }

  Future<List<AppDropdownItem>> getTaluks(int districtId) async {
    try {
      final response = await _httpService.get(
        '/dropdowns/taluks/?district_id=$districtId',
      );
      final list = json.decode(response.body) as List<dynamic>;
      return list.map((x) => AppDropdownItem.fromJson(x)).toList();
    } catch (e) {
      throw Exception('Failed to load taluks: $e');
    }
  }

  Future<List<AppDropdownItem>> getCropTypeOptions() async {
    try {
      final response = await _httpService.get('/dropdowns/crops/');
      final list = json.decode(response.body) as List<dynamic>;
      return list
          .map((x) => AppDropdownItem(id: x['id'], name: x['name']))
          .toList();
    } catch (e) {
      throw Exception('Failed to load crop types: $e');
    }
  }

  Future<List<String>> getSoilTypes() async {
    try {
      final response = await _httpService.get('/dropdowns/soil-types/');
      final list = json.decode(response.body) as List<dynamic>;
      return list.map<String>((x) => x['name'] as String).toList();
    } catch (e) {
      throw Exception('Failed to load soil types: $e');
    }
  }

  Future<List<String>> getIrrigationTypes() async {
    try {
      final response = await _httpService.get('/dropdowns/irrigation-types/');
      final list = json.decode(response.body) as List<dynamic>;
      return list.map<String>((x) => x['name'] as String).toList();
    } catch (e) {
      throw Exception('Failed to load irrigation types: $e');
    }
  }

  Future<List<String>> getWaterSourceTypes() async {
    try {
      final response = await _httpService.get('/dropdowns/water-source-types/');
      final list = json.decode(response.body) as List<dynamic>;
      return list.map<String>((x) => x['name'] as String).toList();
    } catch (e) {
      throw Exception('Failed to load water source types: $e');
    }
  }

  Future<List<String>> getElectricityTypes() async {
    try {
      final response = await _httpService.get('/dropdowns/electricity-types/');
      final list = json.decode(response.body) as List<dynamic>;
      return list.map<String>((x) => x['name'] as String).toList();
    } catch (e) {
      throw Exception('Failed to load electricity types: $e');
    }
  }

  Future<List<String>> getFarmingTypes() async {
    try {
      final response = await _httpService.get('/dropdowns/farming-types/');
      final list = json.decode(response.body) as List<dynamic>;
      return list.map<String>((x) => x['name'] as String).toList();
    } catch (e) {
      throw Exception('Failed to load farming types: $e');
    }
  }

  Future<List<String>> getFencingTypes() async {
    try {
      final response = await _httpService.get('/dropdowns/fencing-types/');
      final list = json.decode(response.body) as List<dynamic>;
      return list.map<String>((x) => x['name'] as String).toList();
    } catch (e) {
      throw Exception('Failed to load fencing types: $e');
    }
  }

  Future<List<String>> getMaintenanceSchedules() async {
    try {
      final response = await _httpService.get(
        '/dropdowns/maintenance-schedules/',
      );
      final list = json.decode(response.body) as List<dynamic>;
      return list.map<String>((x) => x['name'] as String).toList();
    } catch (e) {
      throw Exception('Failed to load maintenance schedules: $e');
    }
  }

  Future<List<String>> getDocumentTypes() async {
    try {
      final response = await _httpService.get('/dropdowns/document-types/');
      final list = json.decode(response.body) as List<dynamic>;
      return list.map<String>((x) => x['name'] as String).toList();
    } catch (e) {
      throw Exception('Failed to load document types: $e');
    }
  }

  Future<List<AppDropdownItem>> getCropCategoryOptions() async {
    try {
      final response = await _httpService.get('/dropdowns/crop-categories/');
      final list = json.decode(response.body) as List<dynamic>;
      return list
          .map((x) => AppDropdownItem(id: x['id'], name: x['name']))
          .toList();
    } catch (e) {
      throw Exception('Failed to load crop categories: $e');
    }
  }

  Future<List<AppDropdownItem>> getCropPatternOptions() async {
    try {
      final response = await _httpService.get('/dropdowns/crop-patterns/');
      final list = json.decode(response.body) as List<dynamic>;
      return list
          .map((x) => AppDropdownItem(id: x['id'], name: x['name']))
          .toList();
    } catch (e) {
      throw Exception('Failed to load crop patterns: $e');
    }
  }

  Future<List<AppDropdownItem>> getCropVarietyOptions() async {
    try {
      final response = await _httpService.get('/dropdowns/crop-varieties/');
      final list = json.decode(response.body) as List<dynamic>;
      return list
          .map((x) => AppDropdownItem(id: x['id'], name: x['name']))
          .toList();
    } catch (e) {
      throw Exception('Failed to load crop varieties: $e');
    }
  }

  Future<List<AppDropdownItem>> getCropQualityOptions() async {
    try {
      final response = await _httpService.get('/dropdowns/crop-qualities/');
      final list = json.decode(response.body) as List<dynamic>;
      return list
          .map((x) => AppDropdownItem(id: x['id'], name: x['name']))
          .toList();
    } catch (e) {
      throw Exception('Failed to load crop qualities: $e');
    }
  }

  Future<List<AppDropdownItem>> getYieldUnitOptions() async {
    try {
      final response = await _httpService.get('/dropdowns/yield-units/');
      final list = json.decode(response.body) as List<dynamic>;
      return list
          .map((x) => AppDropdownItem(id: x['id'], name: x['name']))
          .toList();
    } catch (e) {
      throw Exception('Failed to load yield units: $e');
    }
  }

  Future<List<AppDropdownItem>> getSupervisors() async {
    try {
      final response = await _httpService.get('/users/?role=Manager');
      final jsonData = json.decode(response.body);
      final List<dynamic> list = jsonData is List
          ? jsonData
          : jsonData['results'];
      return list.map((item) => AppDropdownItem.fromJson(item)).toList();
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<List<AppDropdownItem>> getFarmManagers() async {
    try {
      final response = await _httpService.get(
        '/users/?managers_only=1&page_size=100',
      );
      final jsonData = json.decode(response.body);
      final List<dynamic> list = jsonData is List
          ? jsonData
          : (jsonData['results'] as List<dynamic>? ?? []);
      const inactiveStatuses = {
        '1',
        'inactive',
        'suspended',
        'suspended locked',
        'locked',
      };
      return list
          .where((item) {
            if (item is! Map) return false;
            final status =
                item['status']?.toString().trim().toLowerCase() ?? '';
            if (inactiveStatuses.contains(status)) return false;
            final isRoleManager = item['is_role_manager'] == true;
            final role = item['role']?.toString().toLowerCase() ?? '';
            return isRoleManager || role == 'manager';
          })
          .map(
            (item) => AppDropdownItem(
              id: (item['id'] as num?)?.toInt() ?? 0,
              name: item['name']?.toString() ?? '',
            ),
          )
          .where((item) => item.id > 0 && item.name.isNotEmpty)
          .toList();
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<Map<String, dynamic>> quickAddCrop(String cropName) async {
    try {
      final response = await _httpService.post('/dropdowns/quick-add-crop/', {
        'crop_name': cropName,
      });
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to quick add crop: $e');
    }
  }

  Future<Map<String, dynamic>> quickAddSoilType(String name) async {
    try {
      final response = await _httpService.post(
        '/dropdowns/quick-add-soil-type/',
        {'soil_name': name},
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to quick add soil type: $e');
    }
  }

  Future<Map<String, dynamic>> quickAddIrrigationType(String name) async {
    try {
      final response = await _httpService.post(
        '/dropdowns/quick-add-irrigation-type/',
        {'irrigation_name': name},
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to quick add irrigation type: $e');
    }
  }

  Future<Map<String, dynamic>> quickAddWaterSource(String name) async {
    try {
      final response = await _httpService.post(
        '/dropdowns/quick-add-water-source/',
        {'name': name},
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to quick add water source: $e');
    }
  }

  Future<Map<String, dynamic>> quickAddElectricityType(String name) async {
    try {
      final response = await _httpService.post(
        '/dropdowns/quick-add-electricity-type/',
        {'name': name},
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to quick add electricity type: $e');
    }
  }

  Future<Map<String, dynamic>> quickAddFarmingType(String name) async {
    try {
      final response = await _httpService.post(
        '/dropdowns/quick-add-farming-type/',
        {'name': name},
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to quick add farming type: $e');
    }
  }

  Future<Map<String, dynamic>> quickAddFencingType(String name) async {
    try {
      final response = await _httpService.post(
        '/dropdowns/quick-add-fencing-type/',
        {'name': name},
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to quick add fencing type: $e');
    }
  }

  Future<Map<String, dynamic>> quickAddMaintenanceSchedule(String name) async {
    try {
      final response = await _httpService.post(
        '/dropdowns/quick-add-maintenance-schedule/',
        {'name': name},
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to quick add maintenance schedule: $e');
    }
  }

  Future<Map<String, dynamic>> quickAddDocumentType(String name) async {
    try {
      final response = await _httpService.post(
        '/dropdowns/quick-add-document-type/',
        {'name': name},
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to quick add document type: $e');
    }
  }

  Future<Map<String, dynamic>> quickAddCropCategory(String name) async {
    try {
      final response = await _httpService.post(
        '/dropdowns/quick-add-crop-category/',
        {'name': name},
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to quick add crop category: $e');
    }
  }

  Future<Map<String, dynamic>> quickAddCropPattern(String name) async {
    try {
      final response = await _httpService.post(
        '/dropdowns/quick-add-crop-pattern/',
        {'name': name},
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to quick add crop pattern: $e');
    }
  }

  Future<Map<String, dynamic>> quickAddCropVariety(String name) async {
    try {
      final response = await _httpService.post(
        '/dropdowns/quick-add-crop-variety/',
        {'name': name},
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to quick add crop variety: $e');
    }
  }

  Future<Map<String, dynamic>> quickAddCropQuality(String name) async {
    try {
      final response = await _httpService.post(
        '/dropdowns/quick-add-crop-quality/',
        {'name': name},
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to quick add crop quality: $e');
    }
  }

  Future<String?> uploadFarmDocument(File file) async {
    try {
      final multipartFile = await http.MultipartFile.fromPath(
        'farm_documents',
        file.path,
      );
      final response = await _httpService.postMultipart(
        '/farms/upload-document/',
        fields: {},
        files: {'farm_documents': multipartFile},
      );
      final data = json.decode(response.body);
      return data['file_url'] as String?;
    } catch (e) {
      throw Exception('Failed to upload document: $e');
    }
  }

  Future<Map<String, dynamic>> createFarm({
    required String landName,
    required String totalArea,
    String? latitude,
    String? longitude,
    String? pincode,
    String? soilPh,
    String? healthIndicator,
    int? cropType,
    List<int>? cropIds,
    int? state,
    int? district,
    int? taluk,
    String? door,
    String? street,
    String? address,
    String? soilType,
    String? irrigationType,
    String? notes,
    String? farmingType,
    String? organicRegistrationNumber,
    String? fencingType,
    String? fencingMaintenanceSchedule,
    String? fencingDetails,
    List<Map<String, dynamic>>? waterSources,
    List<Map<String, dynamic>>? electricityDetails,
    List<Map<String, dynamic>>? farmDocuments,
    List<dynamic>? geoMarks,
    List<int>? managerIds,
  }) async {
    try {
      final body = <String, dynamic>{
        'land_name': landName,
        'total_area': totalArea,
      };
      if (latitude != null && latitude.isNotEmpty) body['latitude'] = latitude;
      if (longitude != null && longitude.isNotEmpty) {
        body['longitude'] = longitude;
      }
      if (geoMarks != null) body['geo_marks'] = geoMarks;
      if (pincode != null && pincode.isNotEmpty) body['pincode'] = pincode;
      if (soilPh != null && soilPh.isNotEmpty) body['soil_ph'] = soilPh;
      if (healthIndicator != null && healthIndicator.isNotEmpty) {
        body['health_indicator'] = healthIndicator;
      }
      if (cropType != null) body['crop_type'] = cropType;
      if (cropIds != null) body['crops'] = cropIds;
      if (state != null) body['state'] = state;
      if (district != null) body['district'] = district;
      if (taluk != null) body['taluk'] = taluk;
      if (door != null && door.isNotEmpty) body['door'] = door;
      if (street != null && street.isNotEmpty) body['street'] = street;
      if (address != null && address.isNotEmpty) body['address'] = address;
      if (soilType != null && soilType.isNotEmpty) body['soil_type'] = soilType;
      if (irrigationType != null && irrigationType.isNotEmpty) {
        body['irrigation_type'] = irrigationType;
      }
      if (notes != null && notes.isNotEmpty) body['notes'] = notes;
      if (farmingType != null && farmingType.isNotEmpty) {
        body['farming_type'] = farmingType;
      }
      if (organicRegistrationNumber != null &&
          organicRegistrationNumber.isNotEmpty) {
        body['organic_registration_number'] = organicRegistrationNumber;
      }
      if (fencingType != null && fencingType.isNotEmpty) {
        body['fencing_type'] = fencingType;
      }
      if (fencingMaintenanceSchedule != null &&
          fencingMaintenanceSchedule.isNotEmpty) {
        body['fencing_maintenance_schedule'] = fencingMaintenanceSchedule;
      }
      if (fencingDetails != null && fencingDetails.isNotEmpty) {
        body['fencing_details'] = fencingDetails;
      }
      if (waterSources != null && waterSources.isNotEmpty) {
        body['water_sources'] = waterSources;
      }
      if (electricityDetails != null && electricityDetails.isNotEmpty) {
        body['electricity_details'] = electricityDetails;
      }
      if (farmDocuments != null && farmDocuments.isNotEmpty) {
        body['farm_documents'] = farmDocuments;
      }
      if (managerIds != null) body['managers'] = managerIds;
      final response = await _httpService.post('/farms/', body);
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to create farm: $e');
    }
  }

  Future<Map<String, dynamic>> updateFarm({
    required int farmId,
    required String landName,
    required String totalArea,
    String? latitude,
    String? longitude,
    String? pincode,
    String? soilPh,
    String? healthIndicator,
    int? cropType,
    List<int>? cropIds,
    int? state,
    int? district,
    int? taluk,
    String? door,
    String? street,
    String? address,
    String? soilType,
    String? irrigationType,
    String? notes,
    String? farmingType,
    String? organicRegistrationNumber,
    String? fencingType,
    String? fencingMaintenanceSchedule,
    String? fencingDetails,
    List<Map<String, dynamic>>? waterSources,
    List<Map<String, dynamic>>? electricityDetails,
    List<Map<String, dynamic>>? farmDocuments,
    List<dynamic>? geoMarks,
    List<int>? managerIds,
  }) async {
    try {
      final body = <String, dynamic>{
        'land_name': landName,
        'total_area': totalArea,
        'latitude': latitude ?? '',
        'longitude': longitude ?? '',
        'pincode': pincode ?? '',
        'soil_ph': soilPh ?? '',
        'health_indicator': healthIndicator ?? 'Good',
        'crop_type': cropType,
        'crops': cropIds ?? [],
        'state': state,
        'district': district,
        'taluk': taluk,
        'door': door ?? '',
        'street': street ?? '',
        'address': address ?? '',
        'soil_type': soilType ?? '',
        'irrigation_type': irrigationType ?? '',
        'notes': notes ?? '',
        'farming_type': farmingType ?? '',
        'organic_registration_number': organicRegistrationNumber ?? '',
        'fencing_type': fencingType ?? '',
        'fencing_maintenance_schedule': fencingMaintenanceSchedule ?? '',
        'fencing_details': fencingDetails ?? '',
        'water_sources': waterSources ?? [],
        'electricity_details': electricityDetails ?? [],
        'farm_documents': farmDocuments ?? [],
        'managers': managerIds ?? [],
      };
      if (geoMarks != null) body['geo_marks'] = geoMarks;
      final response = await _httpService.patch('/farms/$farmId/', body);
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to update farm: $e');
    }
  }

  /// Converts a DRF error payload into a short, user-readable message.
  /// e.g. {"acreage": ["This field is required."]} -> "Acreage: This field is required."
  String _formatApiErrors(dynamic body, {required String fallback}) {
    if (body is Map) {
      if (body['detail'] != null) return body['detail'].toString();
      final lines = body.entries.map((e) {
        final field = _prettyFieldLabel(e.key.toString());
        final value = e.value;
        if (value is List) {
          return '$field: ${value.map((v) => v.toString()).join(', ')}';
        }
        return '$field: $value';
      }).toList();
      if (lines.isNotEmpty) return lines.join('\n');
    }
    if (body is String && body.trim().isNotEmpty) return body;
    return fallback;
  }

  String _prettyFieldLabel(String key) {
    const labels = {
      'acreage': 'Acreage',
      'crop': 'Crop',
      'farm': 'Farm',
      'crop_latitude': 'Sector latitude',
      'crop_longitude': 'Sector longitude',
      'crop_category': 'Crop category',
      'crop_pattern': 'Crop pattern',
      'crop_variety': 'Crop variety',
      'harvest_type': 'Harvest type',
      'total_flushes': 'Total flushes',
      'start_date': 'Sowing date',
      'growth_duration': 'Growth duration',
      'cultivation_method': 'Cultivation method',
      'supervisor': 'Supervisor',
      'row_count': 'Row count',
      'plant_count': 'Plant count',
      'duration_min': 'Min duration',
      'duration_max': 'Max duration',
      'expected_yield': 'Expected yield',
      'expected_yield_unit': 'Yield unit',
      'seed_details': 'Seed details',
      'plant_spacing': 'Plant spacing',
      'crop_notes': 'Notes',
      'geo_marks': 'Crop boundary',
      'non_field_errors': 'Error',
      'detail': 'Message',
    };
    return labels[key] ?? key.replaceAll('_', ' ');
  }

  Future<Map<String, dynamic>> createCropSplit({
    required int farmId,
    required String acreage,
    required int growthDuration,
    String? cultivationMethod,
    String? stage,
    int? cropId,
    int? supervisorId,
    List<int>? supervisorIds,
    bool autoGenerateTasks = false,
    bool hasAdvancedDetails = false,
    String? cropCategory,
    String? cropPattern,
    String? cropVariety,
    String? cropQuality,
    String? harvestType,
    int? totalFlushes,
    String? sowingDate,
    int? rowCount,
    int? plantCount,
    int? durationMin,
    int? durationMax,
    String? expectedYield,
    String? expectedYieldUnit,
    String? seedDetails,
    String? plantSpacing,
    String? cropNotes,
    String? cropLatitude,
    String? cropLongitude,
    List<dynamic>? geoMarks,
  }) async {
    try {
      final body = <String, dynamic>{
        'acreage': acreage,
        'growth_duration': growthDuration,
        'farm': farmId,
        'auto_generate_tasks': autoGenerateTasks,
        'has_advanced_details': hasAdvancedDetails,
      };
      if (cultivationMethod != null && cultivationMethod.isNotEmpty) {
        body['cultivation_method'] = cultivationMethod;
      }
      if (stage != null && stage.isNotEmpty) {
        body['stage'] = stage;
      }
      if (cropId != null) {
        body['crop'] = cropId;
      }
      if (supervisorId != null) {
        body['supervisor'] = supervisorId;
      }
      if (supervisorIds != null) {
        body['supervisors'] = supervisorIds;
      }
      if (cropCategory != null && cropCategory.isNotEmpty) {
        body['crop_category'] = cropCategory;
      }
      if (cropPattern != null && cropPattern.isNotEmpty) {
        body['crop_pattern'] = cropPattern;
      }
      if (cropVariety != null && cropVariety.isNotEmpty) {
        body['crop_variety'] = cropVariety;
      }
      if (cropQuality != null && cropQuality.isNotEmpty) {
        body['crop_quality'] = cropQuality;
      }
      if (harvestType != null && harvestType.isNotEmpty) {
        body['harvest_type'] = harvestType;
      }
      if (totalFlushes != null) {
        body['total_flushes'] = totalFlushes;
      }
      if (sowingDate != null && sowingDate.isNotEmpty) {
        body['start_date'] = sowingDate;
      }
      if (rowCount != null) {
        body['row_count'] = rowCount;
      }
      if (plantCount != null) {
        body['plant_count'] = plantCount;
      }
      if (durationMin != null) {
        body['duration_min'] = durationMin;
      }
      if (durationMax != null) {
        body['duration_max'] = durationMax;
      }
      if (expectedYield != null && expectedYield.isNotEmpty) {
        body['expected_yield'] = expectedYield;
      }
      if (expectedYieldUnit != null && expectedYieldUnit.isNotEmpty) {
        body['expected_yield_unit'] = expectedYieldUnit;
      }
      if (seedDetails != null && seedDetails.isNotEmpty) {
        body['seed_details'] = seedDetails;
      }
      if (plantSpacing != null && plantSpacing.isNotEmpty) {
        body['plant_spacing'] = plantSpacing;
      }
      if (cropNotes != null && cropNotes.isNotEmpty) {
        body['crop_notes'] = cropNotes;
      }
      if (cropLatitude != null && cropLatitude.isNotEmpty) {
        body['crop_latitude'] = cropLatitude;
      }
      if (cropLongitude != null && cropLongitude.isNotEmpty) {
        body['crop_longitude'] = cropLongitude;
      }
      if (geoMarks != null) body['geo_marks'] = geoMarks;
      final response = await _httpService.post('/crop-splits/', body);
      final resBody = json.decode(response.body);
      if (response.statusCode >= 400) {
        throw Exception(
          _formatApiErrors(resBody, fallback: 'Failed to create crop split'),
        );
      }
      return resBody;
    } catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      if (msg.startsWith('Failed to create crop split') || msg.contains('\n')) {
        rethrow;
      }
      throw Exception('Failed to create crop split: $msg');
    }
  }

  Future<Map<String, dynamic>> updateCropSplit({
    required int splitId,
    required String acreage,
    required int growthDuration,
    String? cultivationMethod,
    int? cropId,
    int? supervisorId,
    List<int>? supervisorIds,
    bool hasAdvancedDetails = false,
    String? cropCategory,
    String? cropPattern,
    String? cropVariety,
    String? cropQuality,
    String? harvestType,
    int? totalFlushes,
    String? sowingDate,
    int? rowCount,
    int? plantCount,
    int? durationMin,
    int? durationMax,
    String? expectedYield,
    String? expectedYieldUnit,
    String? seedDetails,
    String? plantSpacing,
    String? cropNotes,
    String? cropLatitude,
    String? cropLongitude,
    List<dynamic>? geoMarks,
  }) async {
    try {
      final body = <String, dynamic>{
        'acreage': acreage,
        'growth_duration': growthDuration,
        'has_advanced_details': hasAdvancedDetails,
      };
      if (cultivationMethod != null && cultivationMethod.isNotEmpty) {
        body['cultivation_method'] = cultivationMethod;
      }
      if (cropId != null) {
        body['crop'] = cropId;
      }
      if (supervisorId != null) {
        body['supervisor'] = supervisorId;
      }
      if (supervisorIds != null) {
        body['supervisors'] = supervisorIds;
      }
      if (cropCategory != null && cropCategory.isNotEmpty) {
        body['crop_category'] = cropCategory;
      }
      if (cropPattern != null && cropPattern.isNotEmpty) {
        body['crop_pattern'] = cropPattern;
      }
      if (cropVariety != null && cropVariety.isNotEmpty) {
        body['crop_variety'] = cropVariety;
      }
      if (cropQuality != null && cropQuality.isNotEmpty) {
        body['crop_quality'] = cropQuality;
      }
      if (harvestType != null && harvestType.isNotEmpty) {
        body['harvest_type'] = harvestType;
      }
      if (totalFlushes != null) {
        body['total_flushes'] = totalFlushes;
      }
      if (sowingDate != null && sowingDate.isNotEmpty) {
        body['start_date'] = sowingDate;
      }
      if (rowCount != null) {
        body['row_count'] = rowCount;
      }
      if (plantCount != null) {
        body['plant_count'] = plantCount;
      }
      if (durationMin != null) {
        body['duration_min'] = durationMin;
      }
      if (durationMax != null) {
        body['duration_max'] = durationMax;
      }
      if (expectedYield != null && expectedYield.isNotEmpty) {
        body['expected_yield'] = expectedYield;
      }
      if (expectedYieldUnit != null && expectedYieldUnit.isNotEmpty) {
        body['expected_yield_unit'] = expectedYieldUnit;
      }
      if (seedDetails != null && seedDetails.isNotEmpty) {
        body['seed_details'] = seedDetails;
      }
      if (plantSpacing != null && plantSpacing.isNotEmpty) {
        body['plant_spacing'] = plantSpacing;
      }
      if (cropNotes != null && cropNotes.isNotEmpty) {
        body['crop_notes'] = cropNotes;
      }
      if (cropLatitude != null && cropLatitude.isNotEmpty) {
        body['crop_latitude'] = cropLatitude;
      }
      if (cropLongitude != null && cropLongitude.isNotEmpty) {
        body['crop_longitude'] = cropLongitude;
      }
      if (geoMarks != null) body['geo_marks'] = geoMarks;
      final response = await _httpService.patch('/crop-splits/$splitId/', body);
      final resBody = json.decode(response.body);
      if (response.statusCode >= 400) {
        throw Exception(
          _formatApiErrors(resBody, fallback: 'Failed to update crop split'),
        );
      }
      return resBody;
    } catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      if (msg.startsWith('Failed to update crop split') || msg.contains('\n')) {
        rethrow;
      }
      throw Exception('Failed to update crop split: $msg');
    }
  }

  Future<Map<String, dynamic>> daleteLandDetails(
    int landId, {
    bool setInactive = false,
    bool setActive = false,
  }) async {
    try {
      final response = await _httpService.post('/deactivate_my_land/', {
        "id": landId,
        if (setInactive) "action": "set_inactive",
        if (setActive) "action": "set_active",
      });
      final body = json.decode(response.body);
      return body as Map<String, dynamic>;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteTask(int taskId) async {
    try {
      await _httpService.post('/deactivate-my-schedule/', {'id': taskId});
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<List<AppDropdownItem>> getTaskCategories() async {
    try {
      final response = await _httpService.get('/dropdowns/task-categories/');
      final List data = json.decode(response.body);
      return data
          .map((e) => AppDropdownItem(id: e['id'], name: e['name']))
          .toList();
    } catch (e) {
      throw Exception('Failed to load task categories: $e');
    }
  }

  Future<List<AppDropdownItem>> getTaskPriorities() async {
    try {
      final response = await _httpService.get('/dropdowns/task-priorities/');
      final List data = json.decode(response.body);
      return data
          .map((e) => AppDropdownItem(id: e['id'], name: e['name']))
          .toList();
    } catch (e) {
      throw Exception('Failed to load task priorities: $e');
    }
  }

  Future<Map<String, dynamic>> quickAddTaskCategory(
    String name, {
    String? description,
  }) async {
    try {
      final body = <String, dynamic>{'name': name};
      if (description != null && description.isNotEmpty) {
        body['description'] = description;
      }
      final response = await _httpService.post(
        '/dropdowns/quick-add-task-category/',
        body,
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to quick add task category: $e');
    }
  }

  Future<Map<String, dynamic>> quickAddTaskPriority(
    String name, {
    String? description,
  }) async {
    try {
      final body = <String, dynamic>{'name': name};
      if (description != null && description.isNotEmpty) {
        body['description'] = description;
      }
      final response = await _httpService.post(
        '/dropdowns/quick-add-task-priority/',
        body,
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to quick add task priority: $e');
    }
  }

  Future<void> deleteCrop(int taskId) async {
    try {
      await _httpService.post('/delete_crop/', {'id': taskId});
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<void> deleteCropSplit(int splitId) async {
    try {
      final response = await _httpService.delete('/crop-splits/$splitId/');
      if (response.statusCode >= 400) {
        final body = json.decode(response.body);
        throw Exception(
          _formatApiErrors(body, fallback: 'Failed to delete crop'),
        );
      }
    } catch (_) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getCropProfile(int splitId) async {
    try {
      final response = await _httpService.get('/crop-splits/$splitId/profile/');
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to load crop profile: $e');
    }
  }

  Future<CropSplitModel> getCropSplitDetails(int splitId) async {
    try {
      final response = await _httpService.get('/crop-splits/$splitId/');
      return CropSplitModel.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load crop split details: $e');
    }
  }

  Future<void> updateCropDetails(Map<String, dynamic> data) async {
    try {
      await _httpService.post('/edit_my_land/', data);
    } catch (e) {
      throw Exception('Failed to update crop details: $e');
    }
  }

  Future<GuidelineCategoryListResponse> getGuidelineCategories() async {
    try {
      final response = await _httpService.get('/guideline-categories/');
      return GuidelineCategoryListResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load categories: $e');
    }
  }

  Future<GuidelineListResponse> getGuidelines({
    int? categoryId,
    int page = 1,
    int pageSize = 10,
  }) async {
    try {
      var query = '?page=$page&page_size=$pageSize';
      if (categoryId != null) {
        query += '&category_id=$categoryId';
      }
      final response = await _httpService.get('/guidelines/$query');
      return GuidelineListResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load guidelines: $e');
    }
  }

  Future<Guideline> getGuidelineDetail(int id) async {
    try {
      final response = await _httpService.get('/guidelines/$id/');
      return Guideline.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load guideline: $e');
    }
  }

  Future<AgriLocationListResponse> getLocations({
    int page = 1,
    int pageSize = 10,
    String? serviceClass,
    String? search,
  }) async {
    try {
      var query = '?page=$page&page_size=$pageSize';
      if (serviceClass != null && serviceClass.isNotEmpty) {
        query += '&service_class=${Uri.encodeQueryComponent(serviceClass)}';
      }
      if (search != null && search.trim().isNotEmpty) {
        query += '&search=${Uri.encodeQueryComponent(search.trim())}';
      }
      final response = await _httpService.get('/locations/$query');
      return AgriLocationListResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load locations: $e');
    }
  }

  Future<AgriLocation> createLocation(Map<String, dynamic> data) async {
    try {
      final response = await _httpService.post('/locations/', data);
      return AgriLocation.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to add location: $e');
    }
  }

  Future<LabourListResponse> getLabours({
    int page = 1,
    int pageSize = 10,
    String? status,
    String? workforceClass,
    String? search,
  }) async {
    try {
      var query = '?page=$page&page_size=$pageSize';
      if (status != null && status.isNotEmpty) query += '&status=$status';
      if (workforceClass != null && workforceClass.isNotEmpty) {
        query += '&workforce_class=$workforceClass';
      }
      if (search != null && search.isNotEmpty) query += '&search=$search';
      final response = await _httpService.get('/labour/$query');
      return LabourListResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load labour: $e');
    }
  }

  Future<Labour> createLabour(Map<String, dynamic> data) async {
    try {
      final response = await _httpService.post('/labour/', data);
      return Labour.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to add worker: $e');
    }
  }

  Future<Labour> updateLabour(int id, Map<String, dynamic> data) async {
    try {
      final response = await _httpService.patch('/labour/$id/', data);
      return Labour.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to update worker: $e');
    }
  }

  Future<void> deleteLabour(int id) async {
    try {
      await _httpService.delete('/labour/$id/');
    } catch (e) {
      throw Exception('Failed to delete worker: $e');
    }
  }

  Future<DepotListResponse> getDepots({int page = 1, int pageSize = 10}) async {
    try {
      final query = '?page=$page&page_size=$pageSize';
      final response = await _httpService.get('/depots/$query');
      return DepotListResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load depots: $e');
    }
  }

  Future<MarketPriceIndexListResponse> getMarketPrices({
    int page = 1,
    int pageSize = 50,
  }) async {
    try {
      final query = '?page=$page&page_size=$pageSize';
      final response = await _httpService.get('/market-prices/$query');
      return MarketPriceIndexListResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load market prices: $e');
    }
  }

  Future<DailyPriceHistoryListResponse> getDailyPriceHistory({
    int page = 1,
    int pageSize = 50,
    int? cropId,
    int? depotId,
    String? fromDate,
    String? toDate,
  }) async {
    try {
      var query = '?page=$page&page_size=$pageSize';
      if (cropId != null) query += '&crop_id=$cropId';
      if (depotId != null) query += '&depot_id=$depotId';
      if (fromDate != null && fromDate.isNotEmpty) {
        query += '&from_date=$fromDate';
      }
      if (toDate != null && toDate.isNotEmpty) query += '&to_date=$toDate';
      final response = await _httpService.get('/daily-price-history/$query');
      return DailyPriceHistoryListResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load price history: $e');
    }
  }

  Future<EquipmentListResponse> getEquipment({
    int page = 1,
    int pageSize = 10,
  }) async {
    try {
      final query = '?page=$page&page_size=$pageSize';
      final response = await _httpService.get('/equipment/$query');
      return EquipmentListResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load equipment: $e');
    }
  }

  Future<CropSplitListResponse> getPendingSells({
    int page = 1,
    int pageSize = 20,
    int? farmId,
  }) async {
    try {
      var query = '?page=$page&page_size=$pageSize';
      if (farmId != null) {
        query += '&farm_id=$farmId';
      }
      final response = await _httpService.get(
        '/crop-splits/pending_sells/$query',
      );
      return CropSplitListResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load pending sells: $e');
    }
  }

  Future<void> updateCropSplitStage({
    required int splitId,
    required String stage,
  }) async {
    try {
      await _httpService.post('/crop-splits/$splitId/advance/', {
        'stage': stage,
      });
    } catch (e) {
      throw Exception('Failed to update crop split stage: $e');
    }
  }

  Future<Map<String, dynamic>> toggleCropStatus({
    required int splitId,
    required bool activate,
    bool confirmInactive = false,
  }) async {
    try {
      final response = await _httpService
          .post('/crop-splits/$splitId/advance/', {
            'action': activate ? 'set_active' : 'set_inactive',
            if (confirmInactive) 'confirm_inactive': 'true',
          });
      return json.decode(response.body) as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Failed to update crop status: $e');
    }
  }

  Future<Map<String, dynamic>> finalizeHarvest({
    required int splitId,
    required Map<String, dynamic> data,
  }) async {
    try {
      final response = await _httpService.post(
        '/crop-splits/$splitId/finalize_harvest/',
        data,
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to finalize harvest: $e');
    }
  }

  Future<Map<String, dynamic>> sellCropSplit({
    required int splitId,
    required Map<String, dynamic> data,
  }) async {
    try {
      final response = await _httpService.post(
        '/crop-splits/$splitId/sell/',
        data,
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to complete sale: $e');
    }
  }

  Future<Map<String, dynamic>> recordBatchSale({
    required int splitId,
    int? batchIndex,
    required String soldTo,
    required double quantitySold,
    required double soldAtPrice,
    required double soldTotal,
    required String paymentMethod,
    required String paymentStatus,
    required double amountPaid,
    String directCustomerName = '',
    String directCustomerPhone = '',
    String quality = 'Grade 1',
    String unit = 'MT',
  }) async {
    try {
      final response = await _httpService.post('/crop-splits/$splitId/sell/', {
        'yield_tons': quantitySold.toString(),
        'price_per_mt': soldAtPrice.toString(),
        'total_sale_value': soldTotal.toString(),
        'customer_name': soldTo,
        if (directCustomerName.isNotEmpty)
          'direct_customer_name': directCustomerName,
        if (directCustomerPhone.isNotEmpty)
          'direct_customer_phone': directCustomerPhone,
        'paid_amount': amountPaid.toString(),
        if (batchIndex != null) 'batch_index': batchIndex,
        'unit': unit,
        'quality': quality,
        'payment_method': paymentMethod,
        'payment_status': paymentStatus,
      });
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to record sale: $e');
    }
  }

  Future<List<CropHistoryEntry>> getCropHistory(int splitId) async {
    try {
      final response = await _httpService.get('/crop-splits/$splitId/history/');
      final data = json.decode(response.body);
      return (data['results'] as List<dynamic>?)
              ?.map((e) => CropHistoryEntry.fromJson(e))
              .toList() ??
          [];
    } catch (e) {
      throw Exception('Failed to load crop history: $e');
    }
  }

  Future<BlueprintListResponse> getBlueprints({
    int page = 1,
    int pageSize = 10,
  }) async {
    try {
      final query = '?page=$page&page_size=$pageSize';
      final response = await _httpService.get('/blueprints/$query');
      return BlueprintListResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load blueprints: $e');
    }
  }

  Future<Map<String, dynamic>> createActivity({
    required int farmId,
    required String activityType,
    required String assetName,
    required String quantityMetric,
    required String operatorName,
    String? notes,
  }) async {
    try {
      final body = <String, dynamic>{
        'farm': farmId,
        'activity_type': activityType,
        'asset_name': assetName,
        'quantity_metric': quantityMetric,
        'operator_name': operatorName,
      };
      if (notes != null && notes.isNotEmpty) {
        body['notes'] = notes;
      }
      final response = await _httpService.post('/activities/', body);
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to create activity: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getUsers() async {
    try {
      final response = await _httpService.get('/users/');
      final Map<String, dynamic> body = json.decode(response.body);
      final List<dynamic> results = body['results'] ?? [];
      return results.cast<Map<String, dynamic>>();
    } catch (e) {
      throw Exception('Failed to load users: $e');
    }
  }

  Future<CustomerListResponse> getCustomers({
    int page = 1,
    int pageSize = 10,
    String? search,
    String? status,
  }) async {
    try {
      var query = '?page=$page&page_size=$pageSize';
      if (search != null && search.isNotEmpty) {
        query += '&search=$search';
      }

      if (status != null && status.isNotEmpty) {
        query += '&status=$status';
      }
      final response = await _httpService.get('/customers/$query');
      return CustomerListResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load customers: $e');
    }
  }

  Future<Customer> createCustomerQuick({
    required String name,
    String? companyName,
    String? contactNumber,
  }) async {
    try {
      final response = await _httpService.post('/customers/', {
        'name': name,
        'company_name': companyName ?? '',
        'contact_number': contactNumber ?? '',
        'address': '',
        'status': 'Active',
      });
      if (response.statusCode >= 400) {
        throw Exception('Unable to add customer: ${response.body}');
      }
      return Customer.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to add customer: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  //  MISSING API ENDPOINTS - Matching Web Functionality
  // ═══════════════════════════════════════════════════════════════

  // Farm Dashboard
  Future<Map<String, dynamic>> getFarmDashboard(int farmId) async {
    try {
      final response = await _httpService.get('/farms/$farmId/dashboard/');
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to load farm dashboard: $e');
    }
  }

  // Pending Harvest (crop splits at Yield stage)
  Future<CropSplitListResponse> getPendingHarvest({
    int page = 1,
    int pageSize = 20,
    int? farmId,
  }) async {
    try {
      var query = '?page=$page&page_size=$pageSize';
      if (farmId != null) {
        query += '&farm_id=$farmId';
      }
      final response = await _httpService.get(
        '/crop-splits/pending_harvest/$query',
      );
      return CropSplitListResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load pending harvest: $e');
    }
  }

  // Yield Process Summary
  Future<Map<String, dynamic>> getYieldSummary() async {
    try {
      final response = await _httpService.get('/yield/summary/');
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to load yield summary: $e');
    }
  }

  // Yield Process Status for a specific crop split
  Future<Map<String, dynamic>> getYieldStatus(int splitId) async {
    try {
      final response = await _httpService.get('/yield/$splitId/status/');
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to load yield status: $e');
    }
  }

  // Crops Dropdown (filtered by crop_type_id)
  Future<List<AppDropdownItem>> getCrops({int? cropTypeId}) async {
    try {
      var url = '/dropdowns/crops/';
      if (cropTypeId != null) url += '?crop_type_id=$cropTypeId';
      final response = await _httpService.get(url);
      final list = json.decode(response.body) as List<dynamic>;
      return list.map((x) => AppDropdownItem.fromJson(x)).toList();
    } catch (e) {
      throw Exception('Failed to load crops: $e');
    }
  }

  // Expense Dropdown (vendors + categories)
  Future<Map<String, dynamic>> getExpenseDropdown() async {
    try {
      final response = await _httpService.get('/dropdowns/expenses/');
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to load expense dropdown: $e');
    }
  }

  // Designations
  Future<List<Map<String, dynamic>>> getDesignations() async {
    try {
      final response = await _httpService.get('/dropdowns/designations/');
      final list = json.decode(response.body) as List<dynamic>;
      return list.cast<Map<String, dynamic>>();
    } catch (e) {
      throw Exception('Failed to load designations: $e');
    }
  }

  // Quick Add Designation
  Future<Map<String, dynamic>> quickAddDesignation(
    String name, {
    String? description,
  }) async {
    try {
      final body = <String, dynamic>{'name': name};
      if (description != null) body['description'] = description;
      final response = await _httpService.post(
        '/dropdowns/quick-add-designation/',
        body,
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to quick add designation: $e');
    }
  }

  // Location Service Classes (Agri Locations)
  Future<List<Map<String, dynamic>>> getServiceClasses() async {
    try {
      final response = await _httpService.get('/dropdowns/service-classes/');
      final list = json.decode(response.body) as List<dynamic>;
      return list.cast<Map<String, dynamic>>();
    } catch (e) {
      throw Exception('Failed to load service classes: $e');
    }
  }

  // Quick Add Service Class
  Future<Map<String, dynamic>> quickAddServiceClass(String name) async {
    try {
      final response = await _httpService.post(
        '/dropdowns/quick-add-service-class/',
        {'name': name},
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to quick add service class: $e');
    }
  }

  // Labour Skills (Work Types)
  Future<List<Map<String, dynamic>>> getWorkTypes() async {
    try {
      final response = await _httpService.get('/dropdowns/work-types/');
      final list = json.decode(response.body) as List<dynamic>;
      return list.cast<Map<String, dynamic>>();
    } catch (e) {
      throw Exception('Failed to load skills: $e');
    }
  }

  // Quick Add Labour Skill
  Future<Map<String, dynamic>> quickAddWorkType(String name) async {
    try {
      final response = await _httpService.post(
        '/dropdowns/quick-add-work-type/',
        {'name': name},
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to quick add skill: $e');
    }
  }

  // Inventory
  Future<Map<String, dynamic>> getInventory({
    int page = 1,
    int pageSize = 20,
    int? farmId,
    String? category,
    String? status,
    String? search,
  }) async {
    try {
      var query = '?page=$page&page_size=$pageSize';
      if (farmId != null) query += '&farm_id=$farmId';
      if (category != null && category.isNotEmpty) {
        query += '&category=$category';
      }
      if (status != null && status.isNotEmpty) query += '&status=$status';
      if (search != null && search.isNotEmpty) query += '&search=$search';
      final response = await _httpService.get('/inventory/$query');
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to load inventory: $e');
    }
  }

  // Attendance
  Future<Map<String, dynamic>> getAttendance({
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final query = '?page=$page&page_size=$pageSize';
      final response = await _httpService.get('/attendance/$query');
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to load attendance: $e');
    }
  }

  // Attendance Monthly Grid
  Future<Map<String, dynamic>> getAttendanceMonthlyGrid({
    required int month,
    required int year,
  }) async {
    try {
      final response = await _httpService.get(
        '/attendance/monthly_grid/?month=$month&year=$year',
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to load attendance grid: $e');
    }
  }

  // Create/Update Attendance
  Future<Map<String, dynamic>> createAttendance({
    required int staffId,
    required String date,
    required String status,
  }) async {
    try {
      final body = <String, dynamic>{
        'staff': staffId,
        'date': date,
        'status': status,
      };
      final response = await _httpService.post('/attendance/', body);
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to create attendance: $e');
    }
  }

  // Advances
  Future<Map<String, dynamic>> getAdvances({
    int page = 1,
    int pageSize = 20,
    int? staffId,
  }) async {
    try {
      var query = '?page=$page&page_size=$pageSize';
      if (staffId != null) query += '&staff_id=$staffId';
      final response = await _httpService.get('/advances/$query');
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to load advances: $e');
    }
  }

  // Create Advance
  Future<Map<String, dynamic>> createAdvance({
    required int staffId,
    required String amount,
    required String date,
    required String paymentMethod,
  }) async {
    try {
      final body = <String, dynamic>{
        'staff': staffId,
        'amount': amount,
        'date': date,
        'payment_method': paymentMethod,
      };
      final response = await _httpService.post('/advances/', body);
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to create advance: $e');
    }
  }

  // Payroll
  Future<Map<String, dynamic>> getPayrolls({
    int page = 1,
    int pageSize = 20,
    int? staffId,
  }) async {
    try {
      var query = '?page=$page&page_size=$pageSize';
      if (staffId != null) query += '&staff_id=$staffId';
      final response = await _httpService.get('/payrolls/$query');
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to load payrolls: $e');
    }
  }

  // Create Payroll
  Future<Map<String, dynamic>> createPayroll({
    required int staffId,
    required String month,
    required String baseRate,
    int presentDays = 0,
    int absentDays = 0,
    String? advanceDeduction,
    String? incentives,
    String? paymentMethod,
  }) async {
    try {
      final body = <String, dynamic>{
        'staff': staffId,
        'month': month,
        'base_rate': baseRate,
        'present_days': presentDays,
        'absent_days': absentDays,
      };
      if (advanceDeduction != null) {
        body['advance_deduction'] = advanceDeduction;
      }
      if (incentives != null) body['incentives'] = incentives;
      if (paymentMethod != null) body['payment_method'] = paymentMethod;
      final response = await _httpService.post('/payrolls/', body);
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to create payroll: $e');
    }
  }

  // Outstanding
  Future<Map<String, dynamic>> getOutstanding({
    int page = 1,
    int pageSize = 20,
    String? type,
    String? status,
  }) async {
    try {
      var query = '?page=$page&page_size=$pageSize';
      if (type != null && type.isNotEmpty) query += '&type=$type';
      if (status != null && status.isNotEmpty) query += '&status=$status';
      final response = await _httpService.get('/outstanding/$query');
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to load outstanding: $e');
    }
  }

  // Pay Outstanding
  Future<Map<String, dynamic>> payOutstanding(int outstandingId) async {
    try {
      final response = await _httpService.post(
        '/outstanding/$outstandingId/pay/',
        {},
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to pay outstanding: $e');
    }
  }

  // Profile
  Future<Map<String, dynamic>> getProfile() async {
    try {
      final response = await _httpService.get('/profile/');
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to load profile: $e');
    }
  }

  Future<Map<String, dynamic>> getDrawerTabs() async {
    try {
      final response = await _httpService.get('/drawer-tabs/');
      final data = json.decode(response.body);
      if (data is! Map<String, dynamic>) {
        throw const FormatException('Invalid drawer tab response.');
      }
      return data;
    } catch (e) {
      throw Exception('Failed to retrieve drawer tab preferences: $e');
    }
  }

  Future<void> saveDrawerTabs({
    required String drawer,
    required List<String> tabs,
  }) async {
    try {
      final response = await _httpService.post('/drawer-tabs/', {
        'drawer': drawer,
        'tabs': tabs,
      });
      final data = json.decode(response.body);
      if (data is! Map<String, dynamic> || data['success'] != true) {
        throw const FormatException('Could not save drawer tab preferences.');
      }
    } catch (e) {
      throw Exception('Failed to save drawer tab preferences: $e');
    }
  }

  // Update Profile
  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    try {
      final response = await _httpService.put('/profile/', data);
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to update profile: $e');
    }
  }

  Future<Map<String, dynamic>> getAvailableAcres() async {
    try {
      final response = await _httpService.get('/subscription/available-acres/');
      return json.decode(response.body);
    } on HttpException {
      rethrow;
    } catch (e) {
      throw Exception('Failed to load available acres: $e');
    }
  }

  // Subscription History
  Future<List<Map<String, dynamic>>> getSubscriptionHistory() async {
    try {
      final response = await _httpService.get('/subscription/history/');
      final list = json.decode(response.body) as List<dynamic>;
      return list.cast<Map<String, dynamic>>();
    } catch (e) {
      throw Exception('Failed to load subscription history: $e');
    }
  }

  // Switch Subscription Plan
  Future<Map<String, dynamic>> switchPlan(int packageId) async {
    try {
      final response = await _httpService.post('/subscription/switch-plan/', {
        'package_id': packageId,
      });
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to switch plan: $e');
    }
  }

  // Verify Subscription Payment
  Future<Map<String, dynamic>> verifyPayment({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    try {
      final body = {
        'razorpay_order_id': razorpayOrderId,
        'razorpay_payment_id': razorpayPaymentId,
        'razorpay_signature': razorpaySignature,
      };
      final response = await _httpService.post(
        '/subscription/verify-payment/',
        body,
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to verify payment: $e');
    }
  }

  // Packages
  Future<List<Map<String, dynamic>>> getPackages() async {
    try {
      final response = await _httpService.get('/packages/');
      final list = json.decode(response.body) as List<dynamic>;
      return list.cast<Map<String, dynamic>>();
    } catch (e) {
      throw Exception('Failed to load packages: $e');
    }
  }

  // Delete Expense
  Future<void> deleteExpense(int expenseId) async {
    try {
      await _httpService.delete('/expenses/$expenseId/');
    } catch (e) {
      throw Exception('Failed to delete expense: $e');
    }
  }

  // Update Expense
  Future<Map<String, dynamic>> updateExpense({
    required int expenseId,
    required Map<String, dynamic> data,
  }) async {
    try {
      final response = await _httpService.patch('/expenses/$expenseId/', data);
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to update expense: $e');
    }
  }

  // Get Expense by ID
  Future<Transaction> getExpenseDetail(int expenseId) async {
    try {
      final response = await _httpService.get('/expenses/$expenseId/');
      return Transaction.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load expense details: $e');
    }
  }

  // Blueprint Stages
  Future<Map<String, dynamic>> getBlueprintStages({
    int? blueprintId,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      var query = '?page=$page&page_size=$pageSize';
      if (blueprintId != null) query += '&blueprint_id=$blueprintId';
      final response = await _httpService.get('/blueprint-stages/$query');
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to load blueprint stages: $e');
    }
  }

  // Quick Add Expense Type
  Future<Map<String, dynamic>> quickAddExpenseType(
    String name, {
    bool isVendorBased = false,
  }) async {
    try {
      final response = await _httpService.post(
        '/dropdowns/quick-add-expense-type/',
        {'name': name, 'is_vendor_based': isVendorBased},
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to add expense type: $e');
    }
  }

  // Quick Add Expense Unit
  Future<Map<String, dynamic>> quickAddExpenseUnit(String name) async {
    try {
      final response = await _httpService.post(
        '/dropdowns/quick-add-expense-unit/',
        {'name': name},
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to add expense unit: $e');
    }
  }

  // Quick Add Expense Vendor
  Future<Map<String, dynamic>> quickAddExpenseVendor({
    required String vendorName,
    String? businessName,
    String? mobileNumber,
  }) async {
    try {
      final body = <String, dynamic>{'vendor_name': vendorName};
      if (businessName != null) body['business_name'] = businessName;
      if (mobileNumber != null) body['mobile_number'] = mobileNumber;
      final response = await _httpService.post(
        '/dropdowns/quick-add-expense-vendor/',
        body,
      );
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Failed to add vendor: $e');
    }
  }
}
