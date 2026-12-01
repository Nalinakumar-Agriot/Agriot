import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../registration/model/dropdown_item.dart';
import '../repository/forming_repository.dart';
import '../../../../core/app_colors.dart';
import '../../../service/utils/pop_messages.dart';
import '../../../../core/quick_add_bottom_sheet.dart';
import '../../../../core/quick_add_utils.dart';

class CrewTaskController extends GetxController {
  final FormingRepository _repository = Get.find();

  final formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final startDateController = TextEditingController();
  final endDateController = TextEditingController();
  final startTimeController = TextEditingController();
  final endTimeController = TextEditingController();
  final totalHoursController = TextEditingController();
  final actualHoursController = TextEditingController();

  final Rx<AppDropdownItem?> selectedPriority = Rx<AppDropdownItem?>(null);
  final Rx<String?> selectedTimeline = Rx<String?>(null);
  final Rx<AppDropdownItem?> selectedSplit = Rx<AppDropdownItem?>(null);
  final Rx<AppDropdownItem?> selectedWorker = Rx<AppDropdownItem?>(null);
  final RxList<AppDropdownItem> selectedWorkers = <AppDropdownItem>[].obs;
  final Rx<AppDropdownItem?> selectedTaskCategory = Rx<AppDropdownItem?>(null);
  final Rx<AppDropdownItem?> selectedFarm = Rx<AppDropdownItem?>(null);
  final RxList<AppDropdownItem> splits = <AppDropdownItem>[].obs;
  final RxList<AppDropdownItem> workers = <AppDropdownItem>[].obs;
  final RxList<AppDropdownItem> taskCategories = <AppDropdownItem>[].obs;
  final RxList<AppDropdownItem> taskPriorities = <AppDropdownItem>[].obs;
  final RxList<AppDropdownItem> farms = <AppDropdownItem>[].obs;
  final RxBool isLoadingSplits = true.obs;
  final RxBool isLoadingWorkers = false.obs;
  final RxBool isLoadingCategories = true.obs;
  final RxBool isLoadingPriorities = true.obs;
  final RxBool isLoadingFarms = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxBool isEditMode = false.obs;
  final RxBool isDetailsLoaded = false.obs;
  final RxnInt editingTaskId = RxnInt(null);
  final Rx<String?> selectedStatus = Rx<String?>(null);
  final RxString recurrenceType = 'Single Day'.obs;
  final RxSet<DateTime> selectedDailyDates = <DateTime>{}.obs;
  final RxSet<int> selectedWeekdays = <int>{}.obs;

  static const statuses = ['Pending', 'In Progress', 'Completed', 'Scheduled'];
  static const timelines = ['Full Day', 'Half Day', '2 Days', '1 Week'];
  static const weekdayLabels = <int, String>{
    DateTime.sunday: 'Sunday',
    DateTime.monday: 'Monday',
    DateTime.tuesday: 'Tuesday',
    DateTime.wednesday: 'Wednesday',
    DateTime.thursday: 'Thursday',
    DateTime.friday: 'Friday',
    DateTime.saturday: 'Saturday',
  };

  // Blocks auto-calculation while task details are being filled in programmatically
  bool _isPopulatingSchedule = false;

  // Farm / crop passed in from the Farm Profile or Crop Profile screen
  final int? initialFarmId;
  final int? initialCropId;
  bool _initialSelectionDone = false;
  int _farmManagerDefaultsGeneration = 0;

  CrewTaskController({int? taskId, int? farmId, int? cropId})
    : initialFarmId = farmId,
      initialCropId = cropId {
    if (taskId != null) {
      isEditMode.value = true;
      editingTaskId.value = taskId;
    }
  }

  @override
  void onInit() {
    super.onInit();
    startDateController.addListener(_onScheduleChanged);
    endDateController.addListener(_onScheduleChanged);
    startTimeController.addListener(_onScheduleChanged);
    endTimeController.addListener(_onScheduleChanged);
    if (!isEditMode.value) _applyCreateDefaults();
    _loadAllData();
  }

  void _onScheduleChanged() {
    _pruneSelectedDailyDates();
    calculateTotalHours();
  }

  // Matches the add task modal defaults on manage_task.html
  void _applyCreateDefaults() {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    if (startDateController.text.isEmpty) startDateController.text = today;
    if (endDateController.text.isEmpty) endDateController.text = today;
    if (startTimeController.text.isEmpty) startTimeController.text = '09:00';
    if (endTimeController.text.isEmpty) endTimeController.text = '18:00';
    selectedDailyDates.add(_dateOnly(DateTime.now()));
    calculateTotalHours();
  }

  DateTime? get recurrenceStartDate =>
      DateTime.tryParse(startDateController.text.trim());
  DateTime? get recurrenceEndDate =>
      DateTime.tryParse(endDateController.text.trim());

  List<DateTime> get recurrenceDates {
    final start = recurrenceStartDate;
    final end = recurrenceEndDate;
    if (start == null || end == null || end.isBefore(start)) return const [];

    final dates = <DateTime>[];
    var current = _dateOnly(start);
    final last = _dateOnly(end);
    while (!current.isAfter(last)) {
      dates.add(current);
      current = current.add(const Duration(days: 1));
    }
    return dates;
  }

  List<DateTime> get sortedDailyDates {
    final dates = selectedDailyDates.toList()..sort();
    return dates;
  }

  List<DateTime> get weeklyTaskDates => recurrenceDates
      .where((date) => selectedWeekdays.contains(date.weekday))
      .toList();

  int get scheduledTaskCount => recurrenceType.value == 'Daily'
      ? selectedDailyDates.length
      : weeklyTaskDates.length;

  String get recurrencePreview {
    final dates = recurrenceType.value == 'Daily'
        ? sortedDailyDates
        : weeklyTaskDates;
    if (dates.isEmpty) return 'No dates selected';
    final labels = dates
        .take(12)
        .map((date) => DateFormat('dd MMM').format(date));
    final suffix = dates.length > 12 ? ' ...' : '';
    return '${labels.join(', ')}$suffix';
  }

  void setRecurrenceType(String? value) {
    if (value == null || isEditMode.value) return;
    recurrenceType.value = value;
    if (value == 'Daily' && selectedDailyDates.isEmpty) {
      selectedDailyDates.addAll(recurrenceDates);
    }
    calculateTotalHours();
  }

  void setDailyDates(Iterable<DateTime> dates) {
    selectedDailyDates
      ..clear()
      ..addAll(dates.map(_dateOnly));
    calculateTotalHours();
  }

  void toggleWeekday(int weekday, bool selected) {
    if (selected) {
      selectedWeekdays.add(weekday);
    } else {
      selectedWeekdays.remove(weekday);
    }
    calculateTotalHours();
  }

  void _pruneSelectedDailyDates() {
    if (selectedDailyDates.isEmpty) return;
    final datesInRange = recurrenceDates.toSet();
    final validDates = selectedDailyDates.where(datesInRange.contains).toList();
    selectedDailyDates
      ..clear()
      ..addAll(validDates);
  }

  static DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  /// The field is read-only and reflects the number of scheduled task dates.
  void calculateTotalHours() {
    if (_isPopulatingSchedule) return;

    final startDate = startDateController.text.trim();
    final endDate = endDateController.text.trim();
    final startTime = startTimeController.text.trim();
    final endTime = endTimeController.text.trim();

    if (startDate.isEmpty ||
        endDate.isEmpty ||
        startTime.isEmpty ||
        endTime.isEmpty) {
      totalHoursController.clear();
      return;
    }

    final dateStart = DateTime.tryParse(startDate);
    final dateEnd = DateTime.tryParse(endDate);
    final startMinutes = _timeToMinutes(startTime);
    final endMinutes = _timeToMinutes(endTime);
    if (dateStart == null ||
        dateEnd == null ||
        startMinutes == null ||
        endMinutes == null) {
      totalHoursController.clear();
      return;
    }

    // 1. Hours worked in a single day
    var dayMinutes = endMinutes - startMinutes;
    // End time before start time means the shift rolls over to the next morning
    if (dayMinutes < 0) dayMinutes += 24 * 60;
    if (dayMinutes < 0) dayMinutes = 0;
    final hoursPerDay = dayMinutes / 60.0;

    // Total hours follow the selected recurrence schedule.
    final scheduledDays = switch (recurrenceType.value) {
      'Daily' => selectedDailyDates.length,
      'Weekly' => weeklyTaskDates.length,
      _ => 1,
    };
    totalHoursController.text = (hoursPerDay * scheduledDays).toStringAsFixed(
      2,
    );
  }

  static int? _timeToMinutes(String value) {
    final match = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(value.trim());
    if (match == null) return null;
    final hour = int.tryParse(match.group(1)!);
    final minute = int.tryParse(match.group(2)!);
    if (hour == null || minute == null) return null;
    return hour * 60 + minute;
  }

  // TimeField comes back from the API as HH:MM:SS, the picker writes HH:MM
  static String _normalizeTime(String value) {
    final match = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(value.trim());
    if (match == null) return value;
    return '${match.group(1)!.padLeft(2, '0')}:${match.group(2)!}';
  }

  Future<void> _loadAllData() async {
    await Future.wait([
      loadTaskCategories(),
      loadTaskPriorities(),
      loadWorkers(),
      loadFarms(),
    ]);
    if (!isEditMode.value) await _applyInitialSelection();
  }

  /// Pre-selects the farm (and crop split) the task was opened from,
  /// e.g. "Add Task" on the Farm Profile or Crop Profile screen.
  Future<void> _applyInitialSelection() async {
    if (_initialSelectionDone) return;
    _initialSelectionDone = true;

    final farmId = initialFarmId;
    if (farmId == null || farmId <= 0) return;

    if (selectedFarm.value == null) {
      final farm = await _resolveFarm(farmId);
      if (farm != null) selectedFarm.value = farm;
    }

    await loadSplits(farmId);

    final cropId = initialCropId;
    if (cropId != null && cropId > 0 && selectedSplit.value == null) {
      final crop = splits.firstWhereOrNull((s) => s.id == cropId);
      if (crop != null) selectedSplit.value = crop;
    }
    await _applyFarmManagerDefaults(farmId);
  }

  /// Returns the item that lives inside [list] so DropdownButton keeps an
  /// identity match, adding it first when the list does not have it yet.
  AppDropdownItem _ensureItem(List<AppDropdownItem> list, int id, String name) {
    final existing = list.firstWhereOrNull((i) => i.id == id);
    if (existing != null) return existing;
    final item = AppDropdownItem(id: id, name: name);
    list.add(item);
    return item;
  }

  /// Resolves a farm into an item of [farms], calling the farm detail
  /// endpoint only when the farm is missing from the loaded list.
  Future<AppDropdownItem?> _resolveFarm(int farmId, {String name = ''}) async {
    final existing = farms.firstWhereOrNull((f) => f.id == farmId);
    if (existing != null) return existing;
    var resolvedName = name;
    if (resolvedName.isEmpty) {
      try {
        resolvedName = (await _repository.getLandDetails(farmId)).name;
      } catch (_) {
        return null;
      }
    }
    if (resolvedName.isEmpty) return null;
    return _ensureItem(farms, farmId, resolvedName);
  }

  @override
  void onClose() {
    titleController.dispose();
    descriptionController.dispose();
    startDateController.dispose();
    endDateController.dispose();
    startTimeController.dispose();
    endTimeController.dispose();
    totalHoursController.dispose();
    actualHoursController.dispose();
    super.onClose();
  }

  Future<void> loadSplits(int farmId) async {
    isLoadingSplits(true);
    try {
      final result = await _repository.getCropSplits(
        farmId: farmId,
        pageSize: 100,
      );
      splits.assignAll(
        result.results.map((s) => AppDropdownItem(id: s.id, name: s.cropName)),
      );
    } catch (_) {
    } finally {
      isLoadingSplits(false);
    }
  }

  Future<void> onFarmChanged(AppDropdownItem? farm) async {
    selectedFarm.value = farm;
    selectedSplit.value = null;
    splits.clear();
    if (farm != null && farm.id > 0) {
      selectedWorkers.clear();
      await Future.wait([
        loadSplits(farm.id),
        _applyFarmManagerDefaults(farm.id),
      ]);
    } else {
      _farmManagerDefaultsGeneration++;
      selectedWorkers.clear();
    }
  }

  Future<void> _applyFarmManagerDefaults(int farmId) async {
    if (isEditMode.value || farmId <= 0) return;
    final generation = ++_farmManagerDefaultsGeneration;

    try {
      final farmDetails = await _repository.getFarmDetailJson(farmId);
      final rawManagers = farmDetails['managers'];
      final managerIds = <int>{};
      if (rawManagers is Iterable) {
        for (final manager in rawManagers) {
          final value = manager is Map
              ? manager['id'] ?? manager['pk']
              : manager;
          final id = int.tryParse(value?.toString() ?? '');
          if (id != null && id > 0) managerIds.add(id);
        }
      }
      if (managerIds.isEmpty) {
        final createdByStaff = int.tryParse(
          farmDetails['created_by_staff']?.toString() ?? '',
        );
        if (createdByStaff != null && createdByStaff > 0) {
          managerIds.add(createdByStaff);
        }
      }

      final managers = await _repository.getFarmManagers();
      if (generation != _farmManagerDefaultsGeneration ||
          selectedFarm.value?.id != farmId) {
        return;
      }
      selectedWorkers.assignAll(
        managers.where((manager) => managerIds.contains(manager.id)),
      );
    } catch (_) {
      if (generation == _farmManagerDefaultsGeneration &&
          selectedFarm.value?.id == farmId) {
        showWarning('Could not load the farm managers for task assignment.');
      }
    }
  }

  Future<void> loadWorkers() async {
    isLoadingWorkers(true);
    try {
      final users = await _repository.getUsers();
      workers.assignAll(
        users.map(
          (u) => AppDropdownItem(
            id: u['id'] as int,
            name: u['full_name'] ?? u['name'] ?? 'Worker ${u['id']}',
          ),
        ),
      );
    } catch (_) {
    } finally {
      isLoadingWorkers(false);
    }
  }

  Future<void> loadFarms() async {
    isLoadingFarms(true);
    try {
      final response = await _repository.getActiveFarms();
      farms.assignAll(
        response.results.map((l) => AppDropdownItem(id: l.id, name: l.name)),
      );
    } catch (_) {
    } finally {
      isLoadingFarms(false);
    }
  }

  Future<void> loadTaskCategories() async {
    isLoadingCategories(true);
    try {
      final cats = await _repository.getTaskCategories();
      taskCategories.assignAll(cats);
    } catch (_) {
    } finally {
      isLoadingCategories(false);
    }
  }

  Future<void> loadTaskPriorities() async {
    isLoadingPriorities(true);
    try {
      final pris = await _repository.getTaskPriorities();
      taskPriorities.assignAll(pris);
    } catch (_) {
    } finally {
      isLoadingPriorities(false);
    }
  }

  Future<void> loadTaskDetails(int taskId) async {
    isDetailsLoaded.value = true;
    try {
      final task = await _repository.getTaskDetails(taskId);
      titleController.text = task.title;
      descriptionController.text = task.description;
      selectedStatus.value = task.status;
      selectedTimeline.value = task.workTimeline;

      if (task.taskCategory != null) {
        final match = taskCategories.firstWhereOrNull(
          (c) => c.id == task.taskCategory,
        );
        if (match != null) {
          selectedTaskCategory.value = match;
        } else {
          selectedTaskCategory.value = AppDropdownItem(
            id: task.taskCategory!,
            name: task.taskCategoryName ?? '',
          );
        }
      }

      if (task.priorityLevel != null) {
        final match = taskPriorities.firstWhereOrNull(
          (p) => p.id == task.priorityLevel,
        );
        if (match != null) {
          selectedPriority.value = match;
        } else {
          selectedPriority.value = AppDropdownItem(
            id: task.priorityLevel!,
            name: task.priority,
          );
        }
      } else if (task.priority.isNotEmpty) {
        final match = taskPriorities.firstWhereOrNull(
          (p) => p.name == task.priority,
        );
        if (match != null) {
          selectedPriority.value = match;
        } else {
          selectedPriority.value = AppDropdownItem(id: 0, name: task.priority);
        }
      }

      if (task.farm > 0) {
        final farm = await _resolveFarm(task.farm, name: task.farmName);
        if (farm != null) selectedFarm.value = farm;
        await loadSplits(task.farm);
      }
      if (task.associatedSplit != null) {
        selectedSplit.value = _ensureItem(
          splits,
          task.associatedSplit!,
          task.cropName ?? '',
        );
      }
      if (task.assignedWorkers != null && task.assignedWorkers!.isNotEmpty) {
        for (final wid in task.assignedWorkers!) {
          final match = workers.firstWhereOrNull((w) => w.id == wid);
          if (match != null && !selectedWorkers.contains(match)) {
            selectedWorkers.add(match);
          }
        }
      } else if (task.assignedWorker != null) {
        final match = workers.firstWhereOrNull(
          (w) => w.id == task.assignedWorker,
        );
        if (match != null && !selectedWorkers.contains(match)) {
          selectedWorkers.add(match);
        }
      }
      // Keep the saved total_hours until the user touches the schedule,
      // exactly like the read-only field in the web edit modal.
      _isPopulatingSchedule = true;
      if (task.startDate != null) startDateController.text = task.startDate!;
      if (task.endDate != null) endDateController.text = task.endDate!;
      if (task.startTime != null && task.startTime!.isNotEmpty) {
        startTimeController.text = _normalizeTime(task.startTime!);
      }
      if (task.endTime != null && task.endTime!.isNotEmpty) {
        endTimeController.text = _normalizeTime(task.endTime!);
      }
      if (task.totalHours != null) {
        totalHoursController.text = task.totalHours!.toStringAsFixed(2);
      }
      if (task.actualHours != null) {
        actualHoursController.text = task.actualHours!.toString();
      }
      _isPopulatingSchedule = false;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load task details',
        backgroundColor: const Color(0xFFBA1A1A),
        colorText: Colors.white,
      );
    }
  }

  void showQuickAddCategory() {
    _showDropdownQuickAdd(
      title: 'Task Category',
      hint: 'Irrigation, Weeding, Spraying',
      items: taskCategories,
      selectedItem: selectedTaskCategory,
      submit: _repository.quickAddTaskCategory,
      idKey: 'task_category_id',
    );
  }

  void showQuickAddPriority() {
    _showDropdownQuickAdd(
      title: 'Priority Level',
      hint: 'Critical, Urgent',
      items: taskPriorities,
      selectedItem: selectedPriority,
      submit: _repository.quickAddTaskPriority,
      idKey: 'task_priority_id',
    );
  }

  void _showDropdownQuickAdd({
    required String title,
    required String hint,
    required RxList<AppDropdownItem> items,
    required Rx<AppDropdownItem?> selectedItem,
    required Future<Map<String, dynamic>> Function(String name) submit,
    required String idKey,
  }) {
    showQuickAddBottomSheet(
      title: title,
      hint: hint,
      existingItems: items.map((item) => item.name).toList(),
      onSubmit: (name) async {
        final data = await submit(name);
        if (data['success'] != true) {
          showError(data['error']?.toString() ?? 'Failed to add $title');
          return null;
        }

        final savedName = data['name']?.toString() ?? name;
        final existing = items.firstWhereOrNull(
          (item) =>
              normalizeQuickAddName(item.name) ==
              normalizeQuickAddName(savedName),
        );
        final id = int.tryParse(data[idKey]?.toString() ?? '');
        final item =
            existing ??
            (id == null || id <= 0
                ? null
                : items.firstWhereOrNull((item) => item.id == id) ??
                      AppDropdownItem(id: id, name: savedName));
        if (item == null) {
          showError('The $title was saved, but its ID was invalid.');
          return null;
        }
        if (!items.any((existing) => existing.id == item.id)) {
          items.add(item);
        }
        selectedItem.value = item;
        return item.name;
      },
      onSelect: (name) async {
        final item = items.firstWhereOrNull(
          (option) =>
              normalizeQuickAddName(option.name) == normalizeQuickAddName(name),
        );
        if (item == null) return null;
        selectedItem.value = item;
        return item.name;
      },
    );
  }

  Future<void> submit(int farmId) async {
    if (!formKey.currentState!.validate()) return;
    if (recurrenceType.value == 'Daily' && selectedDailyDates.isEmpty) {
      showWarning('Select at least one date for the recurring task');
      return;
    }
    if (recurrenceType.value == 'Weekly' &&
        (selectedWeekdays.isEmpty || weeklyTaskDates.isEmpty)) {
      showWarning('Select at least one weekday in the date range');
      return;
    }

    isSubmitting(true);
    try {
      final effectiveFarmId = selectedFarm.value?.id ?? farmId;

      final data = <String, dynamic>{
        'title': titleController.text.trim(),
        'description': descriptionController.text.trim(),
        'work_timeline': selectedTimeline.value ?? 'Full Day',
        'farm': effectiveFarmId,
      };

      if (selectedPriority.value != null && selectedPriority.value!.id > 0) {
        data['priority_level'] = selectedPriority.value!.id;
        data['priority'] = selectedPriority.value!.name;
      } else {
        data['priority'] = selectedPriority.value?.name ?? 'Medium Priority';
      }

      if (selectedSplit.value != null) {
        data['associated_split'] = selectedSplit.value!.id;
      }
      if (selectedTaskCategory.value != null) {
        data['task_category'] = selectedTaskCategory.value!.id;
      }
      final workerIds = selectedWorkers.map((w) => w.id).toList();
      data['assigned_workers'] = workerIds;
      data['assigned_worker'] = workerIds.isNotEmpty ? workerIds.first : null;
      if (selectedStatus.value != null) data['status'] = selectedStatus.value;
      if (startDateController.text.isNotEmpty) {
        data['start_date'] = startDateController.text.trim();
      }
      if (endDateController.text.isNotEmpty) {
        data['end_date'] = endDateController.text.trim();
      }
      if (startTimeController.text.isNotEmpty) {
        data['start_time'] = startTimeController.text.trim();
      }
      if (endTimeController.text.isNotEmpty) {
        data['end_time'] = endTimeController.text.trim();
      }
      if (totalHoursController.text.isNotEmpty) {
        data['total_hours'] = double.tryParse(totalHoursController.text.trim());
      }
      if (actualHoursController.text.isNotEmpty) {
        data['actual_hours'] = double.tryParse(
          actualHoursController.text.trim(),
        );
      }

      if (isEditMode.value && editingTaskId.value != null) {
        await _repository.updateTask(taskId: editingTaskId.value!, data: data);
        Get.back(result: true);
        Get.snackbar(
          'Success',
          'Task updated successfully',
          backgroundColor: AppColors.primary,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        await _repository.createTask(
          farmId: effectiveFarmId,
          title: titleController.text.trim(),
          description: descriptionController.text.trim(),
          priority: data['priority'] as String,
          workTimeline: selectedTimeline.value ?? 'Full Day',
          associatedSplit: selectedSplit.value?.id,
          assignedWorker: workerIds.isNotEmpty ? workerIds.first : null,
          assignedWorkers: workerIds.isNotEmpty ? workerIds : null,
          taskCategory: selectedTaskCategory.value?.id,
          startDate: startDateController.text.trim().isNotEmpty
              ? startDateController.text.trim()
              : null,
          endDate: endDateController.text.trim().isNotEmpty
              ? endDateController.text.trim()
              : null,
          startTime: startTimeController.text.trim().isNotEmpty
              ? startTimeController.text.trim()
              : null,
          endTime: endTimeController.text.trim().isNotEmpty
              ? endTimeController.text.trim()
              : null,
          totalHours: totalHoursController.text.trim().isNotEmpty
              ? double.tryParse(totalHoursController.text.trim())
              : null,
          actualHours: actualHoursController.text.trim().isNotEmpty
              ? double.tryParse(actualHoursController.text.trim())
              : null,
          recurrenceType: recurrenceType.value,
          selectedDates: recurrenceType.value == 'Daily'
              ? sortedDailyDates
                    .map((date) => DateFormat('yyyy-MM-dd').format(date))
                    .toList()
              : null,
          selectedWeekdays: recurrenceType.value == 'Weekly'
              ? selectedWeekdays.map((weekday) => weekday - 1).toList()
              : null,
        );
        Get.back(result: true);
        Get.snackbar(
          'Success',
          'Task created successfully',
          backgroundColor: AppColors.primary,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString().replaceFirst('Exception: ', ''),
        backgroundColor: const Color(0xFFBA1A1A),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSubmitting(false);
    }
  }
}
