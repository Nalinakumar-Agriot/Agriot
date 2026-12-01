import 'package:argiot/src/app/modules/forming/model/consumption_model.dart';
import 'package:argiot/src/app/modules/forming/model/crew_task_model.dart';
import 'package:argiot/src/app/modules/forming/model/crop_split_model.dart';
import 'package:argiot/src/app/modules/forming/model/customer_model.dart';
import 'package:argiot/src/app/modules/forming/model/farm_activity_model.dart';
import 'package:argiot/src/app/modules/forming/model/land.dart';
import 'package:argiot/src/app/modules/forming/model/transaction_model.dart';
import 'package:argiot/src/app/service/utils/pop_messages.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../controller/app_controller.dart';
import '../../../routes/app_routes.dart';
import '../repository/forming_repository.dart';

class LandDetailController extends GetxController {
  final FormingRepository _repository = FormingRepository();
  final AppDataController appDeta = Get.put(AppDataController());
  static const List<String> _drawerTabKeys = [
    'tasks',
    'consumption',
    'expenses',
  ];
  static const Map<String, int> _drawerTabIndexes = {
    'tasks': 1,
    'consumption': 2,
    'expenses': 3,
  };

  final RxList<String> visibleDrawerTabs = _drawerTabKeys.toList().obs;
  final RxBool isSavingDrawerTabs = false.obs;

  final Rx<Land> landDetails = Rx<Land>(
    Land(
      id: 0,
      name: '',
      address: '',
      measurementValue: 0,
      measurementUnit: 'Acres',
      landCropCount: 0,
      crops: [],
    ),
  );
  final Rx<CropSplitListResponse> cropSplits = Rx<CropSplitListResponse>(
    CropSplitListResponse(count: 0, results: []),
  );
  final Rx<FarmActivityListResponse> activities = Rx<FarmActivityListResponse>(
    FarmActivityListResponse(count: 0, results: []),
  );
  final Rx<CrewTaskListResponse> tasks = Rx<CrewTaskListResponse>(
    CrewTaskListResponse(count: 0, results: []),
  );
  final Rx<TransactionListResponse> transactions = Rx<TransactionListResponse>(
    TransactionListResponse(count: 0, results: []),
  );
  final Rx<CropSplitListResponse> pendingSells = Rx<CropSplitListResponse>(
    CropSplitListResponse(count: 0, results: []),
  );
  final Rx<ConsumptionListResponse> consumptions = Rx<ConsumptionListResponse>(
    ConsumptionListResponse(count: 0, results: []),
  );
  final Rx<CropSplitListResponse> soldSplits = Rx<CropSplitListResponse>(
    CropSplitListResponse(count: 0, results: []),
  );
  final RxBool isLoading = true.obs;
  final RxBool isLoadingMoreActivities = false.obs;
  final RxBool isLoadingMoreTasks = false.obs;
  final RxBool isLoadingMoreTransactions = false.obs;
  final RxBool isLoadingMoreConsumptions = false.obs;
  final RxBool isLoadingMoreSoldSplits = false.obs;
  final RxBool isSelling = false.obs;
  final RxSet<int> togglingSplitIds = <int>{}.obs;
  final RxInt landId = 0.obs;
  final RxString error = ''.obs;
  final RxInt selectedTab = 0.obs;
  final RxString taskFilter = 'All'.obs;

  final RxBool isCalendarView = false.obs;
  final Rx<CalendarFormat> calendarFormat = CalendarFormat.month.obs;
  final Rx<DateTime> focusedDay = DateTime.now().obs;
  final Rx<DateTime> selectedDay = DateTime.now().obs;
  final RxList<CrewTask> calendarTasks = <CrewTask>[].obs;
  final RxBool isLoadingCalendar = false.obs;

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

  /// Returns tasks filtered by the current taskFilter value.
  List<CrewTask> get filteredTasks {
    final all = tasks.value.results;
    if (taskFilter.value == 'All') return all;
    return all.where((t) => t.status == taskFilter.value).toList();
  }

  final Rx<CustomerListResponse> customers = Rx<CustomerListResponse>(
    CustomerListResponse(count: 0, results: []),
  );
  final RxMap<int, int?> sellCustomerValues = <int, int?>{}.obs;

  final RxMap<int, String> sellYieldValues = <int, String>{}.obs;
  final RxMap<int, String> sellRateValues = <int, String>{}.obs;
  final RxMap<int, String> sellAmountValues = <int, String>{}.obs;
  final RxMap<int, String> sellQualityValues = <int, String>{}.obs;

  @override
  void onInit() {
    super.onInit();
    landId.value = Get.arguments as int;
    loadData();
    loadDrawerTabs();
  }

  bool isDrawerTabVisible(int index) {
    final tabKey = switch (index) {
      1 => 'tasks',
      2 => 'consumption',
      3 => 'expenses',
      _ => null,
    };
    return tabKey == null || visibleDrawerTabs.contains(tabKey);
  }

  Future<void> loadDrawerTabs() async {
    try {
      final preferences = await _repository.getDrawerTabs();
      final selected = preferences['farm'];
      if (selected is! List) {
        throw const FormatException('Farm tab preferences are missing.');
      }
      visibleDrawerTabs.assignAll(_drawerTabKeys.where(selected.contains));
    } catch (error) {
      showError('Failed to retrieve farm tab visibility: $error');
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
      await _repository.saveDrawerTabs(drawer: 'farm', tabs: nextTabs);
    } catch (error) {
      visibleDrawerTabs.assignAll(previousTabs);
      selectedTab.value = previousSelectedTab;
      showError('Failed to save farm tab visibility: $error');
    } finally {
      isSavingDrawerTabs(false);
    }
  }

  void loadData() {
    fetchLandDetails();
    fetchCropSplits();
    fetchActivities();
    fetchTasks();
    fetchTransactions();
    fetchPendingSells();
    fetchSoldSplits();
    fetchCustomers();
    fetchConsumption();
  }

  Future<void> fetchLandDetails({bool showLoading = true}) async {
    try {
      if (showLoading) isLoading(true);
      error('');
      final result = await _repository.getLandDetails(landId.value);
      landDetails.value = result;
    } catch (e) {
      error(e.toString());
    } finally {
      if (showLoading) isLoading(false);
    }
  }

  /// Unified silent refresh for pull-to-refresh across all tabs.
  Future<void> refreshData() async {
    await Future.wait([
      fetchLandDetails(showLoading: false),
      fetchCropSplits(),
      fetchTasks(),
      fetchConsumption(),
      fetchTransactions(),
      fetchPendingSells(),
      fetchSoldSplits(),
      fetchCustomers(),
    ]);
  }

  Future<void> fetchCropSplits() async {
    try {
      final result = await _repository.getCropSplits(farmId: landId.value);
      cropSplits.value = result;
    } catch (_) {}
  }

  Future<void> fetchActivities() async {
    try {
      final result = await _repository.getActivities(farmId: landId.value);
      activities.value = result;
    } catch (_) {}
  }

  Future<void> fetchConsumption() async {
    try {
      final result = await _repository.getConsumption(farmId: landId.value);
      consumptions.value = result;
    } catch (_) {}
  }

  Future<void> loadMoreConsumptions() async {
    if (isLoadingMoreConsumptions.value || !consumptions.value.hasMore) return;
    isLoadingMoreConsumptions(true);
    try {
      final nextUrl = consumptions.value.next;
      if (nextUrl == null) return;
      final uri = Uri.parse(nextUrl);
      final page = int.tryParse(uri.queryParameters['page'] ?? '') ?? 1;
      final result = await _repository.getConsumption(
        farmId: landId.value,
        page: page,
      );
      consumptions.update((val) {
        if (val == null) return;
        consumptions.value = ConsumptionListResponse(
          count: result.count,
          next: result.next,
          previous: result.previous,
          results: [...val.results, ...result.results],
        );
      });
    } catch (_) {
    } finally {
      isLoadingMoreConsumptions(false);
    }
  }

  Future<void> fetchTasks() async {
    try {
      final result = await _repository.getTasks(farmId: landId.value);
      tasks.value = result;
    } catch (_) {}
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
          farmId: landId.value,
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
          taskFilter.value == 'All' || task.status == taskFilter.value;
      return inRange && passFilter;
    }).toList();
  }

  List<CrewTask> get selectedDayTasks => eventsForDay(selectedDay.value);

  Future<void> loadMoreActivities() async {
    if (isLoadingMoreActivities.value || !activities.value.hasMore) return;
    isLoadingMoreActivities(true);
    try {
      final nextUrl = activities.value.next;
      if (nextUrl == null) return;
      final uri = Uri.parse(nextUrl);
      final page = int.tryParse(uri.queryParameters['page'] ?? '') ?? 1;
      final result = await _repository.getActivities(
        farmId: landId.value,
        page: page,
      );
      activities.update((val) {
        if (val == null) return;
        activities.value = FarmActivityListResponse(
          count: result.count,
          next: result.next,
          previous: result.previous,
          results: [...val.results, ...result.results],
        );
      });
    } catch (_) {
    } finally {
      isLoadingMoreActivities(false);
    }
  }

  Future<void> loadMoreTasks() async {
    if (isLoadingMoreTasks.value || !tasks.value.hasMore) return;
    isLoadingMoreTasks(true);
    try {
      final nextUrl = tasks.value.next;
      if (nextUrl == null) return;
      final uri = Uri.parse(nextUrl);
      final page = int.tryParse(uri.queryParameters['page'] ?? '') ?? 1;
      final result = await _repository.getTasks(
        farmId: landId.value,
        page: page,
      );
      tasks.update((val) {
        if (val == null) return;
        tasks.value = CrewTaskListResponse(
          count: result.count,
          next: result.next,
          previous: result.previous,
          results: [...val.results, ...result.results],
        );
      });
    } catch (_) {
    } finally {
      isLoadingMoreTasks(false);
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

  Future<void> fetchTransactions() async {
    try {
      final result = await _repository.getTransactions(farmId: landId.value);
      transactions.value = result;
    } catch (_) {}
  }

  Future<void> fetchPendingSells() async {
    try {
      final result = await _repository.getPendingSells(farmId: landId.value);
      pendingSells.value = result;
    } catch (_) {}
  }

  Future<void> fetchSoldSplits() async {
    try {
      final result = await _repository.getCropSplits(
        farmId: landId.value,
        pageSize: 50,
        stage: 'Sold',
      );
      soldSplits.value = result;
    } catch (_) {}
  }

  Future<void> loadMoreSoldSplits() async {
    if (isLoadingMoreSoldSplits.value || !soldSplits.value.hasMore) return;
    isLoadingMoreSoldSplits(true);
    try {
      final nextUrl = soldSplits.value.next;
      if (nextUrl == null) return;
      final uri = Uri.parse(nextUrl);
      final page = int.tryParse(uri.queryParameters['page'] ?? '') ?? 1;
      final result = await _repository.getCropSplits(
        farmId: landId.value,
        page: page,
        pageSize: 50,
        stage: 'Sold',
      );
      soldSplits.update((val) {
        if (val == null) return;
        soldSplits.value = CropSplitListResponse(
          count: result.count,
          next: result.next,
          previous: result.previous,
          results: [...val.results, ...result.results],
        );
      });
    } catch (_) {
    } finally {
      isLoadingMoreSoldSplits(false);
    }
  }

  Future<void> fetchCustomers() async {
    try {
      final result = await _repository.getCustomers(pageSize: 100);
      customers.value = result;
    } catch (_) {}
  }

  static const _stageOrder = ['Sown', 'Vegetative', 'Flowering', 'Yield'];

  Future<void> nurtureCrop(int splitId) async {
    try {
      isSelling(true);
      final split = cropSplits.value.results.firstWhere((s) => s.id == splitId);
      final currentIndex = _stageOrder.indexWhere(
        (s) => s.toLowerCase() == split.stage.toLowerCase(),
      );

      if (currentIndex >= 0 && currentIndex < _stageOrder.length - 1) {
        final nextStage = _stageOrder[currentIndex + 1];
        await _repository.updateCropSplitStage(
          splitId: splitId,
          stage: nextStage,
        );
        showSuccess('Stage updated to $nextStage');
      }
      await fetchCropSplits();
    } catch (e) {
      showError('Failed: $e');
    } finally {
      isSelling(false);
    }
  }

  Future<void> toggleCropStatus(int splitId, {required bool activate}) async {
    if (togglingSplitIds.contains(splitId)) return;
    togglingSplitIds.add(splitId);
    try {
      if (landDetails.value.isInactive) {
        showError(
          "Farm '${landDetails.value.name}' is permanently inactive. "
          'It cannot be reactivated; records are view-only.',
        );
        return;
      }
      final split = cropSplits.value.results.firstWhereOrNull(
        (item) => item.id == splitId,
      );
      if (activate && split?.canReactivate != true) {
        showError(
          'This crop is permanently inactive and cannot be reactivated.',
        );
        return;
      }
      final data = await _repository.toggleCropStatus(
        splitId: splitId,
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
                  await toggleCropStatusConfirmed(splitId);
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
              'You have reached your active crop limit ($currentActive / $maxCrops). '
                  'Mark another crop as Inactive first.',
        );
        return;
      }
      if (data['success'] == true) {
        final newStage = data['new_stage']?.toString() ?? '';
        showSuccess(
          activate
              ? 'Crop activated in stage: $newStage'
              : 'Crop marked as Inactive',
        );
        await fetchCropSplits();
        await fetchLandDetails(showLoading: false);
      } else {
        showError(data['error']?.toString() ?? 'Failed to update crop status.');
      }
    } catch (e) {
      showError('Failed: $e');
    } finally {
      togglingSplitIds.remove(splitId);
    }
  }

  Future<void> toggleCropStatusConfirmed(int splitId) async {
    if (togglingSplitIds.contains(splitId)) return;
    togglingSplitIds.add(splitId);
    try {
      final data = await _repository.toggleCropStatus(
        splitId: splitId,
        activate: false,
        confirmInactive: true,
      );
      if (data['success'] == true) {
        showSuccess('Crop marked as Inactive');
        await fetchCropSplits();
        await fetchLandDetails(showLoading: false);
      } else {
        showError(data['error']?.toString() ?? 'Failed to update crop status.');
      }
    } catch (e) {
      showError('Failed: $e');
    } finally {
      togglingSplitIds.remove(splitId);
    }
  }

  Future<void> finalizeHarvest(int splitId) async {
    try {
      final yieldVal = double.tryParse(sellYieldValues[splitId] ?? '') ?? 0;
      final priceVal = double.tryParse(sellRateValues[splitId] ?? '') ?? 0;
      final quality = sellQualityValues[splitId] ?? '';
      final batch = {
        'yield': yieldVal,
        'price': priceVal,
        'saleValue': yieldVal * priceVal,
        'quality': quality,
        'unit': 'MT',
        'status': 'Ready',
      };
      final data = <String, dynamic>{
        'yield_tons': yieldVal.toString(),
        'price_per_mt': priceVal.toString(),
        'total_sale_value': (yieldVal * priceVal).toString(),
        'batches_json': [batch],
      };
      await _repository.finalizeHarvest(splitId: splitId, data: data);
      showSuccess('Harvest finalized successfully');
    } catch (_) {
    } finally {
      await fetchCropSplits();
    }
  }

  Future<void> sellCropSplit(int splitId) async {
    try {
      isSelling(true);
      pendingSells.value.results.firstWhere((s) => s.id == splitId);
      final yieldVal = double.tryParse(sellYieldValues[splitId] ?? '') ?? 0;
      final priceVal = double.tryParse(sellRateValues[splitId] ?? '') ?? 0;
      final totalVal = yieldVal * priceVal;
      final data = <String, dynamic>{
        'yield_tons': yieldVal.toString(),
        'price_per_mt': priceVal.toString(),
        'total_sale_value': totalVal.toStringAsFixed(2),
      };
      final customerId = sellCustomerValues[splitId];
      if (customerId != null) {
        final customer = customers.value.results.firstWhere(
          (c) => c.id == customerId,
        );
        data['customer_name'] = customer.name;
      }
      final amountReceived = sellAmountValues[splitId];
      if (amountReceived != null && amountReceived.isNotEmpty) {
        data['paid_amount'] = amountReceived;
      }
      await _repository.sellCropSplit(splitId: splitId, data: data);
      showSuccess('Crop sale completed successfully');
      await fetchPendingSells();
    } catch (e) {
      showError('Sale failed: $e');
    } finally {
      isSelling(false);
    }
  }

  Future<void> loadMoreTransactions() async {
    if (isLoadingMoreTransactions.value || !transactions.value.hasMore) return;
    isLoadingMoreTransactions(true);
    try {
      final nextUrl = transactions.value.next;
      if (nextUrl == null) return;
      final uri = Uri.parse(nextUrl);
      final page = int.tryParse(uri.queryParameters['page'] ?? '') ?? 1;
      final result = await _repository.getTransactions(
        farmId: landId.value,
        page: page,
      );
      transactions.update((val) {
        if (val == null) return;
        transactions.value = TransactionListResponse(
          count: result.count,
          next: result.next,
          previous: result.previous,
          results: [...val.results, ...result.results],
        );
      });
    } catch (_) {
    } finally {
      isLoadingMoreTransactions(false);
    }
  }

  Future<void> deleteCropSplit(int splitId) async {
    try {
      await _repository.deleteCropSplit(splitId);
      showSuccess('Crop split deleted successfully');
      await fetchCropSplits();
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
                  toggleCropStatus(splitId, activate: false);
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

  Future<void> deleteLandDetails(int landId) async {
    try {
      isLoading(true);
      error('');
      final result = await _repository.daleteLandDetails(landId);
      if (result['success'] == false && result['has_dependencies'] == true) {
        isLoading(false);
        Get.dialog(
          AlertDialog(
            title: const Text('Mark Farm as Inactive'),
            content: Text(
              result['error']?.toString() ??
                  'This farm has linked records and cannot be deleted.',
            ),
            actions: [
              TextButton(onPressed: Get.back, child: const Text('Cancel')),
              TextButton(
                onPressed: () {
                  Get.back();
                  deactivateLandDetails(landId);
                },
                child: const Text('Mark as Inactive'),
              ),
            ],
          ),
        );
        return;
      }
      if (result['success'] != true) {
        throw Exception(result['error']?.toString() ?? 'Failed to delete farm');
      }
      Get.back(result: true);
      showSuccess(result["message"]);
    } catch (e) {
      error(e.toString());
      showError(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      isLoading(false);
    }
  }

  Future<void> deactivateLandDetails(int landId) async {
    try {
      isLoading(true);
      final result = await _repository.daleteLandDetails(
        landId,
        setInactive: true,
      );
      if (result['success'] != true) {
        throw Exception(
          result['error']?.toString() ?? 'Failed to mark farm inactive',
        );
      }

      await fetchLandDetails(showLoading: false);
      showSuccess(result['message']?.toString() ?? 'Farm marked as Inactive');
    } catch (e) {
      showError(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      isLoading(false);
    }
  }

  Future<void> toggleLandStatus(int landId, {required bool activate}) async {
    if (activate) {
      showError('This farm is permanently inactive and cannot be reactivated.');
      return;
    }
    final land = landDetails.value;
    Get.dialog(
      AlertDialog(
        title: Text('Mark "${land.name}" as Inactive?'),
        content: const Text(
          'All crops on this farm will become Inactive (View-Only). '
          'Once inactive, the farm and its crops cannot be reactivated. '
          'Farm history remains intact.',
        ),
        actions: [
          TextButton(onPressed: Get.back, child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Get.back();
              toggleLandStatusConfirmed(landId);
            },
            child: const Text('Yes, Mark Inactive'),
          ),
        ],
      ),
    );
  }

  Future<void> toggleLandStatusConfirmed(
    int landId, {
    bool activate = false,
  }) async {
    if (activate) {
      showError('This farm is permanently inactive and cannot be reactivated.');
      return;
    }
    try {
      isLoading(true);
      final result = await _repository.daleteLandDetails(
        landId,
        setInactive: !activate,
        setActive: activate,
      );
      if (result['success'] != true) {
        if (result['limit_reached'] == true) {
          showError(
            result['error']?.toString() ??
                'Cannot reactivate farm due to package limits.',
          );
        } else {
          throw Exception(
            result['error']?.toString() ?? 'Failed to update farm status',
          );
        }
        return;
      }
      await fetchLandDetails(showLoading: false);
      showSuccess(
        result['message']?.toString() ??
            (activate ? 'Farm reactivated' : 'Farm marked as Inactive'),
      );
    } catch (e) {
      showError(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      isLoading(false);
    }
  }

  Future<void> deleteConsumption(int consumptionId) async {
    try {
      await _repository.deleteConsumption(consumptionId);
      showSuccess('Consumption deleted');
      await fetchConsumption();
    } catch (e) {
      showError('Failed to delete consumption');
    }
  }

  void viewOnMap(String? latitude, String? longitude) {
    final lat = double.tryParse(latitude ?? '') ?? 0.0;
    final lng = double.tryParse(longitude ?? '') ?? 0.0;
    if (lat != 0.0 && lng != 0.0) {
      Get.toNamed(
        Routes.locationViewer,
        arguments: {'latitude': lat, 'longitude': lng},
      );
    } else {
      showError('Location not available');
    }
  }
}
