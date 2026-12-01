import 'package:argiot/src/app/widgets/searchable_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../../../../core/app_colors.dart';
import '../../../../../core/app_style.dart';
import '../../../../widgets/custom_app_bar.dart';
import '../../../../widgets/inputfiled_lable_text.dart';
import '../../controller/crew_task_controller.dart';
import '../../../registration/model/dropdown_item.dart';

class AddCrewTaskScreen extends GetView<CrewTaskController> {
  final int farmId;
  final int? cropId;
  final int? taskId;
  const AddCrewTaskScreen({
    super.key,
    required this.farmId,
    this.cropId,
    this.taskId,
  });

  @override
  Widget build(BuildContext context) {
    if (taskId != null && !controller.isDetailsLoaded.value) {
      controller.isEditMode.value = true;
      controller.editingTaskId.value = taskId;
      controller.loadTaskDetails(taskId!);
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        titleText: controller.isEditMode.value
            ? 'Edit Operation Task'
            : 'Assign Crew Task',
        showBackButton: true,
      ),
      body: Column(
        children: [
          // _buildHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: Form(
                key: controller.formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTaskIdentitySection(),
                    const SizedBox(height: 14),
                    _buildScheduleSection(context),
                    const SizedBox(height: 14),
                    _buildSectorSection(),
                    const SizedBox(height: 14),
                    _buildWorkerAssignmentSection(),
                    const SizedBox(height: 14),
                    _buildInstructionsSection(),
                    // const SizedBox(height: 20),
                    // _buildFooter(),
                    // const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildFooter(),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // SECTION 1: TASK IDENTITY & PRIORITY
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildTaskIdentitySection() => _buildSectionCard(
    icon: Icons.assignment_rounded,
    iconColor: const Color(0xFF6366F1),
    title: 'Task Identity & Urgency',
    subtitle: 'Define task title, category classification and priority level',
    children: [
      _buildTextField(
        label: 'Task Title *',
        controller: controller.titleController,
        hint: 'e.g. Clean Drip Filters & Check Pressure (Sector 3)',
        validator: (v) =>
            (v == null || v.trim().isEmpty) ? 'Task title is required' : null,
      ),
      const SizedBox(height: 12),
      Obx(() {
        if (!controller.isEditMode.value) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel('Task Status'),
            const SizedBox(height: 5),
            _buildStringDropdown(
              items: CrewTaskController.statuses,
              selectedItem: controller.selectedStatus.value ?? 'Pending',
              hint: 'Select Status',
              onChanged: (v) => controller.selectedStatus.value = v,
            ),
            const SizedBox(height: 12),
          ],
        );
      }),
      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLabelWithQuickAdd(
                  'Task Category',
                  onQuickAdd: () => _showQuickAddCategory(),
                ),
                const SizedBox(height: 5),
                Obx(
                  () => _buildDropdownItemDropdown(
                    items: controller.taskCategories,
                    selectedItem: controller.selectedTaskCategory.value,
                    hint: 'Select',
                    onChanged: (v) => controller.selectedTaskCategory.value = v,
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
                _buildLabelWithQuickAdd(
                  'Priority Level',
                  onQuickAdd: () => controller.showQuickAddPriority(),
                ),
                const SizedBox(height: 5),
                Obx(
                  () => _buildDropdownItemDropdown(
                    items: controller.taskPriorities,
                    selectedItem: controller.selectedPriority.value,
                    hint: controller.isLoadingPriorities.value
                        ? 'Loading...'
                        : 'Select',
                    onChanged: (v) => controller.selectedPriority.value = v,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ],
  );

  // ═══════════════════════════════════════════════════════════════════
  // SECTION 2: SCHEDULE & TIMELINE
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildScheduleSection(BuildContext context) => _buildSectionCard(
    icon: Icons.calendar_month_rounded,
    iconColor: AppColors.primary,
    title: 'Schedule & Time Window',
    subtitle: 'Specify start/end dates, working hours and shift timeline',
    children: [
      Row(
        children: [
          Expanded(
            child: _buildDateInput(
              label: 'Start Date',
              controller: controller.startDateController,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildDateInput(
              label: 'End Date',
              controller: controller.endDateController,
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: _buildTimeInput(
              label: 'Start Time',
              controller: controller.startTimeController,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildTimeInput(
              label: 'End Time',
              controller: controller.endTimeController,
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: _buildTextField(
              label: 'Total Hours (Auto)',
              controller: controller.totalHoursController,
              hint: '0.0',
              readOnly: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLabel('Work Timeline'),
                const SizedBox(height: 5),
                Obx(
                  () => _buildStringDropdown(
                    items: const ['Full Day', 'Half Day', '2 Days', '1 Week'],
                    selectedItem:
                        controller.selectedTimeline.value ?? 'Full Day',
                    hint: 'Select',
                    onChanged: (v) => controller.selectedTimeline.value = v,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      _buildRecurrenceSection(context),
    ],
  );

  Widget _buildRecurrenceSection(BuildContext context) => Obx(() {
    final recurrence = controller.recurrenceType.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Recurrence Type'),
        const SizedBox(height: 5),
        _buildStringDropdown(
          items: const ['Single Day', 'Daily', 'Weekly'],
          selectedItem: recurrence,
          hint: 'Select recurrence',
          onChanged: controller.isEditMode.value
              ? null
              : controller.setRecurrenceType,
        ),
        if (recurrence == 'Daily') ...[
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: controller.recurrenceDates.isEmpty
                ? null
                : () => _showDailyCalendar(context),
            icon: const Icon(Icons.event_available, size: 18),
            label: Text(
              '${controller.selectedDailyDates.length} date(s) selected',
            ),
          ),
        ],
        if (recurrence == 'Weekly') ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: CrewTaskController.weekdayLabels.entries.map((entry) {
              final selected = controller.selectedWeekdays.contains(entry.key);
              return FilterChip(
                label: Text(entry.value),
                selected: selected,
                selectedColor: AppColors.primary.withValues(alpha: 0.18),
                checkmarkColor: AppColors.primary,
                onSelected: (value) =>
                    controller.toggleWeekday(entry.key, value),
              );
            }).toList(),
          ),
        ],
        if (recurrence != 'Single Day') ...[
          const SizedBox(height: 10),
          Text(
            '${controller.scheduledTaskCount} task(s) will be generated',
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            controller.recurrencePreview,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ],
    );
  });

  Future<void> _showDailyCalendar(BuildContext context) async {
    final startDate = controller.recurrenceStartDate;
    final endDate = controller.recurrenceEndDate;
    if (startDate == null || endDate == null || endDate.isBefore(startDate)) {
      return;
    }

    final selected = controller.selectedDailyDates.toSet();
    var focusedDay = selected.isNotEmpty
        ? selected.first
        : DateTime(startDate.year, startDate.month, startDate.day);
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
                  'Select task dates',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                TableCalendar(
                  firstDay: DateTime(
                    startDate.year,
                    startDate.month,
                    startDate.day,
                  ),
                  lastDay: DateTime(endDate.year, endDate.month, endDate.day),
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
                  onPageChanged: (day) => setSheetState(() => focusedDay = day),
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
                    controller.setDailyDates(selected);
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

  // ═══════════════════════════════════════════════════════════════════
  // SECTION 3: TARGET FARM & ASSOCIATED CROP FIELD
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildSectorSection() => _buildSectionCard(
    icon: Icons.agriculture_rounded,
    iconColor: AppColors.primary,
    title: 'Target Farm & Crop Sector',
    subtitle:
        'Select farm land and link this activity to a specific crop split',
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLabel('Target Farm Land'),
          const SizedBox(height: 5),
          Obx(
            () => _buildDropdownItemDropdown(
              items: controller.farms,
              selectedItem: controller.selectedFarm.value,
              hint: controller.isLoadingFarms.value
                  ? 'Loading farms...'
                  : 'Select',
              onChanged: (v) => controller.onFarmChanged(v),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLabel('Associated Crop Field'),
          const SizedBox(height: 5),
          Obx(
            () => _buildDropdownItemDropdown(
              items: controller.splits,
              selectedItem: controller.selectedSplit.value,
              hint: controller.isLoadingSplits.value
                  ? 'Loading splits...'
                  : controller.selectedFarm.value == null
                  ? 'Select'
                  : 'None',
              onChanged: (v) => controller.selectedSplit.value = v,
            ),
          ),
        ],
      ),
    ],
  );

  // ═══════════════════════════════════════════════════════════════════
  // SECTION 4: CREW & WORKER ASSIGNMENT
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildWorkerAssignmentSection() => _buildSectionCard(
    icon: Icons.groups_rounded,
    iconColor: AppColors.warning,
    title: 'Assign Worker',
    subtitle: 'Allocate one or more farm workers to execute this task',
    children: [
      Obx(() {
        if (controller.selectedWorkers.isNotEmpty) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: controller.selectedWorkers
                  .map(
                    (worker) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 9,
                            backgroundColor: AppColors.primary,
                            child: Text(
                              worker.name.isNotEmpty
                                  ? worker.name[0].toUpperCase()
                                  : 'W',
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            worker.name,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 4),
                          GestureDetector(
                            onTap: () =>
                                controller.selectedWorkers.remove(worker),
                            child: const Icon(
                              Icons.close_rounded,
                              size: 15,
                              color: AppColors.danger,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          );
        }
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.person_add_alt_1_rounded,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'No workers assigned yet. Select from the dropdown below.',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        );
      }),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLabel('Add Worker to Crew'),
          const SizedBox(height: 5),
          Obx(
            () => _buildDropdownItemDropdown(
              items: controller.workers,
              selectedItem: controller.selectedWorker.value,
              hint: controller.isLoadingWorkers.value
                  ? 'Loading workforce...'
                  : 'Select Worker to Add',
              onChanged: (v) {
                if (v != null && !controller.selectedWorkers.contains(v)) {
                  controller.selectedWorkers.add(v);
                }
                controller.selectedWorker.value = null;
              },
            ),
          ),
        ],
      ),
    ],
  );

  // ═══════════════════════════════════════════════════════════════════
  // SECTION 5: INSTRUCTIONS
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildInstructionsSection() => _buildSectionCard(
    icon: Icons.notes_rounded,
    iconColor: const Color(0xFF64748B),
    title: 'Operating Instructions & Checklist',
    subtitle: 'Specific guidelines, safety precautions, tools or targets',
    children: [
      _buildTextField(
        label: 'Task Instructions',
        controller: controller.descriptionController,
        hint:
            'Describe exact coordinates, instruction checklists, safety wear, or tools required...',
        minLines: 3,
        maxLines: 5,
      ),
    ],
  );

  // ═══════════════════════════════════════════════════════════════════
  // ACTION FOOTER
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildFooter() => SafeArea(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 48,
              child: OutlinedButton(
                onPressed: () => Get.back(),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFD0D5DD)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  foregroundColor: AppColors.textPrimary,
                ),
                child: const Text(
                  'Cancel',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Obx(() {
              final isBusy = controller.isSubmitting.value;
              final isEdit = controller.isEditMode.value;
              return SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: isBusy
                      ? null
                      : () {
                          final effectiveFarmId =
                              controller.selectedFarm.value?.id ?? farmId;
                          controller.submit(effectiveFarmId);
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: isBusy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.check_circle_outline, size: 18),
                  label: Text(
                    isBusy
                        ? (isEdit ? 'Updating Task...' : 'Creating Task...')
                        : (isEdit ? 'Update Task' : 'Confirm Assignment'),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    ),
  );

  // ═══════════════════════════════════════════════════════════════════
  // SECTION SHELL & WIDGET BUILDERS
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildSectionCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required List<Widget> children,
  }) => Container(
    padding: const EdgeInsets.all(10),
    decoration: AppStyle.decoration,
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
              // child: Icon(icon, size: 18, color: iconColor),
            ),
            const SizedBox(width: 10),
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
                  // const SizedBox(height: 1),
                  // Text(
                  //   subtitle,
                  //   style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                  // ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ...children,
      ],
    ),
  );

  Widget _buildLabel(String text) => Text(
    text,
    style: const TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
    ),
  );

  Widget _buildLabelWithQuickAdd(String text, {VoidCallback? onQuickAdd}) =>
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            text,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          if (onQuickAdd != null)
            GestureDetector(
              onTap: onQuickAdd,
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.add_circle_outline,
                    size: 12,
                    color: AppColors.primary,
                  ),
                  SizedBox(width: 3),
                  Text(
                    'Quick Add',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
        ],
      );

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
    int? minLines,
    int? maxLines,
    bool readOnly = false,bool isrqueste = false
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      InputfiledLableText(label , isRequired: isrqueste,),
      const SizedBox(height: 5),
      TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator,
        readOnly: readOnly,
        minLines: minLines,
        maxLines: maxLines ?? 1,
        style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
          ),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 11,
          ),

          filled: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.primary),
          ),
        ),
      ),
    ],
  );

  Widget _buildDateInput({
    required String label,
    required TextEditingController controller,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _buildLabel(label),
      const SizedBox(height: 5),
      TextFormField(
        controller: controller,
        readOnly: true,
        onTap: () async {
          final date = await showDatePicker(
            context: Get.context!,
            initialDate: DateTime.now(),
            firstDate: DateTime(2020),
            lastDate: DateTime(2030),
          );
          if (date != null) {
            controller.text = DateFormat('yyyy-MM-dd').format(date);
          }
        },
        style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: 'yyyy-mm-dd',
          hintStyle: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
          ),
          isDense: true,
          suffixIcon: const Icon(
            Icons.calendar_today_outlined,
            size: 16,
            color: AppColors.textPrimary,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 11,
          ),

          filled: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.primary),
          ),
        ),
      ),
    ],
  );

  Widget _buildTimeInput({
    required String label,
    required TextEditingController controller,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _buildLabel(label),
      const SizedBox(height: 5),
      TextFormField(
        controller: controller,
        readOnly: true,
        onTap: () async {
          final time = await showTimePicker(
            context: Get.context!,
            initialTime: TimeOfDay.now(),
          );
          if (time != null) {
            controller.text =
                '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
          }
        },
        style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: '--:--',
          hintStyle: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
          ),
          isDense: true,
          suffixIcon: const Icon(
            Icons.access_time_outlined,
            size: 16,
            color: AppColors.textPrimary,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 11,
          ),
          filled: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.primary),
          ),
        ),
      ),
    ],
  );

  Widget _buildStringDropdown({
    required List<String> items,
    required String? selectedItem,
    required String hint,
    required ValueChanged<String?>? onChanged,
  }) => SearchableDropdown<String>(
    value: selectedItem,
    displayItem: (item) => item,
    hint: Text(
      hint,
      style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
    ),
    items: items
        .map(
          (item) => DropdownMenuItem<String>(
            value: item,
            child: Text(
              item,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        )
        .toList(),
    onChanged: onChanged,
    decoration: InputDecoration(
      filled: true,
      fillColor: AppColors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    ),
  );

  Widget _buildDropdownItemDropdown({
    required List<AppDropdownItem> items,
    required AppDropdownItem? selectedItem,
    required String hint,
    required ValueChanged<AppDropdownItem?> onChanged,
  }) => SearchableDropdown<AppDropdownItem>(
    value: selectedItem,
    displayItem: (item) => item.name,
    hint: Text(
      hint,
      style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
    ),
    items: items
        .map(
          (item) => DropdownMenuItem<AppDropdownItem>(
            value: item,
            child: Text(
              item.name,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        )
        .toList(),
    onChanged: onChanged,
    decoration: InputDecoration(
      filled: true,
      fillColor: AppColors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    ),
  );

  void _showQuickAddCategory() {
    controller.showQuickAddCategory();
  }
}
