import 'package:argiot/src/app/widgets/empty_state_card.dart';
import 'package:argiot/src/app/widgets/page_loading.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../../../../core/app_colors.dart';
import '../../../../routes/app_routes.dart';
import '../../controller/task_management_controller.dart';
import '../../model/task_model.dart';
import '../widgets/task_card.dart';
import '../widgets/task_filter_bottom_sheet.dart';

class TaskManagementView extends GetView<TaskManagementController> {
  const TaskManagementView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    body: Obx(() {
      if (controller.isLoading.value &&
          controller.tasks.isEmpty &&
          !controller.isCalendarView.value) {
        return const PageLoading();
      }
      return RefreshIndicator(
        onRefresh: () async {
          await controller.refreshCurrentView();
          await controller.loadFarms();
        },
        color: AppColors.primary,
        child: NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            // Lazy loading: fetch the next page near the bottom.
            if (!controller.isCalendarView.value &&
                notification.metrics.axis == Axis.vertical) {
              final metrics = notification.metrics;
              if (metrics.pixels >= metrics.maxScrollExtent - 400) {
                controller.loadMoreTasks();
              }
            }
            return false;
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                _buildHeader(context),
                const SizedBox(height: 5),
                if (controller.isSearchOpen.value) _buildSearchBar(),
                _buildViewToggle(),
                const SizedBox(height: 8),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (controller.isCalendarView.value)
                          _buildCalendar(context)
                        else
                          _buildTaskList(),
                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }),
    floatingActionButton: FloatingActionButton(
      onPressed: () => Get.toNamed(Routes.addTask),
      backgroundColor: AppColors.primary,
      child: const Icon(Icons.add, color: Colors.white),
    ),
  );

  Widget _buildHeader(BuildContext context) => Obx(
    () => Row(
      children: [
        const Text(
          'Task',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const Spacer(),
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => _showFilters(context),
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: controller.activeFilterCount > 0
                  ? AppColors.primary.withValues(alpha: 0.15)
                  : Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: controller.activeFilterCount > 0
                    ? AppColors.primary
                    : const Color(0xFFE2E8F0),
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.filter_list_rounded,
                  color: controller.activeFilterCount > 0
                      ? AppColors.primary
                      : const Color(0xFF64748B),
                  size: 18,
                ),
                if (controller.activeFilterCount > 0)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Container(
                      constraints: const BoxConstraints(
                        minWidth: 14,
                        minHeight: 14,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: const BoxDecoration(
                        color: AppColors.danger,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${controller.activeFilterCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () {
            if (controller.isSearchOpen.value) {
              controller.closeSearch();
            } else {
              controller.openSearch();
            }
          },
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: controller.isSearchOpen.value
                  ? AppColors.primary.withValues(alpha: 0.15)
                  : Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: controller.isSearchOpen.value
                    ? AppColors.primary
                    : const Color(0xFFE2E8F0),
              ),
            ),
            child: Icon(
              controller.isSearchOpen.value ? Icons.close : Icons.search,
              color: controller.isSearchOpen.value
                  ? AppColors.primary
                  : const Color(0xFF64748B),
              size: 18,
            ),
          ),
        ),
      ],
    ),
  );

  Future<void> _showFilters(BuildContext context) async {
    await controller.ensureFilterOptions();
    if (!context.mounted) return;

    final selected = await TaskFilterBottomSheet.show(
      context: context,
      employees: controller.employees.toList(),
      farms: controller.farms.toList(),
      employeeLoadError: controller.employeeLoadError.value,
      farmLoadError: controller.farmLoadError.value,
      loadCropOptions: controller.loadCropOptions,
      initial: TaskFilterValues(
        fromDate: controller.dateFrom.value,
        toDate: controller.dateTo.value,
        employeeId: controller.selectedWorkerId.value,
        farmId: controller.selectedFarmId,
        cropSplitId: controller.selectedCropSplitId.value,
        taskType: controller.taskTypeFilter.value,
      ),
    );
    if (selected == null) return;
    controller.applyTaskFilters(
      farmId: selected.farmId,
      cropSplitId: selected.cropSplitId,
      workerId: selected.employeeId,
      fromDate: selected.fromDate,
      toDate: selected.toDate,
      taskType: selected.taskType,
    );
  }

  Widget _buildSearchBar() => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(15, 23, 42, 0.04),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: controller.searchController,
        autofocus: true,
        style: const TextStyle(
          fontSize: 14,
          color: Color(0xFF0F172A),
          fontWeight: FontWeight.w500,
        ),
        onChanged: controller.applyFilters,
        decoration: InputDecoration(
          hintText: 'Search by title or description...',
          hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
          prefixIcon: const Icon(
            Icons.search,
            color: Color(0xFF94A3B8),
            size: 20,
          ),
          suffixIcon: controller.searchQuery.value.isNotEmpty
              ? IconButton(
                  icon: const Icon(
                    Icons.close,
                    size: 18,
                    color: Color(0xFF94A3B8),
                  ),
                  onPressed: () {
                    controller.searchController.clear();
                    controller.applyFilters('');
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
        ),
      ),
    ),
  );

  Widget _buildViewToggle() => Obx(() {
    final isCalendar = controller.isCalendarView.value;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE9EDF5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _toggleButton(
            label: 'List',
            icon: Icons.view_list_rounded,
            selected: !isCalendar,
            onTap: () => controller.setViewMode(calendar: false),
          ),
          _toggleButton(
            label: 'Calendar',
            icon: Icons.calendar_month_rounded,
            selected: isCalendar,
            onTap: () => controller.setViewMode(calendar: true),
          ),
        ],
      ),
    );
  });

  Widget _toggleButton({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 17,
              color: selected
                  ? AppColors.primary
                  : AppColors.textSecondary.withValues(alpha: 0.7),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected
                    ? AppColors.primary
                    : AppColors.textSecondary.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _buildCalendar(BuildContext context) => Obx(() {
    final selectedTasks = controller.selectedDayTasks;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE5E9F2)),
          ),
          padding: const EdgeInsets.fromLTRB(6, 6, 6, 2),
          child: Column(
            children: [
              if (controller.isLoadingCalendar.value)
                const LinearProgressIndicator(
                  color: AppColors.primary,
                  minHeight: 2,
                ),
              TableCalendar<TaskModel>(
                firstDay: DateTime(2023, 1, 1),
                lastDay: DateTime(2100, 12, 31),
                focusedDay: controller.focusedDay.value,
                calendarFormat: controller.calendarFormat.value,
                availableCalendarFormats: const {CalendarFormat.month: 'Month'},
                startingDayOfWeek: StartingDayOfWeek.monday,
                eventLoader: controller.eventsForDay,
                selectedDayPredicate: (day) =>
                    isSameDay(controller.selectedDay.value, day),
                onDaySelected: controller.onDaySelected,
                onPageChanged: controller.onCalendarPageChanged,
                onFormatChanged: (format) =>
                    controller.calendarFormat.value = format,
                headerStyle: const HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                  titleTextStyle: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                  leftChevronIcon: Icon(
                    Icons.chevron_left_rounded,
                    color: AppColors.textPrimary,
                    size: 26,
                  ),
                  rightChevronIcon: Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textPrimary,
                    size: 26,
                  ),
                  headerPadding: EdgeInsets.symmetric(vertical: 0),
                ),
                daysOfWeekStyle: const DaysOfWeekStyle(
                  weekdayStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                  weekendStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                calendarStyle: CalendarStyle(
                  cellMargin: const EdgeInsets.all(0),
                  cellPadding: const EdgeInsets.all(0),
                  outsideDaysVisible: false,
                  todayDecoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  todayTextStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                  selectedDecoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  selectedTextStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                  defaultTextStyle: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                  weekendTextStyle: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                  markersMaxCount: 4,
                ),
                calendarBuilders: CalendarBuilders<TaskModel>(
                  singleMarkerBuilder: (context, day, task) => Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.symmetric(horizontal: 0.75),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.taskStatusColor(task.status),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                'Tasks on ${DateFormat('d MMM yyyy').format(controller.selectedDay.value)}',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFDF0E6),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFF69C55)),
              ),
              child: Text(
                '${selectedTasks.length} ${selectedTasks.length == 1 ? 'task' : 'tasks'}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFD97726),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (selectedTasks.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.event_available_rounded,
                    size: 44,
                    color: AppColors.textSecondary.withValues(alpha: 0.3),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'No tasks scheduled for this day.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          ...selectedTasks.map(
            (task) => TaskCard(
              task: task,
              onDelete: () => controller.deleteTask(task.id),
              onEdit: () => Get.toNamed(Routes.addTask, arguments: task),
              onStatusUpdate: (id, status) async {
                await controller.markTaskCompleted(id, status);
                Get.snackbar(
                  'Success',
                  status == 'Completed'
                      ? 'Task marked as completed'
                      : 'Task marked as in progress',
                  backgroundColor: status == 'Completed'
                      ? AppColors.success
                      : AppColors.primary,
                  colorText: Colors.white,
                  snackPosition: SnackPosition.BOTTOM,
                );
              },
            ),
          ),
      ],
    );
  });

  Widget _buildTaskList() => Obx(() {
    if (controller.tasks.isEmpty) {
      final filtered =
          controller.searchQuery.value.isNotEmpty ||
          controller.hasActiveFilters;
      return EmptyStateCard(
        icon: filtered ? Icons.filter_alt_off_outlined : Icons.task_alt_rounded,
        screenName: filtered ? 'No tasks match your filters' : 'No tasks yet',
        desctiption: filtered
            ? 'Try adjusting or clearing your search and filters.'
            : 'Create your first task to start planning your farm work.',
        actionName: filtered ? 'Clear Filters' : 'Add Task',
        onPressed: filtered
            ? controller.clearAllFilters
            : () => Get.toNamed(Routes.addTask),
      );
    }
    final groupedTasks = <DateTime, List<TaskModel>>{};
    for (final task in controller.tasks) {
      final date = _taskDate(task);
      if (date == null) continue;
      groupedTasks.putIfAbsent(date, () => <TaskModel>[]).add(task);
    }
    final sortedDates = groupedTasks.keys.toList()
      ..sort((a, b) => b.compareTo(a));
    for (final tasks in groupedTasks.values) {
      tasks.sort(
        (a, b) => _taskStartMinutes(a).compareTo(_taskStartMinutes(b)),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final date in sortedDates) ...[
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 4),
            child: Row(
              children: [
                const Icon(
                  Icons.event_rounded,
                  size: 14,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 5),
                Text(
                  DateFormat('EEEE, dd-MM-yyyy').format(date),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          ...groupedTasks[date]!.map(
            (task) => TaskCard(
              task: task,
              onDelete: () => controller.deleteTask(task.id),
              onEdit: () => Get.toNamed(Routes.addTask, arguments: task),
              onStatusUpdate: (id, status) async {
                await controller.markTaskCompleted(id, status);
                Get.snackbar(
                  'Success',
                  status == 'Completed'
                      ? 'Task marked as completed'
                      : 'Task marked as in progress',
                  backgroundColor: status == 'Completed'
                      ? AppColors.success
                      : AppColors.primary,
                  colorText: Colors.white,
                  snackPosition: SnackPosition.BOTTOM,
                );
              },
            ),
          ),
        ],
        if (controller.isLoadingMore.value)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
      ],
    );
  });

  DateTime? _taskDate(TaskModel task) {
    final raw = task.taskDate ?? task.startDate ?? task.createdAt;
    if (raw.isEmpty) return null;
    final parsed = DateTime.tryParse(raw);
    return parsed == null
        ? null
        : DateTime(parsed.year, parsed.month, parsed.day);
  }

  int _taskStartMinutes(TaskModel task) {
    final raw = task.startTime;
    if (raw == null || raw.isEmpty) return 24 * 60;
    final parts = raw.split(':');
    final hour = int.tryParse(parts.first);
    final minute = parts.length > 1 ? int.tryParse(parts[1]) : 0;
    if (hour == null || minute == null) return 24 * 60;
    return hour * 60 + minute;
  }
}

//