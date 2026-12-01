import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:argiot/src/app/widgets/custom_app_bar.dart';
import 'package:argiot/src/app/widgets/searchable_dropdown.dart';
import '../../../../../core/app_colors.dart';
import '../../../../../core/quick_add_utils.dart';
import '../../../../widgets/inputfiled_lable_text.dart';
import '../../model/farm_model.dart';
import '../../model/task_model.dart';
import '../../controller/task_management_controller.dart';
import '../../repository/task_repository.dart';
import '../../../manager/model/staff_model.dart';
import '../../../manager/repository/staff_repository.dart';
import '../../../forming/model/crop_split_model.dart';

class AddTaskView extends StatefulWidget {
  const AddTaskView({super.key});

  @override
  State<AddTaskView> createState() => _AddTaskViewState();
}

class _AddTaskViewState extends State<AddTaskView> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _actualHoursController = TextEditingController();
  final _totalHoursController = TextEditingController();
  final _taskController = Get.find<TaskManagementController>();
  final _taskRepo = TaskRepository();
  final _staffRepo = StaffRepository();

  int? _selectedCategoryId;
  int? _selectedPriorityId;
  String _selectedPriorityLabel = '';
  String _selectedTimeline = 'Full Day';
  FarmModel? _selectedFarm;
  CropSplitModel? _selectedSplit;
  final List<StaffModel> _selectedWorkers = [];
  bool _isSubmitting = false;

  TaskModel? _editingTask;
  bool get _isEditMode => _editingTask != null;

  DateTime? _startDate;
  DateTime? _endDate;
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 18, minute: 0);
  String _recurrenceType = 'Single Day';
  final Set<DateTime> _selectedDailyDates = <DateTime>{};
  final Set<int> _selectedWeekdays = <int>{};
  static const _weekdayLabels = <int, String>{
    DateTime.sunday: 'Sunday',
    DateTime.monday: 'Monday',
    DateTime.tuesday: 'Tuesday',
    DateTime.wednesday: 'Wednesday',
    DateTime.thursday: 'Thursday',
    DateTime.friday: 'Friday',
    DateTime.saturday: 'Saturday',
  };

  final _splits = <CropSplitModel>[].obs;
  final _workers = <StaffModel>[].obs;
  final _isLoadingSplits = false.obs;
  final _isLoadingWorkers = false.obs;

  final _titleError = RxString('');
  final _farmError = RxString('');
  final _cropError = RxString('');
  final _startDateError = RxString('');
  final _endDateError = RxString('');
  final _startTimeError = RxString('');
  final _endTimeError = RxString('');

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    if (args is TaskModel) {
      _editingTask = args;
      _prefillFromTask(args);
    } else {
      _initDates();
      _initPriority();
    }
    _loadWorkers();
  }

  void _initDates() {
    final now = DateTime.now();
    _startDate = now;
    _endDate = now;
    _startDateController.text = DateFormat('yyyy-MM-dd').format(now);
    _endDateController.text = DateFormat('yyyy-MM-dd').format(now);
    _startTimeController.text = '09:00';
    _endTimeController.text = '18:00';
    _selectedDailyDates.add(DateTime(now.year, now.month, now.day));
    _calculateTotalHours();
  }

  final _startDateController = TextEditingController();
  final _endDateController = TextEditingController();
  final _startTimeController = TextEditingController();
  final _endTimeController = TextEditingController();

  void _initPriority() {
    final priorities = _taskController.priorities;
    if (priorities.isNotEmpty) {
      final medium = priorities.firstWhereOrNull(
        (p) => p.name.toLowerCase().contains('medium'),
      );
      if (medium != null) {
        _selectedPriorityId = medium.id;
        _selectedPriorityLabel = medium.name;
      }
    }
  }

  DateTime? _parseDate(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  String? _hhmm(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    return raw.length >= 5 ? raw.substring(0, 5) : raw;
  }

  Future<void> _waitForControllerData() async {
    final deadline = DateTime.now().add(const Duration(seconds: 3));
    while (DateTime.now().isBefore(deadline)) {
      if (_taskController.farms.isNotEmpty &&
          _taskController.categories.isNotEmpty &&
          _taskController.priorities.isNotEmpty) {
        return;
      }
      await Future.delayed(const Duration(milliseconds: 150));
    }
  }

  Future<void> _prefillFromTask(TaskModel task) async {
    _titleController.text = task.title;
    _descController.text = task.description;
    _selectedTimeline = task.workTimeline.isNotEmpty
        ? task.workTimeline
        : 'Full Day';
    if (task.actualHours != null) {
      _actualHoursController.text = task.actualHours!.toStringAsFixed(
        task.actualHours! % 1 == 0 ? 0 : 2,
      );
    }

    _startDate =
        _parseDate(task.startDate) ??
        _parseDate(task.taskDate) ??
        DateTime.now();
    _endDate = _parseDate(task.endDate) ?? _startDate;
    _startDateController.text = DateFormat('yyyy-MM-dd').format(_startDate!);
    _endDateController.text = DateFormat('yyyy-MM-dd').format(_endDate!);
    _startTimeController.text = _hhmm(task.startTime) ?? '09:00';
    _endTimeController.text = _hhmm(task.endTime) ?? '18:00';
    _selectedDailyDates.add(
      DateTime(_startDate!.year, _startDate!.month, _startDate!.day),
    );
    try {
      final sp = _startTimeController.text.split(':');
      final ep = _endTimeController.text.split(':');
      _startTime = TimeOfDay(
        hour: int.parse(sp[0]),
        minute: sp.length > 1 ? int.parse(sp[1]) : 0,
      );
      _endTime = TimeOfDay(
        hour: int.parse(ep[0]),
        minute: ep.length > 1 ? int.parse(ep[1]) : 0,
      );
    } catch (_) {}
    _calculateTotalHours();

    // Parent controller loads farms/categories/priorities in parallel;
    // wait briefly so the dropdown matches have data to resolve against.
    await _waitForControllerData();
    if (!mounted) return;
    setState(() {
      final catId = task.taskCategory;
      _selectedCategoryId = _taskController.categories.any((c) => c.id == catId)
          ? catId
          : null;
      var prioId = task.priorityLevel;
      if (prioId != null &&
          !_taskController.priorities.any((p) => p.id == prioId)) {
        prioId = null;
      }
      _selectedPriorityId = prioId;
      _selectedPriorityLabel =
          _taskController.priorities
              .firstWhereOrNull((p) => p.id == task.priorityLevel)
              ?.name ??
          task.priority;
      _selectedFarm = _taskController.farms.firstWhereOrNull(
        (f) => f.id == task.farm,
      );
    });
    if (_selectedFarm != null) {
      await _loadSplits(_selectedFarm!.id);
      if (!mounted) return;
      setState(() {
        _selectedSplit = _splits.firstWhereOrNull(
          (s) => s.id == task.associatedSplit,
        );
      });
    }
  }

  Future<void> _loadWorkers() async {
    _isLoadingWorkers.value = true;
    try {
      final res = await _staffRepo.getStaff(pageSize: 100);
      _workers.value = res.results;
      final task = _editingTask;
      if (task != null) {
        final ids =
            task.assignedWorkers ??
            (task.assignedWorker != null
                ? [task.assignedWorker!]
                : const <int>[]);
        _selectedWorkers
          ..clear()
          ..addAll(_workers.where((w) => ids.contains(w.id)));
      }
    } catch (_) {}
    _isLoadingWorkers.value = false;
  }

  Future<void> _loadSplits(int farmId) async {
    _isLoadingSplits.value = true;
    _selectedSplit = null;
    try {
      final res = await _taskRepo.getCropSplits(farmId: farmId);
      _splits.value = res.results;
    } catch (_) {
      _splits.value = [];
    }
    _isLoadingSplits.value = false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    _startTimeController.dispose();
    _endTimeController.dispose();
    _totalHoursController.dispose();
    _actualHoursController.dispose();
    super.dispose();
  }

  void _calculateTotalHours() {
    if (_startDate == null ||
        _endDate == null ||
        _startTimeController.text.isEmpty ||
        _endTimeController.text.isEmpty) {
      _totalHoursController.text = '';
      return;
    }

    try {
      final startParts = _startTimeController.text.split(':');
      final endParts = _endTimeController.text.split(':');
      final startHour = int.parse(startParts[0]);
      final startMin = int.parse(startParts[1]);
      final endHour = int.parse(endParts[0]);
      final endMin = int.parse(endParts[1]);

      final startMins = startHour * 60 + startMin;
      var endMins = endHour * 60 + endMin;
      if (endMins <= startMins) endMins += 24 * 60;
      final hoursPerDay = (endMins - startMins) / 60.0;

      var total = hoursPerDay;
      if (_recurrenceType == 'Daily') {
        total = hoursPerDay * _selectedDailyDates.length;
      } else if (_recurrenceType == 'Weekly') {
        total = hoursPerDay * _weeklyTaskDates.length;
      }
      _totalHoursController.text = total.toStringAsFixed(2);
    } catch (_) {
      _totalHoursController.text = '';
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: CustomAppBar(
      titleText: _isEditMode ? 'Edit Task' : 'Add Task',
      showBackButton: true,
    ),
    body: Form(
      key: _formKey,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionCard(
                    icon: Icons.tune_rounded,
                    iconColor: AppColors.primary,
                    title: 'Category & Priority',
                    subtitle: 'Task classification and priority level',
                    children: [_buildCategoryAndPriorityRow()],
                  ),
                  const SizedBox(height: 8),
                  _buildSectionCard(
                    icon: Icons.agriculture_rounded,
                    iconColor: AppColors.success,
                    title: 'Farm & Crop',
                    subtitle: 'Associate the task with a farm and crop split',
                    children: [_buildFarmAndCropRow()],
                  ),
                  const SizedBox(height: 8),
                  _buildSectionCard(
                    icon: Icons.description_rounded,
                    iconColor: AppColors.info,
                    title: 'Task Details',
                    subtitle: 'Title and detailed work instructions',
                    children: [
                      _buildRequiredField(
                        'Task Title',
                        _titleController,
                        'e.g. Clean Drip Filters Sector 3',
                        _titleError,
                      ),
                      const SizedBox(height: 8),
                      const InputfiledLableText('Task Description'),
                      const SizedBox(height: 6),
                      _buildTextField(
                        'Describe exact coordinates, instruction checklists...',
                        _descController,
                        maxLines: 3,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _buildSectionCard(
                    icon: Icons.schedule_rounded,
                    iconColor: AppColors.warning,
                    title: 'Schedule & Timing',
                    subtitle: 'Start/end dates and daily working window',
                    children: [_buildDateAndTimeRow()],
                  ),
                  const SizedBox(height: 8),
                  _buildSectionCard(
                    icon: Icons.hourglass_bottom_rounded,
                    iconColor: AppColors.indigo,
                    title: 'Work Hours',
                    subtitle: 'Estimated and actual effort hours',
                    children: [_buildHoursRow()],
                  ),
                  const SizedBox(height: 8),
                  _buildSectionCard(
                    icon: Icons.groups_rounded,
                    iconColor: AppColors.purple,
                    title: 'Assign Worker',
                    subtitle: 'Assign one or more workers to this task',
                    children: [Obx(() => _buildWorkerMultiSelect())],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF5A6B7C),
                        side: const BorderSide(color: Color(0xFFE8ECF2)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: _isSubmitting ? null : _submitTask,
                      icon: _isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.check, size: 18),
                      label: Text(
                        _isEditMode ? 'Update Task' : 'Confirm Assignment',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Future<void> _submitTask() async {
    _titleError.value = '';
    _farmError.value = '';
    _cropError.value = '';
    _startDateError.value = '';
    _endDateError.value = '';
    _startTimeError.value = '';
    _endTimeError.value = '';

    final formValid = _formKey.currentState?.validate() ?? false;
    bool valid = formValid;

    if (_titleController.text.trim().isEmpty) {
      _titleError.value = 'Task Title is required';
      valid = false;
    }

    final cat = _taskController.categories
        .where((c) => c.id == _selectedCategoryId)
        .toList();
    if (cat.isNotEmpty) {
      if (cat.first.isFarmRequired && _selectedFarm == null) {
        _farmError.value = 'Farm is required for this category';
        valid = false;
      }
      if (cat.first.isCropRequired && _selectedSplit == null) {
        _cropError.value = 'Crop is required for this category';
        valid = false;
      }
    }

    if (_startDate == null) {
      _startDateError.value = 'Start Date is required';
      valid = false;
    }
    if (_endDate == null) {
      _endDateError.value = 'End Date is required';
      valid = false;
    }
    if (_startDate != null &&
        _endDate != null &&
        _endDate!.isBefore(_startDate!)) {
      _endDateError.value = 'End Date must be on or after Start Date';
      valid = false;
    }
    if (_startTimeController.text.isEmpty) {
      _startTimeError.value = 'Start Time is required';
      valid = false;
    }
    if (_endTimeController.text.isEmpty) {
      _endTimeError.value = 'End Time is required';
      valid = false;
    }
    if (_recurrenceType == 'Daily' && _selectedDailyDates.isEmpty) {
      _endDateError.value = 'Select at least one date';
      valid = false;
    }
    if (_recurrenceType == 'Weekly' && _selectedWeekdays.isEmpty) {
      _endDateError.value = 'Select at least one weekday';
      valid = false;
    }
    if (_startTimeController.text.isNotEmpty &&
        _endTimeController.text.isNotEmpty &&
        _hoursBetween(_startTimeController.text, _endTimeController.text) <=
            0) {
      _endTimeError.value = 'End Time must be later than Start Time';
      valid = false;
    }
    if (!valid) {
      setState(() {});
      return;
    }

    _isSubmitting = true;
    setState(() {});

    try {
      final workerIds = _selectedWorkers.map((w) => w.id).toList();
      if (_isEditMode) {
        await _taskRepo.updateTask(
          taskId: int.parse(_editingTask!.id),
          data: {
            'title': _titleController.text.trim(),
            'description': _descController.text.trim(),
            'priority': _selectedPriorityLabel.isNotEmpty
                ? _selectedPriorityLabel
                : '${_editingTask!.priority} Priority',
            'work_timeline': _selectedTimeline,
            'farm': _selectedFarm?.id,
            'associated_split': _selectedSplit?.id,
            'assigned_worker': workerIds.isNotEmpty ? workerIds.first : null,
            'assigned_workers': workerIds,
            'task_category': _selectedCategoryId,
            'priority_level': _selectedPriorityId,
            'start_date': _startDateController.text,
            'end_date': _endDateController.text,
            'start_time': _startTimeController.text,
            'end_time': _endTimeController.text,
            'total_hours': double.tryParse(_totalHoursController.text),
            'actual_hours': double.tryParse(_actualHoursController.text),
          },
        );
        _taskController.refreshCurrentView();
        Get.back();
        Get.snackbar(
          'Success',
          'Task updated successfully!',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }
      await _taskRepo.createTask(
        title: _titleController.text.trim(),
        description: _descController.text.trim().isNotEmpty
            ? _descController.text.trim()
            : null,
        priority: _selectedPriorityLabel.isNotEmpty
            ? _selectedPriorityLabel
            : 'Medium Priority',
        workTimeline: _selectedTimeline,
        farmId: _selectedFarm?.id,
        associatedSplit: _selectedSplit?.id,
        assignedWorker: workerIds.isNotEmpty ? workerIds.first : null,
        assignedWorkers: workerIds.isNotEmpty ? workerIds : null,
        taskCategory: _selectedCategoryId,
        priorityLevel: _selectedPriorityId,
        startDate: _startDateController.text,
        endDate: _endDateController.text,
        startTime: _startTimeController.text,
        endTime: _endTimeController.text,
        totalHours: double.tryParse(_totalHoursController.text),
        actualHours: double.tryParse(_actualHoursController.text),
        recurrenceType: _recurrenceType,
        selectedDates: _recurrenceType == 'Daily'
            ? _sortedDailyDates
                  .map((date) => DateFormat('yyyy-MM-dd').format(date))
                  .toList()
            : null,
        selectedWeekdays: _recurrenceType == 'Weekly'
            ? _selectedWeekdays.map((weekday) => weekday - 1).toList()
            : null,
      );
      _taskController.refreshCurrentView();
      Get.back();
      Get.snackbar(
        'Success',
        'Task assigned successfully!',
        backgroundColor: Colors.green,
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
    } finally {
      _isSubmitting = false;
      if (mounted) setState(() {});
    }
  }

  Widget _buildSectionCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required List<Widget> children,
  }) => Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.border),
      boxShadow: [
        BoxShadow(
          color: AppColors.black.withValues(alpha: 0.02),
          blurRadius: 6,
          offset: const Offset(0, 1),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              height: 16,
              width: 4,
              decoration: BoxDecoration(
                color: iconColor,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...children,
      ],
    ),
  );

  Widget _buildRequiredField(
    String label,
    TextEditingController controller,
    String hint,
    RxString error,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      InputfiledLableText(label, isRequired: true),
      const SizedBox(height: 6),
      Obx(
        () => TextFormField(
          controller: controller,
          style: const TextStyle(fontSize: 13, color: Color(0xFF1A1A2E)),
          validator: (v) {
            if (v == null || v.trim().isEmpty) {
              return '$label is required';
            }
            return null;
          },
          onChanged: (_) {
            if (error.value.isNotEmpty) error.value = '';
          },
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFFA0AAB4), fontSize: 12),
            errorText: error.value.isNotEmpty ? error.value : null,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE8ECF2)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE8ECF2)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.primary),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFEF4444)),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFEF4444)),
            ),
            fillColor: Colors.white,
            filled: true,
          ),
        ),
      ),
    ],
  );

  Widget _buildTextField(
    String hint,
    TextEditingController controller, {
    int maxLines = 1,
    TextInputType? keyboardType,
  }) => TextField(
    controller: controller,
    maxLines: maxLines,
    keyboardType: keyboardType,
    style: const TextStyle(fontSize: 13, color: Color(0xFF1A1A2E)),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFFA0AAB4), fontSize: 12),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFE8ECF2)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFE8ECF2)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.primary),
      ),
      fillColor: Colors.white,
      filled: true,
    ),
  );

  Widget _buildCategoryAndPriorityRow() => Row(
    children: [
      Expanded(child: _buildCategoryDropdown()),
      const SizedBox(width: 12),
      Expanded(child: _buildPriorityDropdown()),
    ],
  );

  Widget _buildFarmAndCropRow() => Row(
    children: [
      Expanded(child: _buildFarmDropdown()),
      const SizedBox(width: 12),
      Expanded(child: Obx(() => _buildCropDropdown())),
    ],
  );

  Widget _buildCategoryDropdown() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const InputfiledLableText('Task Category'),
          GestureDetector(
            onTap: () => _showQuickAddCategory(),
            child: const Text(
              '+ Quick Add',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 6),
      SearchableDropdown<int>(
        value: _selectedCategoryId,
        hint: const Text(
          'Select',
          style: TextStyle(fontSize: 12, color: Color(0xFF7B8D99)),
        ),
        items: _taskController.categories
            .map(
              (cat) => DropdownMenuItem(
                value: cat.id,
                child: Text(
                  cat.name,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
              ),
            )
            .toList(),
        displayItem: (v) =>
            _taskController.categories
                .firstWhereOrNull((c) => c.id == v)
                ?.name ??
            '',
        onChanged: (val) {
          setState(() => _selectedCategoryId = val);
        },
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFFE8ECF2)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFFE8ECF2)),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
        ),
      ),
    ],
  );

  Widget _buildPriorityDropdown() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const InputfiledLableText('Priority Level'),
          GestureDetector(
            onTap: () => _showQuickAddPriority(),
            child: const Text(
              '+ Quick Add',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 6),
      SearchableDropdown<int>(
        value: _selectedPriorityId,
        hint: const Text(
          'Select',
          style: TextStyle(fontSize: 12, color: Color(0xFF7B8D99)),
        ),
        items: _taskController.priorities
            .map(
              (p) => DropdownMenuItem(
                value: p.id,
                child: Text(
                  p.name,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
              ),
            )
            .toList(),
        displayItem: (v) =>
            _taskController.priorities
                .firstWhereOrNull((p) => p.id == v)
                ?.name ??
            '',
        onChanged: (val) {
          if (val != null) {
            final found = _taskController.priorities.firstWhereOrNull(
              (p) => p.id == val,
            );
            setState(() {
              _selectedPriorityId = val;
              _selectedPriorityLabel = found?.name ?? '';
            });
          }
        },
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFFE8ECF2)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFFE8ECF2)),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
        ),
      ),
    ],
  );

  Widget _buildFarmDropdown() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const InputfiledLableText('Farm'),
      const SizedBox(height: 6),
      Obx(() {
        final cat = _taskController.categories
            .where((c) => c.id == _selectedCategoryId)
            .toList();
        final isRequired = cat.isNotEmpty && cat.first.isFarmRequired;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SearchableDropdown<String>(
              value: _selectedFarm?.landName,
              hint: Text(
                isRequired ? 'Select*' : 'Select',
                style: const TextStyle(fontSize: 12, color: Color(0xFF7B8D99)),
              ),
              items: _taskController.farms
                  .where((f) => f.landName != 'All')
                  .map(
                    (farm) => DropdownMenuItem(
                      value: farm.landName,
                      child: Text(
                        farm.landName,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF1A1A2E),
                        ),
                      ),
                    ),
                  )
                  .toList(),
              displayItem: (v) => v,
              onChanged: (val) {
                if (val != null) {
                  final found = _taskController.farms.firstWhereOrNull(
                    (f) => f.landName == val,
                  );
                  setState(() {
                    _selectedFarm = found;
                    _selectedSplit = null;
                  });
                  if (found != null) _loadSplits(found.id);
                  if (_farmError.value.isNotEmpty) {
                    _farmError.value = '';
                  }
                }
              },
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: _farmError.value.isNotEmpty
                        ? const Color(0xFFEF4444)
                        : const Color(0xFFE8ECF2),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: _farmError.value.isNotEmpty
                        ? const Color(0xFFEF4444)
                        : const Color(0xFFE8ECF2),
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
              ),
            ),
            if (_farmError.value.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  _farmError.value,
                  style: const TextStyle(
                    color: Color(0xFFEF4444),
                    fontSize: 11,
                  ),
                ),
              ),
          ],
        );
      }),
    ],
  );

  Widget _buildCropDropdown() {
    final cat = _taskController.categories
        .where((c) => c.id == _selectedCategoryId)
        .toList();
    final isRequired = cat.isNotEmpty && cat.first.isCropRequired;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InputfiledLableText(
          isRequired ? 'Crop *' : 'Crop',
          isRequired: isRequired,
        ),
        const SizedBox(height: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SearchableDropdown<String>(
              value: _selectedSplit?.id.toString(),
              hint: Text(
                _selectedFarm == null ? 'Select' : 'Select',
                style: const TextStyle(fontSize: 12, color: Color(0xFF7B8D99)),
              ),
              items: _splits
                  .map(
                    (s) => DropdownMenuItem(
                      value: s.id.toString(),
                      child: Text(
                        s.cropName,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF1A1A2E),
                        ),
                      ),
                    ),
                  )
                  .toList(),
              displayItem: (v) =>
                  _splits
                      .firstWhereOrNull((s) => s.id.toString() == v)
                      ?.cropName ??
                  v,
              onChanged: _isLoadingSplits.value
                  ? null
                  : (val) {
                      if (val != null && val.isNotEmpty) {
                        final found = _splits.firstWhereOrNull(
                          (s) => s.id.toString() == val,
                        );
                        setState(() => _selectedSplit = found);
                        if (_cropError.value.isNotEmpty) {
                          _cropError.value = '';
                        }
                      } else {
                        setState(() => _selectedSplit = null);
                      }
                    },
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: _cropError.value.isNotEmpty
                        ? const Color(0xFFEF4444)
                        : const Color(0xFFE8ECF2),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: _cropError.value.isNotEmpty
                        ? const Color(0xFFEF4444)
                        : const Color(0xFFE8ECF2),
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
              ),
            ),
            if (_cropError.value.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  _cropError.value,
                  style: const TextStyle(
                    color: Color(0xFFEF4444),
                    fontSize: 11,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildDateAndTimeRow() => Column(
    children: [
      Row(
        children: [
          Expanded(
            child: _buildDateField('Start Date', 'start', isRequired: true),
          ),
          const SizedBox(width: 12),
          Expanded(child: _buildDateField('End Date', 'end', isRequired: true)),
        ],
      ),
      const SizedBox(height: 14),
      Row(
        children: [
          Expanded(
            child: _buildTimeField(
              'Working Start Time',
              'start',
              isRequired: true,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildTimeField('Working End Time', 'end', isRequired: true),
          ),
        ],
      ),
      const SizedBox(height: 16),
      _buildRecurrenceSection(),
    ],
  );

  Widget _buildRecurrenceSection() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const InputfiledLableText('Recurrence Type'),
      const SizedBox(height: 6),
      DropdownButtonFormField<String>(
        initialValue: _recurrenceType,
        decoration: _fieldDecoration(),
        items: const ['Single Day', 'Daily', 'Weekly']
            .map((value) => DropdownMenuItem(value: value, child: Text(value)))
            .toList(),
        onChanged: _isEditMode
            ? null
            : (value) {
                if (value == null) return;
                setState(() {
                  _recurrenceType = value;
                  if (value == 'Daily' && _selectedDailyDates.isEmpty) {
                    _selectedDailyDates.addAll(_datesInRange);
                  }
                });
                _calculateTotalHours();
              },
      ),
      if (_recurrenceType == 'Daily') ...[
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _showDailyCalendar,
          icon: const Icon(Icons.event_available, size: 18),
          label: Text('${_selectedDailyDates.length} date(s) selected'),
        ),
      ],
      if (_recurrenceType == 'Weekly') ...[
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _weekdayLabels.entries.map((entry) {
            final selected = _selectedWeekdays.contains(entry.key);
            return FilterChip(
              label: Text(entry.value),
              selected: selected,
              selectedColor: AppColors.primary.withValues(alpha: 0.18),
              checkmarkColor: AppColors.primary,
              onSelected: (value) {
                setState(() {
                  if (value) {
                    _selectedWeekdays.add(entry.key);
                  } else {
                    _selectedWeekdays.remove(entry.key);
                  }
                });
                _calculateTotalHours();
              },
            );
          }).toList(),
        ),
      ],
      if (_recurrenceType != 'Single Day') ...[
        const SizedBox(height: 10),
        Text(
          '$_scheduledCount task(s) will be generated',
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _previewDates,
          style: const TextStyle(color: Color(0xFF7B8D99), fontSize: 11),
        ),
      ],
    ],
  );

  InputDecoration _fieldDecoration() => InputDecoration(
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Color(0xFFE8ECF2)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Color(0xFFE8ECF2)),
    ),
    filled: true,
    fillColor: Colors.white,
  );

  List<DateTime> get _datesInRange {
    if (_startDate == null || _endDate == null) return const [];
    final dates = <DateTime>[];
    var current = DateTime(
      _startDate!.year,
      _startDate!.month,
      _startDate!.day,
    );
    final end = DateTime(_endDate!.year, _endDate!.month, _endDate!.day);
    while (!current.isAfter(end)) {
      dates.add(current);
      current = current.add(const Duration(days: 1));
    }
    return dates;
  }

  List<DateTime> get _sortedDailyDates {
    final dates = _selectedDailyDates.toList();
    dates.sort();
    return dates;
  }

  List<DateTime> get _weeklyTaskDates => _datesInRange
      .where((date) => _selectedWeekdays.contains(date.weekday))
      .toList();

  int get _scheduledCount => _recurrenceType == 'Daily'
      ? _selectedDailyDates.length
      : _weeklyTaskDates.length;

  String get _previewDates {
    final dates = _recurrenceType == 'Daily'
        ? _sortedDailyDates
        : _weeklyTaskDates;
    if (dates.isEmpty) return 'No dates selected';
    final labels = dates
        .take(12)
        .map((date) => DateFormat('dd MMM').format(date));
    final suffix = dates.length > 12 ? ' ...' : '';
    return '${labels.join(', ')}$suffix';
  }

  double _hoursBetween(String start, String end) {
    final startParts = start.split(':');
    final endParts = end.split(':');
    final startMinutes =
        int.parse(startParts[0]) * 60 + int.parse(startParts[1]);
    final endMinutes = int.parse(endParts[0]) * 60 + int.parse(endParts[1]);
    return (endMinutes - startMinutes) / 60;
  }

  Future<void> _showDailyCalendar() async {
    if (_startDate == null || _endDate == null) return;
    final selected = Set<DateTime>.from(_selectedDailyDates);
    var focusedDay = selected.isNotEmpty
        ? selected.first
        : DateTime(_startDate!.year, _startDate!.month, _startDate!.day);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Select ',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                TableCalendar(
                  firstDay: _startDate!,
                  lastDay: _endDate!,
                  focusedDay: focusedDay,
                  selectedDayPredicate: (day) =>
                      selected.contains(DateTime(day.year, day.month, day.day)),
                  onDaySelected: (day, _) {
                    final normalized = DateTime(day.year, day.month, day.day);
                    setSheetState(() {
                      focusedDay = normalized;
                      if (selected.contains(normalized)) {
                        selected.remove(normalized);
                      } else {
                        selected.add(normalized);
                      }
                    });
                  },
                  onPageChanged: (day) {
                    setSheetState(() {
                      focusedDay = day;
                    });
                  },
                  calendarStyle: CalendarStyle(
                    selectedDecoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    todayDecoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.35),
                      shape: BoxShape.circle,
                    ),
                  ),
                  headerStyle: const HeaderStyle(formatButtonVisible: false),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _selectedDailyDates
                        ..clear()
                        ..addAll(selected);
                    });
                    _calculateTotalHours();
                    Navigator.pop(sheetContext);
                  },
                  child: Text('Use ${selected.length} date(s)'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDateField(
    String label,
    String type, {
    bool isRequired = false,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      InputfiledLableText(label, isRequired: isRequired),
      const SizedBox(height: 6),
      Obx(() {
        final error = type == 'start' ? _startDateError : _endDateError;
        final hasError = error.value.isNotEmpty;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: type == 'start'
                  ? _startDateController
                  : _endDateController,
              readOnly: true,
              style: const TextStyle(fontSize: 13, color: Color(0xFF1A1A2E)),
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFE8ECF2)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFE8ECF2)),
                ),
                errorText: hasError ? error.value : null,
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFEF4444)),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFEF4444)),
                ),
                suffixIcon: Icon(
                  Icons.calendar_today,
                  size: 16,
                  color: hasError
                      ? const Color(0xFFEF4444)
                      : const Color(0xFF7B8D99),
                ),
              ),
              onTap: () => _pickDate(type),
            ),
          ],
        );
      }),
    ],
  );

  Widget _buildTimeField(
    String label,
    String type, {
    bool isRequired = false,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      InputfiledLableText(label, isRequired: isRequired),
      const SizedBox(height: 6),
      Obx(() {
        final error = type == 'start' ? _startTimeError : _endTimeError;
        final hasError = error.value.isNotEmpty;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: type == 'start'
                  ? _startTimeController
                  : _endTimeController,
              readOnly: true,
              style: const TextStyle(fontSize: 13, color: Color(0xFF1A1A2E)),
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFE8ECF2)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFE8ECF2)),
                ),
                errorText: hasError ? error.value : null,
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFEF4444)),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFEF4444)),
                ),
                suffixIcon: Icon(
                  Icons.access_time,
                  size: 16,
                  color: hasError
                      ? const Color(0xFFEF4444)
                      : const Color(0xFF7B8D99),
                ),
              ),
              onTap: () => _pickTime(type),
            ),
          ],
        );
      }),
    ],
  );

  Widget _buildHoursRow() => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const InputfiledLableText('Total Hours (Auto)'),
            const SizedBox(height: 6),
            TextField(
              controller: _totalHoursController,
              readOnly: true,
              style: const TextStyle(fontSize: 13, color: Color(0xFF1A1A2E)),
              decoration: InputDecoration(
                hintText: '0.0',
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFE8ECF2)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFE8ECF2)),
                ),
                fillColor: const Color(0xFFF8F9FA),
                filled: true,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const InputfiledLableText('Actual Completed Hours'),
            const SizedBox(height: 6),
            TextField(
              controller: _actualHoursController,
              keyboardType: TextInputType.number,
              style: const TextStyle(fontSize: 13, color: Color(0xFF1A1A2E)),
              decoration: InputDecoration(
                hintText: 'Enter actual hours',
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFE8ECF2)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFE8ECF2)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppColors.primary),
                ),
                fillColor: Colors.white,
                filled: true,
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _buildWorkerMultiSelect() {
    final items = _workers.map((w) => w.name).toList();
    return SearchableDropdown<String>(
      value: null,
      hint: Text(
        _selectedWorkers.isEmpty
            ? 'Select'
            : '${_selectedWorkers.length} worker(s) selected',
        style: const TextStyle(fontSize: 12, color: Color(0xFF7B8D99)),
      ),
      items: items
          .map(
            (name) => DropdownMenuItem(
              value: name,
              child: Row(
                children: [
                  if (_selectedWorkers.any((w) => w.name == name))
                    const Icon(Icons.check, size: 14, color: AppColors.primary),
                  if (_selectedWorkers.any((w) => w.name == name))
                    const SizedBox(width: 6),
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
      displayItem: (v) => v,
      onChanged: _isLoadingWorkers.value
          ? null
          : (val) {
              if (val != null && val.isNotEmpty) {
                final found = _workers.firstWhereOrNull((w) => w.name == val);
                if (found != null) {
                  setState(() {
                    if (_selectedWorkers.any((w) => w.id == found.id)) {
                      _selectedWorkers.removeWhere((w) => w.id == found.id);
                    } else {
                      _selectedWorkers.add(found);
                    }
                  });
                }
              }
            },
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFE8ECF2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFE8ECF2)),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
      ),
    );
  }

  Future<void> _pickDate(String type) async {
    final minimumDate = type == 'end'
        ? (_startDate ?? DateTime(2020))
        : DateTime(2020);
    final requestedDate = type == 'start'
        ? _startDate ?? DateTime.now()
        : _endDate ?? minimumDate;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: requestedDate.isBefore(minimumDate)
          ? minimumDate
          : requestedDate,
      firstDate: minimumDate,
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      final dateStr = DateFormat('yyyy-MM-dd').format(picked);
      setState(() {
        if (type == 'start') {
          _startDate = picked;
          _startDateController.text = dateStr;
          if (_startDateError.value.isNotEmpty) _startDateError.value = '';
        } else {
          _endDate = picked;
          _endDateController.text = dateStr;
          if (_endDateError.value.isNotEmpty) _endDateError.value = '';
        }
      });
      _calculateTotalHours();
    }
  }

  Future<void> _pickTime(String type) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: type == 'start' ? _startTime : _endTime,
    );
    if (picked != null) {
      final timeStr =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      setState(() {
        if (type == 'start') {
          _startTime = picked;
          _startTimeController.text = timeStr;
          if (_startTimeError.value.isNotEmpty) _startTimeError.value = '';
        } else {
          _endTime = picked;
          _endTimeController.text = timeStr;
          if (_endTimeError.value.isNotEmpty) _endTimeError.value = '';
        }
      });
      _calculateTotalHours();
    }
  }

  void _showQuickAddCategory() {
    final nameController = TextEditingController();
    bool isFarmRequired = false;
    bool isCropRequired = false;
    bool isSubmitting = false;
    String? existingMatch;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx2, setState) => Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Quick Add Category',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  IconButton(
                    onPressed: isSubmitting ? null : () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameController,
                enabled: !isSubmitting,
                onChanged: (value) => setState(
                  () => existingMatch = findQuickAddName(
                    _taskController.categories.map((item) => item.name),
                    value,
                  ),
                ),
                decoration: InputDecoration(
                  labelText: 'Category Name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              if (existingMatch != null) ...[
                const SizedBox(height: 6),
                Text(
                  'Already available: "$existingMatch" — it will be selected',
                  style: const TextStyle(
                    color: Colors.green,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              CheckboxListTile(
                value: isFarmRequired,
                onChanged: isSubmitting
                    ? null
                    : (val) => setState(() => isFarmRequired = val ?? false),
                title: const Text(
                  'Farm Required',
                  style: TextStyle(fontSize: 13),
                ),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              ),
              CheckboxListTile(
                value: isCropRequired,
                onChanged: isSubmitting
                    ? null
                    : (val) => setState(() => isCropRequired = val ?? false),
                title: const Text(
                  'Crop Required',
                  style: TextStyle(fontSize: 13),
                ),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (isSubmitting) return;
                    final name = nameController.text.trim().replaceAll(
                      RegExp(r'\s+'),
                      ' ',
                    );
                    if (name.isEmpty) {
                      Get.snackbar('Required', 'Enter a category name');
                      return;
                    }
                    final existing = _taskController.categories
                        .firstWhereOrNull(
                          (item) =>
                              normalizeQuickAddName(item.name) ==
                              normalizeQuickAddName(name),
                        );
                    if (existing != null) {
                      setState(() => _selectedCategoryId = existing.id);
                      Navigator.pop(ctx);
                      Get.snackbar(
                        'Success',
                        'Category "${existing.name}" already available. Selected it.',
                        snackPosition: SnackPosition.BOTTOM,
                      );
                      return;
                    }
                    setState(() => isSubmitting = true);
                    try {
                      final result = await _taskRepo.quickAddCategory(name);
                      if (result['success'] != true) {
                        throw StateError(
                          result['error']?.toString() ??
                              'Failed to add category',
                        );
                      }
                      final savedName = result['name']?.toString() ?? name;
                      final categoryId = int.tryParse(
                        result['task_category_id']?.toString() ?? '',
                      );
                      if (categoryId == null || categoryId <= 0) {
                        throw StateError(
                          'Category was saved, but its ID was invalid.',
                        );
                      }
                      await _taskController.loadCategories();
                      var category = _taskController.categories
                          .firstWhereOrNull(
                            (item) =>
                                normalizeQuickAddName(item.name) ==
                                normalizeQuickAddName(savedName),
                          );
                      category ??= TaskCategory(
                        id: categoryId,
                        name: savedName,
                        isFarmRequired: isFarmRequired,
                        isCropRequired: isCropRequired,
                      );
                      if (!_taskController.categories.any(
                        (item) => item.id == category!.id,
                      )) {
                        _taskController.categories.add(category);
                      }
                      setState(() => _selectedCategoryId = category!.id);
                      // ignore: use_build_context_synchronously
                      Navigator.pop(ctx);
                      Get.snackbar(
                        'Success',
                        'Category added',
                        backgroundColor: Colors.green,
                        colorText: Colors.white,
                        snackPosition: SnackPosition.BOTTOM,
                      );
                    } catch (e) {
                      Get.snackbar(
                        'Error',
                        e.toString(),
                        backgroundColor: Colors.redAccent,
                        colorText: Colors.white,
                        snackPosition: SnackPosition.BOTTOM,
                      );
                    } finally {
                      if (ctx2.mounted) {
                        setState(() => isSubmitting = false);
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          existingMatch == null
                              ? 'Add Category'
                              : 'Select Existing',
                          style: TextStyle(color: Colors.white),
                        ),
                ),
              ),
              SizedBox(height: MediaQuery.of(ctx).viewInsets.bottom),
            ],
          ),
        ),
      ),
    );
  }

  void _showQuickAddPriority() {
    final nameController = TextEditingController();
    bool isSubmitting = false;
    String? existingMatch;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx2, setState) => Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Quick Add Priority',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  IconButton(
                    onPressed: isSubmitting ? null : () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameController,
                enabled: !isSubmitting,
                onChanged: (value) => setState(
                  () => existingMatch = findQuickAddName(
                    _taskController.priorities.map((item) => item.name),
                    value,
                  ),
                ),
                decoration: InputDecoration(
                  labelText: 'Priority Name',
                  hintText: 'e.g. Critical Priority',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              if (existingMatch != null) ...[
                const SizedBox(height: 6),
                Text(
                  'Already available: "$existingMatch" — it will be selected',
                  style: const TextStyle(
                    color: Colors.green,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (isSubmitting) return;
                    final name = nameController.text.trim().replaceAll(
                      RegExp(r'\s+'),
                      ' ',
                    );
                    if (name.isEmpty) {
                      Get.snackbar('Required', 'Enter a priority name');
                      return;
                    }
                    final existing = _taskController.priorities
                        .firstWhereOrNull(
                          (item) =>
                              normalizeQuickAddName(item.name) ==
                              normalizeQuickAddName(name),
                        );
                    if (existing != null) {
                      setState(() {
                        _selectedPriorityId = existing.id;
                        _selectedPriorityLabel = existing.name;
                      });
                      Navigator.pop(ctx);
                      Get.snackbar(
                        'Success',
                        'Priority "${existing.name}" already available. Selected it.',
                        snackPosition: SnackPosition.BOTTOM,
                      );
                      return;
                    }
                    setState(() => isSubmitting = true);
                    try {
                      final result = await _taskRepo.quickAddPriority(name);
                      if (result['success'] != true) {
                        throw StateError(
                          result['error']?.toString() ??
                              'Failed to add priority',
                        );
                      }
                      final savedName = result['name']?.toString() ?? name;
                      final priorityId = int.tryParse(
                        result['task_priority_id']?.toString() ?? '',
                      );
                      if (priorityId == null || priorityId <= 0) {
                        throw StateError(
                          'Priority was saved, but its ID was invalid.',
                        );
                      }
                      await _taskController.loadPriorities();
                      var priority = _taskController.priorities
                          .firstWhereOrNull(
                            (item) =>
                                normalizeQuickAddName(item.name) ==
                                normalizeQuickAddName(savedName),
                          );
                      priority ??= TaskPriority(
                        id: priorityId,
                        name: savedName,
                      );
                      if (!_taskController.priorities.any(
                        (item) => item.id == priority!.id,
                      )) {
                        _taskController.priorities.add(priority);
                      }
                      setState(() {
                        _selectedPriorityId = priority!.id;
                        _selectedPriorityLabel = priority.name;
                      });
                      Get.back();
                      Get.snackbar(
                        'Success',
                        'Priority added',
                        backgroundColor: Colors.green,
                        colorText: Colors.white,
                        snackPosition: SnackPosition.BOTTOM,
                      );
                    } catch (e) {
                      Get.snackbar(
                        'Error',
                        e.toString(),
                        backgroundColor: Colors.redAccent,
                        colorText: Colors.white,
                        snackPosition: SnackPosition.BOTTOM,
                      );
                    } finally {
                      if (ctx2.mounted) {
                        setState(() => isSubmitting = false);
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          existingMatch == null
                              ? 'Add Priority'
                              : 'Select Existing',
                          style: TextStyle(color: Colors.white),
                        ),
                ),
              ),
              SizedBox(height: MediaQuery.of(ctx).viewInsets.bottom),
            ],
          ),
        ),
      ),
    );
  }
}
