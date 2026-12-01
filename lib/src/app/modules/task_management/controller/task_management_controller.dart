import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../../core/app_colors.dart';
import '../../forming/repository/forming_repository.dart';
import '../../forming/model/crop_split_model.dart';
import '../../manager/model/staff_model.dart';
import '../../manager/repository/staff_repository.dart';
import '../model/farm_model.dart';
import '../model/task_model.dart';
import '../repository/task_repository.dart';

class TaskManagementController extends GetxController {
  final tasks = <TaskModel>[].obs;
  final farms = <FarmModel>[].obs;
  final employees = <StaffModel>[].obs;

  final selectedTab = 0.obs;
  final statusFilter = 'All'.obs;
  final priorityFilter = 'All'.obs;
  final farmFilter = 'All'.obs;
  final workerFilter = 'All'.obs;

  final isLoading = false.obs;
  final isLoadingFarms = false.obs;
  final farmLoadError = ''.obs;
  final isLoadingMore = false.obs;
  final totalCount = 0.obs;
  final hasMore = false.obs;

  final isSearchOpen = false.obs;
  final searchQuery = ''.obs;
  final searchController = TextEditingController();
  Timer? _searchDebounce;

  final isCalendarView = false.obs;
  final calendarFormat = CalendarFormat.month.obs;
  final focusedDay = DateTime.now().obs;
  final selectedDay = DateTime.now().obs;
  final calendarTasks = <TaskModel>[].obs;
  final isLoadingCalendar = false.obs;

  final categories = <TaskCategory>[].obs;
  final priorities = <TaskPriority>[].obs;
  final isLoadingCategories = false.obs;
  final isLoadingPriorities = false.obs;
  final isLoadingEmployees = false.obs;
  final employeeLoadError = ''.obs;
  final RxnInt selectedCropSplitId = RxnInt();
  final RxnInt selectedWorkerId = RxnInt();
  final Rxn<DateTime> dateFrom = Rxn<DateTime>();
  final Rxn<DateTime> dateTo = Rxn<DateTime>();
  final taskTypeFilter = 'all'.obs;

  late final TaskRepository _taskRepository;
  late final FormingRepository _formingRepository;
  late final StaffRepository _staffRepository;

  static const int pageSize = 20;
  int _currentPage = 1;
  int? _selectedFarmId;

  int? get selectedFarmId => _selectedFarmId;

  @override
  void onInit() {
    _taskRepository = TaskRepository();
    _formingRepository = FormingRepository();
    _staffRepository = StaffRepository();
    loadFarms();
    loadEmployees();
    loadTasks();
    loadCategories();
    loadPriorities();
    super.onInit();
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    searchController.dispose();
    super.onClose();
  }

  List<String> get _tabStatuses {
    switch (selectedTab.value) {
      case 1:
        return ['Pending', 'In Progress'];
      case 2:
        return ['Scheduled'];
      case 3:
        return ['Completed'];
      default:
        return const [];
    }
  }

  String? get _statusParam =>
      statusFilter.value != 'All' ? statusFilter.value : null;
  String? get _priorityParam =>
      priorityFilter.value != 'All' ? priorityFilter.value : null;
  List<String>? get _tabStatusesParam =>
      _tabStatuses.isEmpty ? null : _tabStatuses;
  String? get _taskTypeParam =>
      taskTypeFilter.value == 'all' ? null : taskTypeFilter.value;

  String? _formatDate(DateTime? date) =>
      date == null ? null : DateFormat('yyyy-MM-dd').format(date);

  Future<void> loadFarms() async {
    isLoadingFarms(true);
    farmLoadError.value = '';
    try {
      final response = await _formingRepository.getActiveFarms();
      farms.value = response.results
          .map((land) => FarmModel(id: land.id, landName: land.name))
          .toList();
    } catch (_) {
      farms.value = [];
      farmLoadError.value = 'Could not load farms.';
    } finally {
      isLoadingFarms(false);
    }
  }

  Future<void> loadEmployees() async {
    isLoadingEmployees(true);
    employeeLoadError.value = '';
    try {
      final response = await _staffRepository.getStaff(pageSize: 100);
      employees.assignAll(response.results);
    } catch (_) {
      employees.clear();
      employeeLoadError.value = 'Could not load employees.';
    } finally {
      isLoadingEmployees(false);
    }
  }

  Future<List<CropSplitModel>> loadCropOptions(int farmId) async {
    final response = await _formingRepository.getCropSplits(
      farmId: farmId,
      pageSize: 100,
    );
    return response.results;
  }

  Future<void> ensureFilterOptions() async {
    await Future.wait([loadFarms(), loadEmployees()]);
  }

  Future<void> loadTasks() async {
    isLoading(true);
    _currentPage = 1;
    try {
      final response = await _taskRepository.getTasks(
        farmId: _selectedFarmId,
        cropSplitId: selectedCropSplitId.value,
        status: _statusParam,
        statuses: _tabStatusesParam,
        priority: _priorityParam,
        workerId: selectedWorkerId.value,
        taskType: _taskTypeParam,
        dateFrom: _formatDate(dateFrom.value),
        dateTo: _formatDate(dateTo.value),
        search: searchQuery.value,
        page: 1,
        pageSize: pageSize,
      );
      tasks.value = response.results
          .map((t) => TaskModel.fromCrewTask(t))
          .toList();
      totalCount.value = response.count;
      hasMore.value = response.hasMore;
    } catch (_) {
      tasks.value = [];
      hasMore.value = false;
    } finally {
      isLoading(false);
    }
  }

  Future<void> loadMoreTasks() async {
    if (!hasMore.value || isLoadingMore.value || isLoading.value) return;
    isLoadingMore(true);
    try {
      final response = await _taskRepository.getTasks(
        farmId: _selectedFarmId,
        cropSplitId: selectedCropSplitId.value,
        status: _statusParam,
        statuses: _tabStatusesParam,
        priority: _priorityParam,
        workerId: selectedWorkerId.value,
        taskType: _taskTypeParam,
        dateFrom: _formatDate(dateFrom.value),
        dateTo: _formatDate(dateTo.value),
        search: searchQuery.value,
        page: _currentPage + 1,
        pageSize: pageSize,
      );
      if (response.results.isNotEmpty) {
        final existingIds = tasks.map((task) => task.id).toSet();
        final newTasks = response.results
            .map((t) => TaskModel.fromCrewTask(t))
            .where((task) => existingIds.add(task.id))
            .toList();
        tasks.addAll(newTasks);
        _currentPage++;
      }
      hasMore.value = response.hasMore;
    } catch (_) {
      // Keep already-loaded items on failure.
    } finally {
      isLoadingMore(false);
    }
  }

  void applyFilters(String query) {
    searchQuery.value = query;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), _reload);
  }

  void openSearch() {
    isSearchOpen.value = true;
  }

  void closeSearch() {
    isSearchOpen.value = false;
    searchController.clear();
    if (searchQuery.value.isNotEmpty) applyFilters('');
  }

  void clearAllFilters() {
    searchQuery.value = '';
    searchController.clear();
    isSearchOpen.value = false;
    statusFilter.value = 'All';
    priorityFilter.value = 'All';
    farmFilter.value = 'All';
    workerFilter.value = 'All';
    _selectedFarmId = null;
    selectedCropSplitId.value = null;
    selectedWorkerId.value = null;
    dateFrom.value = null;
    dateTo.value = null;
    taskTypeFilter.value = 'all';
    if (selectedTab.value != 0) {
      changeTab(0);
    } else {
      _reload();
    }
  }

  void _reload() {
    loadTasks();
    if (isCalendarView.value) {
      loadTasksForMonth();
    }
  }

  Future<void> loadTasksForMonth([DateTime? month]) async {
    final base = month ?? focusedDay.value;
    final first = DateTime(base.year, base.month, 1);
    final last = DateTime(base.year, base.month + 1, 0);
    final dateFormat = DateFormat('yyyy-MM-dd');
    final requestedStart = dateFrom.value;
    final requestedEnd = dateTo.value;
    final rangeStart = requestedStart != null && requestedStart.isAfter(first)
        ? requestedStart
        : first;
    final rangeEnd = requestedEnd != null && requestedEnd.isBefore(last)
        ? requestedEnd
        : last;
    if (rangeStart.isAfter(rangeEnd)) {
      calendarTasks.clear();
      isLoadingCalendar(false);
      return;
    }
    isLoadingCalendar(true);
    try {
      final results = <TaskModel>[];
      var page = 1;
      while (page <= 10) {
        final response = await _taskRepository.getTasks(
          farmId: _selectedFarmId,
          cropSplitId: selectedCropSplitId.value,
          status: _statusParam,
          statuses: _tabStatusesParam,
          priority: _priorityParam,
          workerId: selectedWorkerId.value,
          taskType: _taskTypeParam,
          search: searchQuery.value,
          dateFrom: dateFormat.format(rangeStart),
          dateTo: dateFormat.format(rangeEnd),
          page: page,
        );
        results.addAll(response.results.map((t) => TaskModel.fromCrewTask(t)));
        if (!response.hasMore) break;
        page++;
      }
      calendarTasks.value = results;
    } catch (_) {
      calendarTasks.value = [];
    } finally {
      isLoadingCalendar(false);
    }
  }

  void setViewMode({required bool calendar}) {
    if (isCalendarView.value == calendar) return;
    isCalendarView.value = calendar;
    if (calendar) {
      loadTasksForMonth();
    } else {
      loadTasks();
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

  ({DateTime start, DateTime end})? _taskSpan(TaskModel task) {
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

  List<TaskModel> eventsForDay(DateTime day) {
    final target = DateTime(day.year, day.month, day.day);
    return calendarTasks.where((task) {
      final span = _taskSpan(task);
      if (span == null) return false;
      return !target.isBefore(span.start) && !target.isAfter(span.end);
    }).toList();
  }

  List<TaskModel> get selectedDayTasks => eventsForDay(selectedDay.value);

  Future<void> refreshCurrentView() async {
    if (isCalendarView.value) {
      await loadTasksForMonth();
    } else {
      await loadTasks();
    }
  }

  Future<void> loadCategories() async {
    isLoadingCategories(true);
    try {
      categories.value = await _taskRepository.getTaskCategories();
    } catch (_) {
      categories.value = [];
    } finally {
      isLoadingCategories(false);
    }
  }

  Future<void> loadPriorities() async {
    isLoadingPriorities(true);
    try {
      priorities.value = await _taskRepository.getTaskPriorities();
    } catch (_) {
      priorities.value = [];
    } finally {
      isLoadingPriorities(false);
    }
  }

  void onFarmFilterChanged(String farmName) {
    farmFilter.value = farmName;
    if (farmName == 'All') {
      _selectedFarmId = null;
    } else {
      final found = farms.firstWhereOrNull((f) => f.landName == farmName);
      _selectedFarmId = found?.id;
    }
    selectedCropSplitId.value = null;
    _reload();
  }

  void onStatusFilterChanged(String status) {
    statusFilter.value = status;
    _reload();
  }

  void onPriorityFilterChanged(String priority) {
    priorityFilter.value = priority;
    _reload();
  }

  void onWorkerFilterChanged(String workerName) {
    workerFilter.value = workerName;
    selectedWorkerId.value = employees
        .firstWhereOrNull((employee) => employee.name == workerName)
        ?.id;
    _reload();
  }

  List<String> get statuses => [
    'All',
    'Pending',
    'In Progress',
    'Completed',
    'Scheduled',
  ];
  List<String> get priorityLabels => ['All', 'High', 'Medium', 'Low'];
  List<String> get farmNames => ['All', ...farms.map((f) => f.landName)];

  bool get hasActiveFilters =>
      statusFilter.value != 'All' ||
      priorityFilter.value != 'All' ||
      farmFilter.value != 'All' ||
      workerFilter.value != 'All' ||
      selectedCropSplitId.value != null ||
      dateFrom.value != null ||
      dateTo.value != null ||
      taskTypeFilter.value != 'all' ||
      selectedTab.value != 0;

  int get activeFilterCount => [
    _selectedFarmId,
    selectedCropSplitId.value,
    selectedWorkerId.value,
    dateFrom.value,
    dateTo.value,
    if (taskTypeFilter.value != 'all') true,
  ].where((value) => value != null).length;

  void applyTaskFilters({
    int? farmId,
    int? cropSplitId,
    int? workerId,
    DateTime? fromDate,
    DateTime? toDate,
    required String taskType,
  }) {
    _selectedFarmId = farmId;
    selectedCropSplitId.value = cropSplitId;
    selectedWorkerId.value = workerId;
    dateFrom.value = fromDate;
    dateTo.value = toDate;
    taskTypeFilter.value = taskType;
    farmFilter.value =
        farms.firstWhereOrNull((farm) => farm.id == farmId)?.landName ?? 'All';
    workerFilter.value =
        employees.firstWhereOrNull((employee) => employee.id == workerId)?.name ??
        'All';
    _reload();
  }

  void changeTab(int index) {
    if (selectedTab.value == index) return;
    selectedTab.value = index;
    _reload();
  }

  Future<void> deleteTask(String id) async {
    final taskId = int.tryParse(id);
    if (taskId == null) return;
    final task =
        tasks.firstWhereOrNull((t) => t.id == id) ??
        calendarTasks.firstWhereOrNull((t) => t.id == id);
    // Completed tasks are final: block delete even if invoked programmatically.
    if (task?.status == 'Completed') return;
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Task'),
        content: Text(
          'Are you sure you want to delete "${task?.title ?? 'this task'}"?\n\n'
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _taskRepository.deleteTask(taskId);
      tasks.removeWhere((t) => t.id == id);
      calendarTasks.removeWhere((t) => t.id == id);
      if (totalCount.value > 0) totalCount.value--;
      Get.snackbar(
        'Success',
        'Task deleted successfully',
        backgroundColor: AppColors.success,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString().replaceFirst('Exception: ', ''),
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void addTask(TaskModel task) {
    tasks.insert(0, task);
    totalCount.value++;
    if (isCalendarView.value) {
      loadTasksForMonth();
    }
  }

  Future<void> markTaskCompleted(int taskId, String status) async {
    await _taskRepository.updateTaskStatus(taskId: taskId, status: status);
    await refreshCurrentView();
  }
}
