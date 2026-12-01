import 'package:argiot/src/app/modules/forming/model/consumption_model.dart';
import 'package:argiot/src/app/modules/forming/model/crop_split_model.dart';
import 'package:argiot/src/app/modules/forming/model/customer_model.dart';
import 'package:argiot/src/app/modules/forming/model/crew_task_model.dart';
import 'package:argiot/src/app/modules/forming/model/transaction_model.dart';
import 'package:argiot/src/app/service/utils/pop_messages.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../../../core/quick_add_utils.dart';
import '../repository/forming_repository.dart';

class CropProfileController extends GetxController {
  final FormingRepository _repository = FormingRepository();
  static const List<String> _drawerTabKeys = [
    'crop_tasks',
    'crop_consumption',
    'crop_expenses',
  ];
  static const Map<String, int> _drawerTabIndexes = {
    'crop_tasks': 1,
    'crop_consumption': 2,
    'crop_expenses': 3,
  };

  final RxList<String> visibleDrawerTabs = _drawerTabKeys.toList().obs;
  final RxBool isSavingDrawerTabs = false.obs;

  final RxInt farmId = 0.obs;
  final RxInt cropSplitId = 0.obs;
  final Rx<CropSplitModel?> cropSplit = Rx<CropSplitModel?>(null);
  final RxBool isLoading = true.obs;
  final RxString error = ''.obs;

  // Tabs & filters
  final RxInt selectedTab = 0.obs;
  final RxString taskFilter = 'All'.obs;

  final RxBool isCalendarView = false.obs;
  final Rx<CalendarFormat> calendarFormat = CalendarFormat.month.obs;
  final Rx<DateTime> focusedDay = DateTime.now().obs;
  final Rx<DateTime> selectedDay = DateTime.now().obs;
  final RxList<CrewTask> calendarTasks = <CrewTask>[].obs;
  final RxBool isLoadingCalendar = false.obs;

  // Farm metadata
  final RxMap<String, dynamic> farmData = <String, dynamic>{}.obs;

  // Farm boundary (raw geo_marks) for the crop location map preview
  final RxList<dynamic> farmBoundaryMarks = <dynamic>[].obs;
  int _boundaryFarmId = 0;

  // Tab Data Responses
  final Rx<CrewTaskListResponse> tasks = Rx<CrewTaskListResponse>(
    CrewTaskListResponse(count: 0, results: []),
  );
  final Rx<ConsumptionListResponse> consumptions = Rx<ConsumptionListResponse>(
    ConsumptionListResponse(count: 0, results: []),
  );
  final Rx<TransactionListResponse> transactions = Rx<TransactionListResponse>(
    TransactionListResponse(count: 0, results: []),
  );
  final Rx<CropSplitListResponse> soldSplits = Rx<CropSplitListResponse>(
    CropSplitListResponse(count: 0, results: []),
  );
  final RxList<CropHistoryEntry> cropHistory = <CropHistoryEntry>[].obs;
  final RxBool isLoadingCropHistory = false.obs;

  // Aggregated metric caches from API
  final RxDouble apiConsumptionTotal = 0.0.obs;
  final RxDouble apiConsumptionWarehouse = 0.0.obs;
  final RxDouble apiConsumptionFleet = 0.0.obs;

  final RxDouble apiExpenseTotal = 0.0.obs;
  final RxDouble apiExpenseSeeds = 0.0.obs;
  final RxDouble apiExpenseFertilizers = 0.0.obs;

  final RxInt apiTaskTotal = 0.obs;
  final RxInt apiTaskPending = 0.obs;
  final RxInt apiTaskActive = 0.obs;
  final RxInt apiTaskCompleted = 0.obs;

  final RxBool isLoadingMoreTasks = false.obs;
  final RxBool isLoadingMoreConsumptions = false.obs;
  final RxBool isLoadingMoreTransactions = false.obs;
  final RxBool isSelling = false.obs;
  // Only one inline "sell batch" form can be open at a time (matches the
  // web's toggleBatchSaleForm). -1 means every form is closed.
  final RxInt expandedSellBatchIndex = (-1).obs;
  final RxBool isTogglingStatus = false.obs;
  final RxBool isCultivationExpanded = false.obs;

  // Customer list for sale form dropdown
  final RxList<Customer> customers = <Customer>[].obs;
  final RxBool isLoadingCustomers = false.obs;

  final Rx<String?> selectedStage = Rx<String?>(null);

  final ScrollController tabScrollController = ScrollController();

  void scrollTabBar(bool isRight) {
    if (tabScrollController.hasClients) {
      final double currentOffset = tabScrollController.offset;
      final double scrollAmount = 150.0;
      final double maxScroll = tabScrollController.position.maxScrollExtent;
      final double minScroll = tabScrollController.position.minScrollExtent;

      double newOffset = isRight
          ? currentOffset + scrollAmount
          : currentOffset - scrollAmount;

      if (newOffset > maxScroll) newOffset = maxScroll;
      if (newOffset < minScroll) newOffset = minScroll;

      tabScrollController.animateTo(
        newOffset,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void onClose() {
    tabScrollController.dispose();
    super.onClose();
  }

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>;
    farmId.value = args['farmId'] as int;
    cropSplitId.value = args['cropSplitId'] as int;
    selectedStage.value = args['stage'] as String?;
    loadData();
    loadFarmBoundary();
    loadDrawerTabs();
  }

  bool isDrawerTabVisible(int index) {
    final tabKey = switch (index) {
      1 => 'crop_tasks',
      2 => 'crop_consumption',
      3 => 'crop_expenses',
      _ => null,
    };
    return tabKey == null || visibleDrawerTabs.contains(tabKey);
  }

  Future<void> loadDrawerTabs() async {
    try {
      final preferences = await _repository.getDrawerTabs();
      final selected = preferences['crop'];
      if (selected is! List) {
        throw const FormatException('Crop tab preferences are missing.');
      }
      visibleDrawerTabs.assignAll(_drawerTabKeys.where(selected.contains));
    } catch (error) {
      showError('Failed to retrieve crop tab visibility: $error');
    }
  }

  Future<void> toggleDrawerTab(String tabKey) async {
    if (!_drawerTabKeys.contains(tabKey) || isSavingDrawerTabs.value) return;

    final previousTabs = visibleDrawerTabs.toList();
    final previousSelectedTab = selectedTab.value;
    final nextTabs = previousTabs.contains(tabKey)
        ? previousTabs.where((tab) => tab != tabKey).toList()
        : [...previousTabs, tabKey];
    visibleDrawerTabs.assignAll(nextTabs);
    if (!nextTabs.contains(tabKey) &&
        selectedTab.value == _drawerTabIndexes[tabKey]) {
      selectedTab.value = 0;
    }

    isSavingDrawerTabs(true);
    try {
      await _repository.saveDrawerTabs(drawer: 'crop', tabs: nextTabs);
    } catch (error) {
      visibleDrawerTabs.assignAll(previousTabs);
      selectedTab.value = previousSelectedTab;
      showError('Failed to save crop tab visibility: $error');
    } finally {
      isSavingDrawerTabs(false);
    }
  }

  // ── Getters for UI ──
  List<CrewTask> get filteredTasks {
    final all = tasks.value.results;
    if (taskFilter.value == 'All') return all;
    return all
        .where((t) => t.status.toLowerCase() == taskFilter.value.toLowerCase())
        .toList();
  }

  int get taskTotalCount =>
      apiTaskTotal.value > 0 ? apiTaskTotal.value : tasks.value.results.length;
  int get taskPendingCount => apiTaskTotal.value > 0
      ? apiTaskPending.value
      : tasks.value.results.where((t) => t.status == 'Pending').length;
  int get taskActiveCount => apiTaskTotal.value > 0
      ? apiTaskActive.value
      : tasks.value.results
            .where((t) => t.status == 'In Progress' || t.status == 'Scheduled')
            .length;
  int get taskCompletedCount => apiTaskTotal.value > 0
      ? apiTaskCompleted.value
      : tasks.value.results.where((t) => t.status == 'Completed').length;

  double get consumptionTotalVal => apiConsumptionTotal.value > 0
      ? apiConsumptionTotal.value
      : consumptions.value.results.fold<double>(
          0,
          (sum, c) => sum + c.amountValue,
        );
  double get consumptionWarehouseVal => apiConsumptionWarehouse.value > 0
      ? apiConsumptionWarehouse.value
      : consumptions.value.results
            .where(
              (c) =>
                  !c.activityType.toLowerCase().contains('fleet') &&
                  !c.activityType.toLowerCase().contains('tool'),
            )
            .fold<double>(0, (sum, c) => sum + c.amountValue);
  double get consumptionFleetVal => apiConsumptionFleet.value > 0
      ? apiConsumptionFleet.value
      : consumptions.value.results
            .where(
              (c) =>
                  c.activityType.toLowerCase().contains('fleet') ||
                  c.activityType.toLowerCase().contains('tool'),
            )
            .fold<double>(0, (sum, c) => sum + c.amountValue);

  double get expenseTotalVal => apiExpenseTotal.value > 0
      ? apiExpenseTotal.value
      : transactions.value.results.fold<double>(
          0,
          (sum, t) => sum + t.amountValue,
        );
  double get expenseSeedsVal => apiExpenseSeeds.value > 0
      ? apiExpenseSeeds.value
      : transactions.value.results
            .where(
              (t) =>
                  t.category.toLowerCase().contains('seed') ||
                  t.description.toLowerCase().contains('seed'),
            )
            .fold<double>(0, (sum, t) => sum + t.amountValue);
  double get expenseFertilizersVal => apiExpenseFertilizers.value > 0
      ? apiExpenseFertilizers.value
      : transactions.value.results
            .where(
              (t) =>
                  t.category.toLowerCase().contains('fertilizer') ||
                  t.category.toLowerCase().contains('input') ||
                  t.description.toLowerCase().contains('fertilizer'),
            )
            .fold<double>(0, (sum, t) => sum + t.amountValue);

  // ── Unified Data Fetching ──
  Future<void> loadData({bool showLoading = true}) async {
    try {
      if (showLoading) isLoading(true);
      error('');

      // Attempt single fast profile endpoint first
      try {
        final profileRes = await _repository.getCropProfile(cropSplitId.value);
        if (profileRes['success'] == true) {
          _applyProfilePayload(profileRes);
          if (tasks.value.results.isEmpty) {
            await fetchTasks();
          }
          fetchCropHistory();
          return;
        }
      } catch (_) {
        // Fallback to separate endpoints
      }

      await Future.wait([
        fetchCropSplit(),
        fetchTasks(),
        fetchConsumption(),
        fetchTransactions(),
        fetchSoldSplits(),
        fetchCropHistory(),
      ]);
    } catch (e) {
      error(e.toString().replaceAll("Exception: ", ""));
    } finally {
      if (showLoading) isLoading(false);
    }
  }

  void _applyProfilePayload(Map<String, dynamic> data) {
    if (data['crop_split'] != null) {
      cropSplit.value = CropSplitModel.fromJson(data['crop_split']);
      selectedStage.value = cropSplit.value?.stage;
    }
    if (data['farm'] != null) {
      farmData.value = Map<String, dynamic>.from(data['farm']);
    }
    if (data['tasks'] != null) {
      final t = data['tasks'];
      tasks.value = CrewTaskListResponse.fromJson(t);
      if (t['counts'] != null) {
        apiTaskTotal.value = t['counts']['total'] ?? 0;
        apiTaskPending.value = t['counts']['pending'] ?? 0;
        apiTaskActive.value = t['counts']['active'] ?? 0;
        apiTaskCompleted.value = t['counts']['completed'] ?? 0;
      }
    }
    if (data['consumption'] != null) {
      final c = data['consumption'];
      consumptions.value = ConsumptionListResponse.fromJson(c);
      apiConsumptionTotal.value = (c['total_value'] as num?)?.toDouble() ?? 0.0;
      apiConsumptionWarehouse.value =
          (c['warehouse_value'] as num?)?.toDouble() ?? 0.0;
      apiConsumptionFleet.value = (c['fleet_value'] as num?)?.toDouble() ?? 0.0;
    }
    if (data['expenses'] != null) {
      final e = data['expenses'];
      transactions.value = TransactionListResponse.fromJson(e);
      apiExpenseTotal.value = (e['total_value'] as num?)?.toDouble() ?? 0.0;
      apiExpenseSeeds.value = (e['seeds_cost'] as num?)?.toDouble() ?? 0.0;
      apiExpenseFertilizers.value =
          (e['fertilizers_cost'] as num?)?.toDouble() ?? 0.0;
    }
    if (data['sold_history'] != null) {
      soldSplits.value = CropSplitListResponse.fromJson(data['sold_history']);
    }
  }

  Future<void> refreshData() async {
    await loadData(showLoading: false);
    if (isCalendarView.value) {
      await loadTasksForMonth();
    }
  }

  Future<void> toggleCropStatus() async {
    final split = cropSplit.value;
    if (split == null || isTogglingStatus.value) return;

    final farmInactive =
        farmData['is_inactive'] == true ||
        (farmData['health_indicator']?.toString().toLowerCase() == 'inactive');
    if (farmInactive) {
      showError(
        "Farm '${farmData['name'] ?? 'Farm'}' is permanently inactive. "
        'It cannot be reactivated; records are view-only.',
      );
      return;
    }

    isTogglingStatus(true);
    try {
      final activate = split.stage.toLowerCase() == 'inactive';
      if (activate && !split.canReactivate) {
        showError(
          'This crop is permanently inactive and cannot be reactivated.',
        );
        return;
      }
      final data = await _repository.toggleCropStatus(
        splitId: split.id,
        activate: activate,
      );
      if (data['requires_confirmation'] == true) {
        Get.dialog(
          AlertDialog(
            title: const Text('Mark Crop as Inactive'),
            content: const Text(
              'This crop will become view-only and cannot be activated again '
              'once marked inactive.',
            ),
            actions: [
              TextButton(onPressed: Get.back, child: const Text('Cancel')),
              TextButton(
                onPressed: () async {
                  Get.back();
                  await _confirmCropInactive(split.id);
                },
                child: const Text('Yes, Mark Inactive'),
              ),
            ],
          ),
        );
        return;
      }
      if (data['limit_reached'] == true) {
        final maxCrops = data['max_crops'] ?? '';
        final currentActive = data['current_active'] ?? '';
        showError(
          data['error']?.toString() ??
              'You have reached your active crop limit '
                  '($currentActive / $maxCrops). Mark another crop as '
                  'Inactive first.',
        );
        return;
      }
      if (data['success'] != true) {
        showError(data['error']?.toString() ?? 'Failed to update crop status.');
        return;
      }

      await refreshData();
      showSuccess(
        activate ? 'Crop activated successfully' : 'Crop marked as Inactive',
      );
    } catch (e) {
      showError('Failed to update crop status: $e');
    } finally {
      isTogglingStatus(false);
    }
  }

  Future<void> _confirmCropInactive(int splitId) async {
    try {
      isTogglingStatus(true);
      final data = await _repository.toggleCropStatus(
        splitId: splitId,
        activate: false,
        confirmInactive: true,
      );
      if (data['success'] == true) {
        await refreshData();
        showSuccess('Crop marked as Inactive');
      } else {
        showError(data['error']?.toString() ?? 'Failed to mark crop inactive');
      }
    } catch (e) {
      showError('Failed to update crop status: $e');
    } finally {
      isTogglingStatus(false);
    }
  }

  /// Loads the farm boundary (geo_marks) once per farm so the crop
  /// location preview can draw the farm polygon.
  Future<void> loadFarmBoundary() async {
    final id = farmId.value;
    if (id == 0 || _boundaryFarmId == id) return;
    _boundaryFarmId = id;
    try {
      final farm = await _repository.getFarmDetailJson(id);
      final geo = farm['geo_marks'];
      if (geo is List && geo.isNotEmpty) {
        farmBoundaryMarks.assignAll(geo);
      }
    } catch (_) {}
  }

  Future<void> fetchCropSplit() async {
    try {
      final detail = await _repository.getCropSplitDetails(cropSplitId.value);
      cropSplit.value = detail;
      selectedStage.value = detail.stage;
    } catch (_) {
      try {
        final result = await _repository.getCropSplits(farmId: farmId.value);
        cropSplit.value = result.results.firstWhereOrNull(
          (s) => s.id == cropSplitId.value,
        );
        if (cropSplit.value != null) {
          selectedStage.value = cropSplit.value?.stage;
        }
      } catch (_) {}
    }
  }

  Future<void> fetchTasks() async {
    try {
      final result = await _repository.getTasks(farmId: farmId.value);
      final filtered = CrewTaskListResponse(
        count: result.results
            .where((t) => t.associatedSplit == cropSplitId.value)
            .length,
        next: null,
        previous: null,
        results: result.results
            .where((t) => t.associatedSplit == cropSplitId.value)
            .toList(),
      );
      tasks.value = filtered;
    } catch (e) {
      debugPrint('fetchTasks error: $e');
    }
    if (isCalendarView.value) {
      await loadTasksForMonth();
    }
  }

  Future<void> loadTasksForMonth([DateTime? month]) async {
    final base = month ?? focusedDay.value;
    final first = DateTime(base.year, base.month, 1);
    final last = DateTime(base.year, base.month + 1, 0);
    final dateFormat = DateFormat('yyyy-MM-dd');
    isLoadingCalendar(true);
    try {
      final results = <CrewTask>[];
      var page = 1;
      while (page <= 10) {
        final result = await _repository.getTasks(
          farmId: farmId.value,
          cropSplitId: cropSplitId.value,
          dateFrom: dateFormat.format(first),
          dateTo: dateFormat.format(last),
          page: page,
          pageSize: 50,
        );
        results.addAll(result.results);
        if (!result.hasMore) break;
        page++;
      }
      calendarTasks.value = results;
    } catch (_) {
      calendarTasks.value = [];
    } finally {
      isLoadingCalendar(false);
    }
  }

  void setTaskViewMode({required bool calendar}) {
    if (isCalendarView.value == calendar) return;
    isCalendarView.value = calendar;
    if (calendar) {
      loadTasksForMonth();
    }
  }

  void onCalendarPageChanged(DateTime day) {
    focusedDay.value = day;
    if (selectedDay.value.year != day.year ||
        selectedDay.value.month != day.month) {
      final now = DateTime.now();
      selectedDay.value = (now.year == day.year && now.month == day.month)
          ? DateTime(now.year, now.month, now.day)
          : DateTime(day.year, day.month, 1);
    }
    loadTasksForMonth(day);
  }

  void onDaySelected(DateTime selected, DateTime focused) {
    selectedDay.value = DateTime(selected.year, selected.month, selected.day);
    focusedDay.value = focused;
  }

  DateTime? _parseDay(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return null;
    return DateTime(parsed.year, parsed.month, parsed.day);
  }

  ({DateTime start, DateTime end})? _taskSpan(CrewTask task) {
    DateTime? start = _parseDay(task.startDate) ?? _parseDay(task.taskDate);
    DateTime? end =
        _parseDay(task.endDate) ??
        _parseDay(task.startDate) ??
        _parseDay(task.taskDate);
    start ??= _parseDay(task.createdAt);
    end ??= _parseDay(task.createdAt);
    if (start == null || end == null) return null;
    if (end.isBefore(start)) end = start;
    return (start: start, end: end);
  }

  List<CrewTask> eventsForDay(DateTime day) {
    final target = DateTime(day.year, day.month, day.day);
    return calendarTasks.where((task) {
      final span = _taskSpan(task);
      if (span == null) return false;
      final inRange = !target.isBefore(span.start) && !target.isAfter(span.end);
      final passFilter =
          taskFilter.value == 'All' ||
          task.status.toLowerCase() == taskFilter.value.toLowerCase();
      return inRange && passFilter;
    }).toList();
  }

  List<CrewTask> get selectedDayTasks => eventsForDay(selectedDay.value);

  Future<void> fetchConsumption() async {
    try {
      final result = await _repository.getConsumption(farmId: farmId.value);
      final splitIdStr = '#${cropSplitId.value}';
      final filteredResults = result.results.where((c) {
        final notes =
            "${c.activityType.toLowerCase()} ${c.assetName.toLowerCase()}";
        return notes.contains(splitIdStr.toLowerCase()) ||
            result.results.length <= 10;
      }).toList();

      consumptions.value = ConsumptionListResponse(
        count: filteredResults.length,
        next: null,
        previous: null,
        results: filteredResults,
      );
    } catch (_) {}
  }

  Future<void> fetchTransactions() async {
    try {
      final result = await _repository.getTransactions(farmId: farmId.value);
      final splitIdStr = '#${cropSplitId.value}';
      final filtered = result.results
          .where(
            (t) =>
                t.description.toLowerCase().contains(
                  splitIdStr.toLowerCase(),
                ) ||
                result.results.length <= 10,
          )
          .toList();

      transactions.value = TransactionListResponse(
        count: filtered.length,
        next: null,
        previous: null,
        results: filtered,
      );
    } catch (_) {}
  }

  Future<void> fetchSoldSplits() async {
    try {
      final result = await _repository.getCropSplits(
        farmId: farmId.value,
        pageSize: 50,
        stage: 'Sold',
      );
      soldSplits.value = result;
    } catch (_) {}
  }

  Future<void> fetchCropHistory() async {
    try {
      isLoadingCropHistory(true);
      final result = await _repository.getCropHistory(cropSplitId.value);
      cropHistory.value = result;
    } catch (e) {
      debugPrint('fetchCropHistory failed: $e');
    } finally {
      isLoadingCropHistory(false);
    }
  }

  // ── Stage Progression & Actions ──
  Future<void> updateStage(String newStage) async {
    try {
      isSelling(true);
      await _repository.updateCropSplitStage(
        splitId: cropSplitId.value,
        stage: newStage,
      );
      selectedStage.value = newStage;
      showSuccess('Stage updated to $newStage');
      await refreshData();
    } catch (e) {
      showError('Failed: $e');
    } finally {
      isSelling(false);
    }
  }

  Future<void> startNextFlush() async {
    try {
      isSelling(true);
      await _repository.updateCropSplitStage(
        splitId: cropSplitId.value,
        stage: 'Yield',
      );
      selectedStage.value = 'Yield';
      showSuccess('Next harvest flush started');
      await refreshData();
    } catch (e) {
      showError('Failed: $e');
    } finally {
      isSelling(false);
    }
  }

  static const _stageOrder = ['Sown', 'Vegetative', 'Flowering', 'Yield'];

  Future<void> nurtureCrop() async {
    try {
      isSelling(true);
      final current = cropSplit.value;
      if (current == null) return;
      final currentIndex = _stageOrder.indexWhere(
        (s) => s.toLowerCase() == current.stage.toLowerCase(),
      );
      if (currentIndex >= 0 && currentIndex < _stageOrder.length - 1) {
        final nextStage = _stageOrder[currentIndex + 1];
        await _repository.updateCropSplitStage(
          splitId: cropSplitId.value,
          stage: nextStage,
        );
        selectedStage.value = nextStage;
        showSuccess('Advanced to stage: $nextStage');
      }
      await refreshData();
    } catch (e) {
      showError('Failed: $e');
    } finally {
      isSelling(false);
    }
  }

  Future<void> finalizeHarvest({
    required double yieldTons,
    required double pricePerMt,
    required String quality,
    List<Map<String, dynamic>>? batches,
  }) async {
    try {
      isSelling(true);
      final existingBatches = cropSplit.value?.harvestBatches ?? [];
      final maxFlush = existingBatches.isNotEmpty
          ? existingBatches
                .map((b) => b.flushNo)
                .reduce((a, b) => a > b ? a : b)
          : 0;
      final nextFlush = maxFlush + 1;
      final finalBatches =
          batches ??
          [
            {
              'yield': yieldTons,
              'price': pricePerMt,
              'saleValue': yieldTons * pricePerMt,
              'quality': quality,
              'unit': 'MT',
              'status': 'Ready',
              'flush_no': nextFlush,
            },
          ];
      for (final b in finalBatches) {
        if (!b.containsKey('flush_no') || b['flush_no'] == null) {
          b['flush_no'] = nextFlush;
        }
      }
      final data = <String, dynamic>{
        'yield_tons': yieldTons.toString(),
        'price_per_mt': pricePerMt.toString(),
        'total_sale_value': (yieldTons * pricePerMt).toString(),
        'batches_json': finalBatches,
      };
      final result = await _repository.finalizeHarvest(
        splitId: cropSplitId.value,
        data: data,
      );
      final cropInactivated =
          result['stage']?.toString().toLowerCase() == 'inactive';
      showSuccess(
        cropInactivated
            ? 'Harvest finalized and crop marked as Inactive'
            : 'Harvest finalized and registered',
      );
      await refreshData();
    } catch (e) {
      showError('Failed: $e');
    } finally {
      isSelling(false);
    }
  }

  Future<void> fetchCustomers() async {
    if (customers.isNotEmpty) return; // already loaded
    try {
      isLoadingCustomers(true);
      final response = await _repository.getCustomers(pageSize: 100);
      customers.assignAll(response.results);
    } catch (e) {
      // silent - dropdown will show "Direct Customer" fallback only
    } finally {
      isLoadingCustomers(false);
    }
  }

  Future<Customer?> quickAddCustomer({
    required String name,
    String? companyName,
    String? contactNumber,
  }) async {
    try {
      final normalizedName = name.trim().replaceAll(RegExp(r'\s+'), ' ');
      final normalizedPhone = normalizeQuickAddPhone(contactNumber ?? '');
      if (normalizedPhone.isNotEmpty) {
        final existing = customers.firstWhereOrNull(
          (customer) =>
              normalizeQuickAddName(customer.name) ==
                  normalizeQuickAddName(normalizedName) &&
              normalizeQuickAddPhone(customer.contactNumber) == normalizedPhone,
        );
        if (existing != null) return existing;
      }
      final customer = await _repository.createCustomerQuick(
        name: normalizedName,
        companyName: companyName?.trim().replaceAll(RegExp(r'\s+'), ' '),
        contactNumber: contactNumber?.trim(),
      );
      final existing = customers.firstWhereOrNull(
        (item) =>
            item.id == customer.id ||
            (normalizedPhone.isNotEmpty &&
                normalizeQuickAddName(item.name) ==
                    normalizeQuickAddName(customer.name) &&
                normalizeQuickAddPhone(item.contactNumber) ==
                    normalizeQuickAddPhone(customer.contactNumber)),
      );
      if (existing != null) return existing;
      customers.add(customer);
      return customer;
    } catch (e) {
      showError(e.toString());
      return null;
    }
  }

  /// Records a batch sale and returns `true` only when the API accepted it.
  ///
  /// The sell endpoint answers 400 with `{'<field>': '<message>'}` and the
  /// HTTP layer hands 400 responses back as normal bodies, so the payload
  /// has to be checked — otherwise a rejected sale would be reported as a
  /// success exactly like the web reports `data.error`.
  Future<bool> recordBatchSale({
    required int batchIndex,
    required String soldTo,
    required double quantitySold,
    required double soldAtPrice,
    required double soldTotal,
    required String paymentMethod,
    required String paymentStatus,
    required double amountPaid,
    String directCustomerName = '',
    String directCustomerPhone = '',
  }) async {
    try {
      isSelling(true);
      final batches = cropSplit.value?.harvestBatches ?? [];
      final quality = (batchIndex < batches.length)
          ? batches[batchIndex].quality
          : 'Grade 1';
      final unit = (batchIndex < batches.length)
          ? batches[batchIndex].unit
          : (cropSplit.value?.expectedYieldUnit ?? 'MT');
      final data = await _repository.recordBatchSale(
        splitId: cropSplitId.value,
        batchIndex: batchIndex,
        soldTo: soldTo,
        quantitySold: quantitySold,
        soldAtPrice: soldAtPrice,
        soldTotal: soldTotal,
        paymentMethod: paymentMethod,
        paymentStatus: paymentStatus,
        amountPaid: amountPaid,
        directCustomerName: directCustomerName,
        directCustomerPhone: directCustomerPhone,
        quality: quality,
        unit: unit,
      );
      if (data['success'] != true) {
        showError(_saleErrorMessage(data));
        return false;
      }
      final displayBatchNum =
          (batchIndex < batches.length && batches[batchIndex].batchNo != null)
          ? batches[batchIndex].batchNo!
          : batchIndex + 1;
      final custDisplay = directCustomerName.isNotEmpty
          ? directCustomerName
          : soldTo;
      final totalFormatted = NumberFormat('#,##0').format(soldTotal.round());
      showSuccess(
        '🎉 Batch #$displayBatchNum ($quality) sold to $custDisplay for ₹ $totalFormatted!',
      );
      await refreshData();
      return true;
    } catch (e) {
      showError('Failed to record sale: $e');
      return false;
    } finally {
      isSelling(false);
    }
  }

  /// The web toast reads `Error: ` + `data.error`; the API instead returns
  /// `{'<field>': '<message>'}` for validation failures.
  String _saleErrorMessage(Map<String, dynamic> data) {
    final error = data['error']?.toString();
    if (error != null && error.isNotEmpty) return error;
    final message = data['message']?.toString();
    if (message != null && message.isNotEmpty) return message;
    for (final value in data.values) {
      if (value is String && value.isNotEmpty) return value;
      if (value is List && value.isNotEmpty) return value.first.toString();
    }
    return 'Failed to record crop sale.';
  }

  Future<void> deleteCropSplit() async {
    try {
      await _repository.deleteCropSplit(cropSplitId.value);
      showSuccess('Crop split deleted');
      Get.back(result: true);
    } catch (e) {
      final message = e.toString().replaceFirst('Exception: ', '');
      if (message.toLowerCase().contains('cannot be deleted') ||
          message.toLowerCase().contains('linked records')) {
        Get.dialog(
          AlertDialog(
            title: const Text('Mark Crop as Inactive'),
            content: Text(
              '$message\n\nWould you like to preserve it as Inactive?',
            ),
            actions: [
              TextButton(onPressed: Get.back, child: const Text('Cancel')),
              TextButton(
                onPressed: () {
                  Get.back();
                  toggleCropStatus();
                },
                child: const Text('Mark as Inactive'),
              ),
            ],
          ),
        );
        return;
      }
      showError(message);
    }
  }

  Future<void> markTaskCompleted(int taskId, String status) async {
    try {
      await _repository.updateTaskStatus(taskId: taskId, status: status);
      await fetchTasks();
    } catch (_) {}
  }

  Future<void> deleteTask(int taskId, {String? status}) async {
    // Completed tasks are final: block delete even if invoked programmatically.
    if (status == 'Completed') return;
    try {
      await _repository.deleteTask(taskId);
      await fetchTasks();
      showSuccess('Task deleted');
    } catch (e) {
      showError('Failed to delete task');
    }
  }

  Future<void> deleteConsumption(int consumptionId) async {
    try {
      await _repository.deleteConsumption(consumptionId);
      showSuccess('Consumption record removed');
      await refreshData();
    } catch (e) {
      showError('Failed to delete: $e');
    }
  }
}
