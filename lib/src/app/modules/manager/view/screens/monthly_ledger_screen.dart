import 'package:argiot/src/app/widgets/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../../core/app_colors.dart';
import '../../controller/monthly_ledger_controller.dart';
import '../../model/attendance_grid_model.dart';

class MonthlyLedgerScreen extends GetView<MonthlyLedgerController> {
  const MonthlyLedgerScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: CustomAppBar(
      centerTitle: true,
      title: Obx(() {
        final grid = controller.attendanceGrid.value;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: controller.previousMonth,
              borderRadius: BorderRadius.circular(20),
              child: const Padding(
                padding: EdgeInsets.all(8),
                child: Icon(
                  Icons.chevron_left,
                  color: Color(0xFF64748B),
                  size: 24,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                grid?.month ??
                    '${controller.currentMonth.value}/${controller.currentYear.value}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Colors.black,
                ),
              ),
            ),
            InkWell(
              onTap: controller.isLatestMonth ? null : controller.nextMonth,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(
                  Icons.chevron_right,
                  color: controller.isLatestMonth
                      ? const Color(0xFFCBD5E1)
                      : const Color(0xFF64748B),
                  size: 24,
                ),
              ),
            ),
          ],
        );
      }),
      actions: [
        // Obx(
        //   () => IconButton(
        //     icon: Icon(
        //       controller.showCalendarView.value
        //           ? Icons.view_list
        //           : Icons.calendar_month,
        //       color: AppColors.primary,
        //       size: 22,
        //     ),
        //     onPressed: controller.toggleView,
        //     tooltip: controller.showCalendarView.value
        //         ? 'List View'
        //         : 'Calendar View',
        //   ),
        // ),
      ],
    ),
    body: Obx(() {
      if (controller.isLoading.value &&
          controller.attendanceGrid.value == null) {
        return const Center(
          child: CircularProgressIndicator(color: Color(0xFF3B82F6)),
        );
      }
      final grid = controller.attendanceGrid.value;
      if (grid == null) return const Center(child: Text('No data'));

      return RefreshIndicator(
        onRefresh: () => controller.loadAttendanceGrid(
          month: controller.currentMonth.value,
          year: controller.currentYear.value,
        ),
        child: Column(
          children: [
            // _buildStatsCards(),
            _buildSearchAndFilters(),
            Obx(() {
              if (controller.selectedDate.isEmpty ||
                  controller.showCalendarView.value) {
                return const SizedBox.shrink();
              }
              return _buildBulkActions();
            }),
            Expanded(
              child: Obx(
                () => controller.showCalendarView.value
                    ? _buildCalendarView(context)
                    : _buildListView(),
              ),
            ),
            // _buildLegend(),
          ],
        ),
      );
    }),
  );

  Widget _buildSearchAndFilters() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    child: Row(
      children: [
        Expanded(
          flex: 3,
          child: Container(
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: TextField(
              onChanged: (val) => controller.searchQuery.value = val,
              style: const TextStyle(fontSize: 12),
              decoration: const InputDecoration(
                hintText: 'Search employee...',
                hintStyle: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
                prefixIcon: Icon(
                  Icons.search,
                  color: Color(0xFF9CA3AF),
                  size: 16,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ),

        // const SizedBox(width: 8),
        // PopupMenuButton<String>(
        //   icon: Container(
        //     padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        //     decoration: BoxDecoration(
        //       color: controller.selectedPeriod.value != 'day' ? const Color(0xFF3B82F6).withValues(alpha: 0.1) : Colors.white,
        //       borderRadius: BorderRadius.circular(8),
        //       border: Border.all(color: controller.selectedPeriod.value != 'day' ? const Color(0xFF3B82F6) : const Color(0xFFE2E8F0)),
        //     ),
        //     child: Row(
        //       mainAxisSize: MainAxisSize.min,
        //       children: [
        //         Icon(Icons.date_range, size: 14, color: controller.selectedPeriod.value != 'day' ? const Color(0xFF3B82F6) : const Color(0xFF64748B)),
        //         const SizedBox(width: 4),
        //         Icon(Icons.keyboard_arrow_down, size: 14, color: controller.selectedPeriod.value != 'day' ? const Color(0xFF3B82F6) : const Color(0xFF64748B)),
        //       ],
        //     ),
        //   ),
        //   onSelected: (val) => controller.setPeriod(val),
        //   itemBuilder: (context) => [
        //     const PopupMenuItem(value: 'day', child: Text('Day', style: TextStyle(fontSize: 12))),
        //     const PopupMenuItem(value: 'week', child: Text('Week', style: TextStyle(fontSize: 12))),
        //     const PopupMenuItem(value: 'month', child: Text('Month', style: TextStyle(fontSize: 12))),
        //   ],
        // ),
        // const SizedBox(width: 4),
        // PopupMenuButton<String>(
        //   icon: Container(
        //     padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        //     decoration: BoxDecoration(
        //       color: controller.selectedRoleFilter.value.isNotEmpty ? const Color(0xFF3B82F6).withValues(alpha: 0.1) : Colors.white,
        //       borderRadius: BorderRadius.circular(8),
        //       border: Border.all(color: controller.selectedRoleFilter.value.isNotEmpty ? const Color(0xFF3B82F6) : const Color(0xFFE2E8F0)),
        //     ),
        //     child: Row(
        //       mainAxisSize: MainAxisSize.min,
        //       children: [
        //         Icon(Icons.filter_list, size: 14, color: controller.selectedRoleFilter.value.isNotEmpty ? const Color(0xFF3B82F6) : const Color(0xFF64748B)),
        //         const SizedBox(width: 4),
        //         Icon(Icons.keyboard_arrow_down, size: 14, color: controller.selectedRoleFilter.value.isNotEmpty ? const Color(0xFF3B82F6) : const Color(0xFF64748B)),
        //       ],
        //     ),
        //   ),
        //   onSelected: (val) => controller.setRoleFilter(val == 'all' ? null : val),
        //   itemBuilder: (context) => [
        //     const PopupMenuItem(value: 'all', child: Text('All Roles', style: TextStyle(fontSize: 12))),
        //     ...controller.uniqueRoles.map((r) => PopupMenuItem(value: r, child: Text(r, style: const TextStyle(fontSize: 12)))),
        //   ],
        // ),
      ],
    ),
  );

  Widget _buildBulkActions() {
    final date = controller.selectedDate.value;
    final dayInfo = controller.getDayInfo(date);
    final isFuture = dayInfo?.isFuture ?? false;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F9FF),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFBAE6FD)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            date,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0369A1),
            ),
          ),
          if (!isFuture) ...[
            Row(
              children: [
                _bulkButton(
                  'All P',
                  const Color(0xFF10B981),
                  () => controller.bulkUpdateAttendance(date, 'P'),
                ),
                const SizedBox(width: 4),
                _bulkButton(
                  'All A',
                  const Color(0xFFEF4444),
                  () => controller.bulkUpdateAttendance(date, 'A'),
                ),
                const SizedBox(width: 4),
                _bulkButton(
                  'Clear',
                  const Color(0xFF64748B),
                  () => controller.bulkUpdateAttendance(date, '-'),
                ),
              ],
            ),
          ] else
            const Text(
              'Future',
              style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
            ),
        ],
      ),
    );
  }

  Widget _bulkButton(String label, Color color, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
      );

  Widget _buildListView() {
    final grid = controller.attendanceGrid.value!;
    final filtered = controller.filteredEmployees;

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              border: Border(right: BorderSide(color: Colors.grey[200]!)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeaderCell('CREW EMPLOYEE', width: 140),
                ...filtered.map(_buildGridEmployeeCell),
                if (filtered.isEmpty) _buildEmptyRow(),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: controller.dateScrollController,
              scrollDirection: Axis.horizontal,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: grid.days
                        .map(
                          (d) => _buildHeaderCell(
                            d.label.toUpperCase(),
                            width: 64,
                            center: true,
                            isSunday: d.isSunday,
                            isToday: d.isToday,
                          ),
                        )
                        .toList(),
                  ),
                  ...filtered.map(
                    (e) => Row(
                      children: grid.days.map((d) {
                        final entry = e.attendance
                            .cast<AttendanceEntry?>()
                            .firstWhere(
                              (a) => a!.date == d.date,
                              orElse: () => null,
                            );
                        final cellKey = '${e.id}_${d.date}';
                        final isProcessing =
                            controller.processingCell.value == cellKey;
                        final joiningDate = _joiningDateOf(e);
                        final beforeJoining =
                            joiningDate != null &&
                            DateTime.tryParse(d.date) != null &&
                            DateTime.parse(d.date).isBefore(joiningDate);
                        final isLocked =
                            e.isSuspended || (entry?.isPaid ?? false);
                        final disabled =
                            d.isFuture ||
                            isProcessing ||
                            beforeJoining ||
                            isLocked;
                        return _buildAttendanceCell(
                          entry?.status ?? '-',
                          isFuture: d.isFuture,
                          isProcessing: isProcessing,
                          isLocked: isLocked,
                          isSunday: d.isSunday,
                          isToday: d.isToday,
                          isSelected: controller.selectedDate.value == d.date,
                          isBeforeJoining: beforeJoining,
                          onTap: disabled
                              ? null
                              : () {
                                  controller.selectDate(d.date);
                                  controller.cycleAttendanceStatus(
                                    attendanceId: entry?.id ?? 0,
                                    currentDate: d.date,
                                    currentStatus: entry?.status ?? '-',
                                    staffId: e.id,
                                  );
                                },
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarView(BuildContext context) {
    final grid = controller.attendanceGrid.value!;
    final today = DateTime.now();
    final todayStr =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    final countsByDate = <String, Map<String, int>>{};
    for (final emp in grid.employees) {
      for (final att in emp.attendance) {
        if (!countsByDate.containsKey(att.date)) {
          countsByDate[att.date] = {'P': 0, 'A': 0, 'H': 0, 'W': 0};
        }
        if (att.status == 'P') {
          countsByDate[att.date]!['P'] = countsByDate[att.date]!['P']! + 1;
        } else if (att.status == 'A') {
          countsByDate[att.date]!['A'] = countsByDate[att.date]!['A']! + 1;
        } else if (att.status == 'H') {
          countsByDate[att.date]!['H'] = countsByDate[att.date]!['H']! + 1;
        } else if (att.status == 'W') {
          countsByDate[att.date]!['W'] = countsByDate[att.date]!['W']! + 1;
        }
      }
    }

    final sampleDate = grid.days.isNotEmpty ? grid.days.first.date : todayStr;
    final sample = DateTime.parse(sampleDate);
    final year = sample.year;
    final month = sample.month;
    final startOffset = DateTime(year, month, 1).weekday % 7;
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final weekdays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          // Weekday headers
          Row(
            children: weekdays
                .asMap()
                .entries
                .map(
                  (entry) => Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: entry.key == 0
                            ? const Color(0xFFFEF2F2)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: entry.key == 0
                              ? const Color(0xFFFECACA)
                              : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Text(
                        entry.value,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: entry.key == 0
                              ? const Color(0xFFDC2626)
                              : const Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 4),
          // Calendar grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 0.75,
              crossAxisSpacing: 4,
              mainAxisSpacing: 4,
            ),
            itemCount: startOffset + daysInMonth,
            itemBuilder: (context, index) {
              if (index < startOffset) return const SizedBox.shrink();
              final day = index - startOffset + 1;
              final dateKey =
                  '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
              final isSunday = DateTime(year, month, day).weekday == 7;
              final isToday = dateKey == todayStr;
              final counts =
                  countsByDate[dateKey] ?? {'P': 0, 'A': 0, 'H': 0, 'W': 0};
              final isSelected = controller.selectedDate.value == dateKey;

              return GestureDetector(
                onTap: () {
                  _showAttendanceDateSheet(context, dateKey);
                },
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: isSunday ? const Color(0xFFFFFAFA) : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF2563EB)
                          : isSunday
                          ? const Color(0xFFFCA5A5) // more visible red border
                          : const Color(0xFFE2E8F0),
                      width: isSelected ? 2 : (isSunday ? 1.5 : 1),
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: const Color(
                                0xFF2563EB,
                              ).withValues(alpha: 0.2),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '$day',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: isSunday
                                  ? const Color(0xFFDC2626)
                                  : const Color(0xFF1E293B),
                            ),
                          ),
                          if (isToday)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFBBF24),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'T',
                                style: TextStyle(
                                  fontSize: 7,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            )
                          else if (isSunday)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDC2626),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'S',
                                style: TextStyle(
                                  fontSize: 7,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      if (counts['P']! > 0)
                        _calendarCount(
                          'P',
                          counts['P']!,
                          const Color(0xFF10B981),
                          const Color(0xFFD1FAE5),
                          const Color(0xFF047857),
                        ),
                      if (counts['A']! > 0)
                        _calendarCount(
                          'A',
                          counts['A']!,
                          const Color(0xFFEF4444),
                          const Color(0xFFFEE2E2),
                          const Color(0xFFB91C1C),
                        ),
                      if (counts['H']! > 0)
                        _calendarCount(
                          'H',
                          counts['H']!,
                          const Color(0xFF3B82F6),
                          const Color(0xFFDBEAFE),
                          const Color(0xFF1D4ED8),
                        ),
                      if (counts['W']! > 0)
                        _calendarCount(
                          'W',
                          counts['W']!,
                          const Color(0xFF7C3AED),
                          const Color(0xFFF5F3FF),
                          const Color(0xFF6D28D9),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  AttendanceEntry? _entryForDate(EmployeeAttendance employee, String date) {
    for (final entry in employee.attendance) {
      if (entry.date == date) return entry;
    }
    return null;
  }

  void _showAttendanceDateSheet(BuildContext context, String dateKey) {
    controller.selectDate(dateKey);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Obx(() {
        final employees = controller.filteredEmployees;
        final date = DateTime.tryParse(dateKey) ?? DateTime.now();
        final dayInfo = controller.getDayInfo(dateKey);
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final isFuture =
            dayInfo?.isFuture ??
            DateTime(date.year, date.month, date.day).isAfter(today);
        final counts = {'P': 0, 'A': 0, 'H': 0, 'W': 0};
        for (final employee in employees) {
          final status = employee.getStatusForDate(dateKey);
          if (counts.containsKey(status)) counts[status] = counts[status]! + 1;
        }

        return Container(
          height: MediaQuery.of(sheetContext).size.height * 0.9,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_month_outlined,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        DateFormat('EEE, d MMM yyyy').format(date),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ),
                    if (dayInfo?.isToday ?? false)
                      _dateBadge('Today', const Color(0xFFB45309)),
                    if (dayInfo?.isSunday ?? false) ...[
                      const SizedBox(width: 5),
                      _dateBadge('Sunday', const Color(0xFFB91C1C)),
                    ],
                    IconButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      icon: const Icon(Icons.close, size: 20),
                      tooltip: 'Close',
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Total: ${employees.length} employees',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _attendanceCount(
                      'Present',
                      counts['P']!,
                      const Color(0xFF16A34A),
                    ),
                    _attendanceCount(
                      'Absent',
                      counts['A']!,
                      const Color(0xFFDC2626),
                    ),
                    _attendanceCount(
                      'Half Day',
                      counts['H']!,
                      const Color(0xFF0284C7),
                    ),
                    _attendanceCount(
                      'Week Off',
                      counts['W']!,
                      const Color(0xFF7C3AED),
                    ),
                  ],
                ),
              ),
              if (!isFuture && employees.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: Row(
                    spacing: 5,
                    children: [
                      Expanded(
                        child: _bulkAttendanceButton(
                          'All Present',
                          const Color(0xFF16A34A),
                          () => controller.bulkUpdateAttendance(dateKey, 'P'),
                        ),
                      ),
                      Expanded(
                        child: _bulkAttendanceButton(
                          'All Absent',
                          const Color(0xFFDC2626),
                          () => controller.bulkUpdateAttendance(dateKey, 'A'),
                        ),
                      ),
                      Expanded(
                        child: _bulkAttendanceButton(
                          'Clear All',
                          const Color(0xFF64748B),
                          () => controller.bulkUpdateAttendance(dateKey, '-'),
                        ),
                      ),
                    ],
                  ),
                ),
              if (isFuture)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Future date — attendance is locked.',
                    style: TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              const Divider(height: 1),
              Expanded(
                child: employees.isEmpty
                    ? const Center(
                        child: Text(
                          'No employees found for this roster.',
                          style: TextStyle(color: Color(0xFF64748B)),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        itemCount: employees.length,
                        separatorBuilder: (context, index) =>
                            const Divider(height: 20),
                        itemBuilder: (context, index) {
                          final employee = employees[index];
                          final entry = _entryForDate(employee, dateKey);
                          final status = entry?.status ?? '-';
                          final joiningDate = _joiningDateOf(employee);
                          final isBeforeJoining =
                              joiningDate != null && date.isBefore(joiningDate);
                          final isPaid = entry?.isPaid ?? false;
                          final isProcessing =
                              controller.processingCell.value ==
                              '${employee.id}_$dateKey';
                          final isLocked =
                              isFuture ||
                              employee.isSuspended ||
                              isBeforeJoining ||
                              isPaid;
                          final lockMessage = isPaid
                              ? 'Paid · attendance locked'
                              : employee.isSuspended
                              ? 'Suspended · attendance locked'
                              : isBeforeJoining
                              ? 'Before joining date'
                              : isFuture
                              ? 'Future date'
                              : '';

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 20,
                                    backgroundColor: employee.isSuspended
                                        ? const Color(0xFFE2E8F0)
                                        : const Color(0xFFEBF5EC),
                                    child: employee.isSuspended
                                        ? const Icon(
                                            Icons.lock_outline,
                                            size: 16,
                                            color: Color(0xFF64748B),
                                          )
                                        : Text(
                                            employee.name.isEmpty
                                                ? '?'
                                                : employee.name[0]
                                                      .toUpperCase(),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              color: Color(0xFF15803D),
                                            ),
                                          ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          employee.name,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF1E293B),
                                          ),
                                        ),
                                        Text(
                                          [
                                                employee.role,
                                                if (employee
                                                    .designation
                                                    .isNotEmpty)
                                                  employee.designation,
                                              ]
                                              .where(
                                                (value) => value.isNotEmpty,
                                              )
                                              .join(' · '),
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Color(0xFF64748B),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  _attendanceStatusBadge(status),
                                ],
                              ),
                              const SizedBox(height: 9),
                              if (isLocked)
                                Padding(
                                  padding: const EdgeInsets.only(left: 50),
                                  child: Text(
                                    lockMessage,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF64748B),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                )
                              else
                                Padding(
                                  padding: const EdgeInsets.only(left: 50),
                                  child: Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: [
                                      _attendanceStatusChip(
                                        employee,
                                        entry,
                                        dateKey,
                                        status,
                                        'P',
                                        'Present',
                                        const Color(0xFF16A34A),
                                        isProcessing,
                                      ),
                                      _attendanceStatusChip(
                                        employee,
                                        entry,
                                        dateKey,
                                        status,
                                        'A',
                                        'Absent',
                                        const Color(0xFFDC2626),
                                        isProcessing,
                                      ),
                                      _attendanceStatusChip(
                                        employee,
                                        entry,
                                        dateKey,
                                        status,
                                        'H',
                                        'Half day',
                                        const Color(0xFF0284C7),
                                        isProcessing,
                                      ),
                                      _attendanceStatusChip(
                                        employee,
                                        entry,
                                        dateKey,
                                        status,
                                        'W',
                                        'Week off',
                                        const Color(0xFF7C3AED),
                                        isProcessing,
                                      ),
                                      _attendanceStatusChip(
                                        employee,
                                        entry,
                                        dateKey,
                                        status,
                                        '-',
                                        'Clear',
                                        const Color(0xFF64748B),
                                        isProcessing,
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _attendanceStatusChip(
    EmployeeAttendance employee,
    AttendanceEntry? entry,
    String dateKey,
    String currentStatus,
    String status,
    String label,
    Color color,
    bool isProcessing,
  ) {
    final selected = currentStatus == status;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      selectedColor: color.withValues(alpha: 0.12),
      side: BorderSide(color: selected ? color : const Color(0xFFE2E8F0)),
      labelStyle: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: selected ? color : const Color(0xFF475569),
      ),
      onSelected: isProcessing || selected
          ? null
          : (_) => controller.setAttendanceStatus(
              attendanceId: entry?.id ?? 0,
              currentDate: dateKey,
              status: status,
              staffId: employee.id,
            ),
    );
  }

  Widget _attendanceCount(String label, int count, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withValues(alpha: 0.25)),
    ),
    child: Text(
      '$label: $count',
      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
    ),
  );

  Widget _bulkAttendanceButton(
    String label,
    Color color,
    VoidCallback onPressed,
  ) => Obx(
    () => OutlinedButton(
      onPressed: controller.isBulkUpdatingAttendance.value ? null : onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        side: BorderSide(color: color.withValues(alpha: 0.35)),
        visualDensity: VisualDensity.compact,
      ),
      child: Text(
        controller.isBulkUpdatingAttendance.value ? 'Updating...' : label,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
      ),
    ),
  );

  Widget _dateBadge(String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color),
    ),
  );

  Widget _attendanceStatusBadge(String status) {
    String label;
    Color color;
    switch (status) {
      case 'P':
        label = 'Present';
        color = const Color(0xFF16A34A);
        break;
      case 'A':
        label = 'Absent';
        color = const Color(0xFFDC2626);
        break;
      case 'H':
        label = 'Half day';
        color = const Color(0xFF0284C7);
        break;
      case 'W':
        label = 'Week off';
        color = const Color(0xFF7C3AED);
        break;
      default:
        label = 'Not set';
        color = const Color(0xFF64748B);
    }
    return _dateBadge(label, color);
  }

  Widget _calendarCount(
    String label,
    int count,
    Color color,
    Color bgColor,
    Color textColor,
  ) => Container(
    margin: const EdgeInsets.only(bottom: 2),
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
    decoration: BoxDecoration(
      color: bgColor,
      borderRadius: BorderRadius.circular(4),
      border: Border.all(color: color.withValues(alpha: 0.3)),
    ),
    child: Text(
      '$label: $count',
      style: TextStyle(
        fontSize: 8,
        fontWeight: FontWeight.w700,
        color: textColor,
      ),
    ),
  );

  Widget _buildHeaderCell(
    String text, {
    double width = 100,
    bool center = false,
    bool isSunday = false,
    bool isToday = false,
  }) {
    debugPrint("REG sunday $isSunday");
    Color bgColor = const Color(0xFF1E293B);
    if (isToday) {
      bgColor = const Color(0xFF2563EB); // e.g. blue for today
    } else if (isSunday) {
      bgColor = const Color(0xFFDC2626); // red for Sunday
    }

    return Container(
      width: width,
      height: 44,
      alignment: center ? Alignment.center : Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(
          bottom: BorderSide(color: Colors.grey[300]!),
          right: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildGridEmployeeCell(EmployeeAttendance e) => Container(
    width: 140,
    height: 56,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          e.name,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E293B),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          e.role,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: Color(0xFF64748B),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    ),
  );

  Widget _buildEmptyRow() => Container(
    width: 140,
    height: 56,
    alignment: Alignment.center,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
    ),
    child: const Text(
      'No employees',
      style: TextStyle(
        fontSize: 11,
        color: Color(0xFF94A3B8),
        fontStyle: FontStyle.italic,
      ),
    ),
  );

  Widget _buildAttendanceCell(
    String status, {
    bool isFuture = false,
    bool isProcessing = false,
    bool isLocked = false,
    bool isSunday = false,
    bool isToday = false,
    bool isSelected = false,
    bool isBeforeJoining = false,
    VoidCallback? onTap,
  }) {
    Color bgColor;
    Color textColor;
    String label;

    switch (status) {
      case 'P':
        bgColor = const Color(0xFF10B981);
        textColor = Colors.white;
        label = 'P';
        break;
      case 'A':
        bgColor = const Color(0xFFEF4444);
        textColor = Colors.white;
        label = 'A';
        break;
      case 'H':
        bgColor = const Color(0xFF3B82F6);
        textColor = Colors.white;
        label = 'H';
        break;
      case 'W':
        bgColor = const Color(0xFF7C3AED);
        textColor = Colors.white;
        label = 'W';
        break;
      default:
        bgColor = const Color(0xFFE2E8F0);
        textColor = const Color(0xFF94A3B8);
        label = '-';
        break;
    }

    if (isBeforeJoining || isLocked) {
      return Container(
        width: 64,
        height: 56,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          border: Border(
            bottom: BorderSide(color: Colors.grey[200]!),
            right: BorderSide(color: Colors.grey[200]!),
          ),
        ),
        child: const Icon(
          Icons.lock_outline,
          size: 14,
          color: Color(0xFFCBD5E1),
        ),
      );
    }

    if (isFuture) {
      return Container(
        width: 64,
        height: 56,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          border: Border(
            bottom: BorderSide(color: Colors.grey[200]!),
            right: BorderSide(color: Colors.grey[200]!),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Color(0xFFCBD5E1),
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    return InkWell(
      onTap: onTap,
      child: Container(
        width: 64,
        height: 56,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isToday
              ? const Color(0xFFFFF7ED)
              : isSunday
              ? const Color(0xFFFEF2F2)
              : Colors.white,
          border: Border(
            bottom: BorderSide(color: Colors.grey[200]!),
            right: BorderSide(color: Colors.grey[200]!),
            left: isToday
                ? const BorderSide(color: Color(0xFFF59E0B), width: 2)
                : BorderSide.none,
          ),
        ),
        child: isProcessing
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Color(0xFF3B82F6),
                ),
              )
            : Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
      ),
    );
  }

  DateTime? _joiningDateOf(EmployeeAttendance employee) {
    var joiningDate = DateTime.tryParse(employee.joiningDate ?? '');
    if (joiningDate == null) {
      final staff = controller.staffList.firstWhereOrNull(
        (item) => item.id == employee.id,
      );
      joiningDate = DateTime.tryParse(staff?.joiningDate ?? '');
    }
    if (joiningDate == null) return null;
    return DateTime(joiningDate.year, joiningDate.month, joiningDate.day);
  }

  Widget _buildLegend() => Container(
    padding: const EdgeInsets.symmetric(vertical: 10),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border(top: BorderSide(color: Colors.grey[300]!)),
    ),
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(width: 12),
          _legendItem('P', 'Present(1st click)', const Color(0xFF10B981)),
          const SizedBox(width: 12),
          _legendItem('A', 'Absent(2nd click)', const Color(0xFFEF4444)),
          const SizedBox(width: 12),
          _legendItem('H', 'Half Day(3rd click)', const Color(0xFF3B82F6)),
          const SizedBox(width: 12),
          _legendItem('W', 'Week Off', const Color(0xFF7C3AED)),
          const SizedBox(width: 12),
          _legendItem('-', 'Clear', const Color(0xFF94A3B8)),
        ],
      ),
    ),
  );

  Widget _legendItem(String label, String text, Color color) => Row(
    children: [
      Container(
        width: 18,
        height: 18,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 9,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      const SizedBox(width: 4),
      Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: Color(0xFF64748B),
        ),
      ),
    ],
  );
}
