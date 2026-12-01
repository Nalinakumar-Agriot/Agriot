import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../model/attendance_grid_model.dart';
import '../model/staff_model.dart';
import '../repository/attendance_repository.dart';
import '../repository/staff_repository.dart';
import '../../../controller/module_management_controller.dart';

class Employee {
  final String id;
  final String name;
  final String role;
  final String phone;
  final String salaryType;
  final double salary;
  final String joiningDate;
  final String gender;
  final String status;
  double advancePaid;
  final List<String> assignedPlots;
  final String shiftStart;
  final String shiftEnd;
  final String supervisor;
  final String duty;

  Employee({
    required this.id,
    required this.name,
    required this.role,
    required this.phone,
    required this.salaryType,
    required this.salary,
    required this.joiningDate,
    required this.gender,
    this.status = 'On-Duty',
    this.advancePaid = 0.0,
    this.assignedPlots = const [],
    this.shiftStart = '08:00',
    this.shiftEnd = '17:00',
    this.supervisor = '',
    this.duty = '',
  });

  Employee copyWith({
    String? id,
    String? name,
    String? role,
    String? phone,
    String? salaryType,
    double? salary,
    String? joiningDate,
    String? gender,
    String? status,
    double? advancePaid,
    List<String>? assignedPlots,
    String? shiftStart,
    String? shiftEnd,
    String? supervisor,
    String? duty,
  }) => Employee(
    id: id ?? this.id,
    name: name ?? this.name,
    role: role ?? this.role,
    phone: phone ?? this.phone,
    salaryType: salaryType ?? this.salaryType,
    salary: salary ?? this.salary,
    joiningDate: joiningDate ?? this.joiningDate,
    gender: gender ?? this.gender,
    status: status ?? this.status,
    advancePaid: advancePaid ?? this.advancePaid,
    assignedPlots: assignedPlots ?? this.assignedPlots,
    shiftStart: shiftStart ?? this.shiftStart,
    shiftEnd: shiftEnd ?? this.shiftEnd,
    supervisor: supervisor ?? this.supervisor,
    duty: duty ?? this.duty,
  );

  static Employee fromStaffModel(StaffModel s) => Employee(
    id: s.id.toString(),
    name: s.name,
    role: s.role,
    phone: s.mobileNumber,
    salaryType: 'Daily',
    salary: double.tryParse(s.baseDailyRate) ?? 0,
    joiningDate:
        s.joiningDate ??
        (s.createdAt.isNotEmpty ? s.createdAt.substring(0, 10) : ''),
    gender: s.gender ?? 'N/A',
    status: s.isActive ? 'On-Duty' : 'Off-duty',
  );
}

class AttendanceRecord {
  final String date;
  final String employeeId;
  final String employeeName;
  String status;

  AttendanceRecord({
    required this.date,
    required this.employeeId,
    required this.employeeName,
    required this.status,
  });
}

class PayoutRecord {
  final String id;
  final String employeeId;
  final String employeeName;
  final String date;
  final double amount;
  final double deduction;
  final double incentive;
  final String paymentMethod;
  final String notes;

  PayoutRecord({
    required this.id,
    required this.employeeId,
    required this.employeeName,
    required this.date,
    required this.amount,
    required this.deduction,
    this.incentive = 0.0,
    this.paymentMethod = 'Cash',
    required this.notes,
  });

  double get netDisbursed => amount - deduction + incentive;

  String get monthYear {
    try {
      final parts = date.split('-');
      const months = [
        '',
        'January',
        'February',
        'March',
        'April',
        'May',
        'June',
        'July',
        'August',
        'September',
        'October',
        'November',
        'December',
      ];
      return '${months[int.parse(parts[1])]} ${parts[0]}';
    } catch (_) {
      return date;
    }
  }
}

class EmployeeController extends GetxController {
  final StaffRepository _staffRepository = StaffRepository();
  final AttendanceRepository _attendanceRepository = AttendanceRepository();
  final ScrollController dateScrollController = ScrollController();

  StaffRepository get staffRepository => _staffRepository;

  // API-backed staff list
  final RxList<StaffModel> staffList = <StaffModel>[].obs;
  final RxInt currentPage = 1.obs;
  final RxBool hasMore = false.obs;
  final RxBool isLoadingMore = false.obs;
  final Rx<StaffStats> stats = Rx<StaffStats>(
    StaffStats(total: 0, active: 0, suspended: 0, admins: 0),
  );

  // Legacy local state (for existing screens)
  final RxList<Employee> employees = <Employee>[].obs;
  final RxList<AttendanceRecord> attendanceRecords = <AttendanceRecord>[].obs;
  final RxList<PayoutRecord> payouts = <PayoutRecord>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isBulkUpdatingAttendance = false.obs;
  final RxString processingCell = ''.obs;
  final Rx<AttendanceGridResponse?> attendanceGrid =
      Rx<AttendanceGridResponse?>(null);

  // Attendance view state
  final RxBool showCalendarView = false.obs;
  final RxString selectedDate = ''.obs;
  final RxString selectedRoleFilter = ''.obs;
  final RxString selectedStatusFilter = ''.obs;
  final RxString selectedPeriod = 'day'.obs;
  final ModuleManagementController module = Get.find();
  @override
  void onClose() {
    _searchDebounce?.cancel();
    searchController.dispose();
    dateScrollController.dispose();
    super.onClose();
  }

  Future<void> fetchAvailableAcres({bool isedit = false}) async {
    await module.fetchAvailableLimits();
    if (!isedit) await showLandLimitWarningOnPageOpen();
  }

  Future<void> showLandLimitWarningOnPageOpen() async {
    // The add form performs the manager-specific check after role selection.
  }

  Future<void> fetchStaff({bool refresh = true}) async {
    if (refresh) {
      currentPage.value = 1;
    }
    isLoading.value = true;
    try {
      final query = searchQuery.value.trim();
      final response = await _staffRepository.getStaff(
        page: currentPage.value,
        pageSize: 15,
        search: query.isNotEmpty ? query : null,
      );
      final isFirstPage = refresh || currentPage.value == 1;
      if (isFirstPage) {
        staffList.value = response.results;
        employees.value = response.results
            .map((s) => Employee.fromStaffModel(s))
            .toList();
      } else {
        staffList.addAll(response.results);
        employees.addAll(
          response.results.map((s) => Employee.fromStaffModel(s)),
        );
      }
      hasMore.value = response.hasNext;
      stats.value = StaffStats.fromList(staffList);
    } catch (_) {
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMoreStaff() async {
    if (isLoadingMore.value || !hasMore.value || isLoading.value) return;
    isLoadingMore(true);
    currentPage.value++;
    try {
      await fetchStaff(refresh: false);
    } finally {
      isLoadingMore(false);
    }
  }

  Future<void> addStaff(
    StaffModel data, {
    String? documentFilePath,
    String? profileImagePath,
  }) async {
    try {
      final created = await _staffRepository.createStaff(
        data,
        documentFilePath: documentFilePath,
        profileImagePath: profileImagePath,
      );
      staffList.add(created);
      employees.add(Employee.fromStaffModel(created));
      stats.value = StaffStats.fromList(staffList);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateStaff(
    int id,
    StaffModel data, {
    String? documentFilePath,
    String? profileImagePath,
  }) async {
    try {
      final updated = await _staffRepository.updateStaff(
        id,
        data,
        documentFilePath: documentFilePath,
        profileImagePath: profileImagePath,
      );
      final idx = staffList.indexWhere((s) => s.id == id);
      if (idx != -1) staffList[idx] = updated;
      final empIdx = employees.indexWhere((e) => e.id == id.toString());
      if (empIdx != -1) employees[empIdx] = Employee.fromStaffModel(updated);
      stats.value = StaffStats.fromList(staffList);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteStaff(int id) async {
    try {
      await _staffRepository.deleteStaff(id);
      staffList.removeWhere((s) => s.id == id);
      employees.removeWhere((e) => e.id == id.toString());
      stats.value = StaffStats.fromList(staffList);
    } catch (e) {
      rethrow;
    }
  }

  // Legacy local CRUD
  void addEmployee(Employee emp) {
    employees.add(emp);
    final todayStr = _formatDate(DateTime.now());
    attendanceRecords.add(
      AttendanceRecord(
        date: todayStr,
        employeeId: emp.id,
        employeeName: emp.name,
        status: 'Present',
      ),
    );
  }

  void updateEmployee(Employee updatedEmp) {
    final index = employees.indexWhere((e) => e.id == updatedEmp.id);
    if (index != -1) employees[index] = updatedEmp;
  }

  void deleteEmployee(String id) {
    employees.removeWhere((e) => e.id == id);
    attendanceRecords.removeWhere((a) => a.employeeId == id);
    payouts.removeWhere((p) => p.employeeId == id);
  }

  // Search & Month navigation
  final RxString searchQuery = ''.obs;
  final searchController = TextEditingController();
  final RxInt currentMonth = DateTime.now().month.obs;
  final RxInt currentYear = DateTime.now().year.obs;
  Timer? _searchDebounce;

  void setSearch(String value) {
    searchQuery.value = value;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      fetchStaff(refresh: true);
    });
  }

  void clearSearch() {
    _searchDebounce?.cancel();
    searchController.clear();
    searchQuery.value = '';
    fetchStaff(refresh: true);
  }

  // Attendance
  Future<void> loadAttendanceGrid({int? month, int? year}) async {
    try {
      final m = month ?? currentMonth.value;
      final y = year ?? currentYear.value;
      currentMonth.value = m;
      currentYear.value = y;
      attendanceGrid.value = await _attendanceRepository.getMonthlyGrid(
        month: m,
        year: y,
      );
      _scrollToToday();
    } catch (_) {}
  }

  //scroll today
  void _scrollToToday() {
    debugPrint("REG1 today function->");

    final grid = attendanceGrid.value;

    if (grid == null) {
      debugPrint("REG2 grid is null");
      return;
    }

    final todayIndex = grid.days.indexWhere((d) => d.isToday);

    if (todayIndex == -1) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!dateScrollController.hasClients) return;

      const double itemWidth = 64.0;

      final targetOffset = todayIndex * itemWidth;

      final maxOffset = dateScrollController.position.maxScrollExtent;

      dateScrollController.animateTo(
        targetOffset.clamp(0.0, maxOffset),
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  void previousMonth() {
    if (currentMonth.value == 1) {
      loadAttendanceGrid(month: 12, year: currentYear.value - 1);
    } else {
      loadAttendanceGrid(
        month: currentMonth.value - 1,
        year: currentYear.value,
      );
    }
  }

  void nextMonth() {
    final now = DateTime.now();
    final nextM = currentMonth.value == 12 ? 1 : currentMonth.value + 1;
    final nextY = currentMonth.value == 12
        ? currentYear.value + 1
        : currentYear.value;
    if (nextY > now.year || (nextY == now.year && nextM > now.month)) return;
    loadAttendanceGrid(month: nextM, year: nextY);
  }

  bool get isLatestMonth =>
      currentYear.value == DateTime.now().year &&
      currentMonth.value == DateTime.now().month;

  // Stats computed from grid
  int get presentCount {
    if (attendanceGrid.value == null) return 0;
    final dateKeys = _getTargetDateKeys();
    int count = 0;
    for (final emp in _filteredEmployees) {
      for (final dk in dateKeys) {
        final status = emp.getStatusForDate(dk);
        if (status == 'P') count++;
      }
    }
    return count;
  }

  int get absentCount {
    if (attendanceGrid.value == null) return 0;
    final dateKeys = _getTargetDateKeys();
    int count = 0;
    for (final emp in _filteredEmployees) {
      for (final dk in dateKeys) {
        final status = emp.getStatusForDate(dk);
        if (status == 'A') count++;
      }
    }
    return count;
  }

  int get halfDayCount {
    if (attendanceGrid.value == null) return 0;
    final dateKeys = _getTargetDateKeys();
    int count = 0;
    for (final emp in _filteredEmployees) {
      for (final dk in dateKeys) {
        final status = emp.getStatusForDate(dk);
        if (status == 'H') count++;
      }
    }
    return count;
  }

  double get attendanceRate {
    final total = presentCount + absentCount + halfDayCount;
    if (total == 0) return 0;
    final effective = presentCount + (halfDayCount * 0.5);
    return (effective / total * 100);
  }

  List<EmployeeAttendance> get _filteredEmployees {
    final grid = attendanceGrid.value;
    if (grid == null) return [];
    var list = grid.employees.toList();
    final q = searchQuery.value.toLowerCase();
    if (q.isNotEmpty) {
      list = list
          .where(
            (e) =>
                e.name.toLowerCase().contains(q) ||
                e.role.toLowerCase().contains(q),
          )
          .toList();
    }
    final role = selectedRoleFilter.value;
    if (role.isNotEmpty) {
      list = list.where((e) => e.role == role).toList();
    }
    return list;
  }

  List<EmployeeAttendance> get filteredEmployees => _filteredEmployees;

  List<String> get uniqueRoles {
    final grid = attendanceGrid.value;
    if (grid == null) return [];
    return grid.employees
        .map((e) => e.role)
        .where((r) => r.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
  }

  List<String> _getTargetDateKeys() {
    final grid = attendanceGrid.value;
    if (grid == null) return [];
    final today = DateTime.now();
    final todayStr =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    final period = selectedPeriod.value;
    final dateStr = selectedDate.value.isNotEmpty
        ? selectedDate.value
        : todayStr;

    if (period == 'day') {
      return [dateStr];
    } else if (period == 'week') {
      final d = DateTime.parse(dateStr);
      final dayOfWeek = d.weekday;
      final monday = d.subtract(Duration(days: dayOfWeek - 1));
      final keys = <String>[];
      for (int i = 0; i < 7; i++) {
        final wd = monday.add(Duration(days: i));
        final k =
            '${wd.year}-${wd.month.toString().padLeft(2, '0')}-${wd.day.toString().padLeft(2, '0')}';
        if (grid.days.any((x) => x.date == k)) keys.add(k);
      }
      return keys.isNotEmpty ? keys : [dateStr];
    } else {
      return grid.days.map((d) => d.date).toList();
    }
  }

  void toggleView() {
    showCalendarView.value = !showCalendarView.value;
  }

  void selectDate(String dateKey) {
    selectedDate.value = dateKey;
  }

  void setPeriod(String period) {
    selectedPeriod.value = period;
  }

  void setRoleFilter(String? role) {
    selectedRoleFilter.value = role ?? '';
  }

  void setStatusFilter(String? status) {
    selectedStatusFilter.value = status ?? '';
  }

  void clearFilters() {
    searchQuery.value = '';
    selectedRoleFilter.value = '';
    selectedStatusFilter.value = '';
  }

  Future<void> bulkUpdateAttendance(String date, String status) async {
    if (isBulkUpdatingAttendance.value) return;
    if (getDayInfo(date)?.isFuture ?? false) {
      Get.snackbar(
        'Future Date',
        'Cannot mark attendance for future dates.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    isBulkUpdatingAttendance.value = true;
    try {
      final result = await _attendanceRepository.bulkUpdateAttendance(
        date: date,
        status: status,
      );
      await loadAttendanceGrid(
        month: currentMonth.value,
        year: currentYear.value,
      );
      final skippedJoining = result['skipped_joining']!;
      final skippedPaid = result['skipped_paid']!;
      final skippedMessages = <String>[
        if (skippedJoining > 0) '$skippedJoining before joining date',
        if (skippedPaid > 0) '$skippedPaid already paid',
      ];
      final message = [
        'Updated ${result['count']!} employee(s) for $date.',
        if (skippedMessages.isNotEmpty)
          'Skipped ${skippedMessages.join(' and ')}.',
      ].join(' ');
      Get.snackbar(
        'Success',
        message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF10B981),
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
    } finally {
      isBulkUpdatingAttendance.value = false;
    }
  }

  AttendanceDay? getDayInfo(String dateKey) {
    final grid = attendanceGrid.value;
    if (grid == null) return null;
    try {
      return grid.days.firstWhere((d) => d.date == dateKey);
    } catch (_) {
      return null;
    }
  }

  String _formatDate(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  List<AttendanceRecord> getAttendanceForDate(String date) =>
      attendanceRecords.where((r) => r.date == date).toList();

  final Map<String, int> _attendanceApiIds = {};

  void updateAttendance(String date, String employeeId, String newStatus) {
    final recordIndex = attendanceRecords.indexWhere(
      (r) => r.date == date && r.employeeId == employeeId,
    );
    if (recordIndex != -1) {
      attendanceRecords[recordIndex].status = newStatus;
      attendanceRecords.refresh();
    } else {
      final emp = employees.firstWhere((e) => e.id == employeeId);
      attendanceRecords.add(
        AttendanceRecord(
          date: date,
          employeeId: employeeId,
          employeeName: emp.name,
          status: newStatus,
        ),
      );
    }
    _syncAttendanceToApi(date, employeeId, newStatus);
  }

  Future<void> _syncAttendanceToApi(
    String date,
    String employeeId,
    String status,
  ) async {
    final staffId = _parseStaffId(employeeId);
    if (staffId == null) return;
    final apiStatus = _uiStatusToApi(status);
    final key = '${date}_$employeeId';
    final existingId = _attendanceApiIds[key];
    try {
      if (existingId != null) {
        await _attendanceRepository.updateAttendance(
          id: existingId,
          status: apiStatus,
        );
      } else {
        final result = await _attendanceRepository.createAttendance(
          date: date,
          status: apiStatus,
          staff: staffId,
        );
        _attendanceApiIds[key] = result.id;
      }
    } catch (_) {}
  }

  int? _parseStaffId(String employeeId) {
    try {
      return int.parse(employeeId);
    } catch (_) {
      return null;
    }
  }

  String _uiStatusToApi(String status) {
    switch (status) {
      case 'Present':
        return 'P';
      case 'Absent':
        return 'A';
      case 'Holiday':
        return 'H';
      case 'Week Off':
        return 'W';
      case 'Pending':
        return '-';
      default:
        return status; // passthrough 'P', 'A', 'H', 'W', '-'
    }
  }

  String _nextStatus(String current) {
    switch (current) {
      case 'P':
        return 'A';
      case 'A':
        return 'H';
      case 'H':
        return 'W';
      case 'W':
        return '-';
      case '-':
        return 'P';
      case 'Present':
        return 'A';
      case 'Absent':
        return 'H';
      default:
        return 'P';
    }
  }

  Future<void> cycleAttendanceStatus({
    required int attendanceId,
    required String currentDate,
    required String currentStatus,
    required int staffId,
  }) async {
    await setAttendanceStatus(
      attendanceId: attendanceId,
      currentDate: currentDate,
      status: _nextStatus(currentStatus),
      staffId: staffId,
    );
  }

  Future<void> setAttendanceStatus({
    required int attendanceId,
    required String currentDate,
    required String status,
    required int staffId,
  }) async {
    final cellKey = '${staffId}_$currentDate';
    if (processingCell.value == cellKey) return;

    final dayInfo = getDayInfo(currentDate);
    if (dayInfo?.isFuture ?? false) {
      Get.snackbar(
        'Future Date',
        'Cannot mark attendance for future dates.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    EmployeeAttendance? employee;
    for (final item in attendanceGrid.value?.employees ?? []) {
      if (item.id == staffId) {
        employee = item;
        break;
      }
    }
    if (employee?.isSuspended ?? false) {
      Get.snackbar(
        'Attendance Locked',
        'Cannot mark attendance for suspended staff.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final joiningDate = DateTime.tryParse(employee?.joiningDate ?? '');
    final attendanceDate = DateTime.tryParse(currentDate);
    if (joiningDate != null &&
        attendanceDate != null &&
        attendanceDate.isBefore(
          DateTime(joiningDate.year, joiningDate.month, joiningDate.day),
        )) {
      Get.snackbar(
        'Before Joining Date',
        'Cannot mark attendance before this employee joined.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    var paidAttendance = false;
    for (final entry in employee?.attendance ?? []) {
      if (entry.date == currentDate) {
        paidAttendance = entry.isPaid;
        break;
      }
    }
    if (paidAttendance) {
      Get.snackbar(
        'Attendance Locked',
        'Attendance is locked after payroll payment.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    processingCell.value = cellKey;
    final apiStatus = _uiStatusToApi(status);
    try {
      if (apiStatus == '-') {
        if (attendanceId > 0) {
          await _attendanceRepository.deleteAttendance(id: attendanceId);
        }
      } else if (attendanceId > 0) {
        await _attendanceRepository.updateAttendance(
          id: attendanceId,
          status: apiStatus,
        );
      } else {
        await _attendanceRepository.createAttendance(
          date: currentDate,
          status: apiStatus,
          staff: staffId,
        );
      }
      await loadAttendanceGrid(
        month: currentMonth.value,
        year: currentYear.value,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update attendance: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
    } finally {
      processingCell.value = '';
    }
  }

  // Advances & Payouts (legacy)
  void addAdvance(String employeeId, double amount) {
    final index = employees.indexWhere((e) => e.id == employeeId);
    if (index != -1) {
      final emp = employees[index];
      employees[index] = emp.copyWith(advancePaid: emp.advancePaid + amount);
    }
  }

  void deductAdvance(String employeeId, double amount) {
    final index = employees.indexWhere((e) => e.id == employeeId);
    if (index != -1) {
      final emp = employees[index];
      employees[index] = emp.copyWith(
        advancePaid: (emp.advancePaid - amount).clamp(0, double.infinity),
      );
    }
  }

  void processPayout(PayoutRecord record) {
    payouts.insert(0, record);
    if (record.deduction > 0) {
      deductAdvance(record.employeeId, record.deduction);
    }
  }

  double getEmployeeWorkingDays(String employeeId, int month, int year) =>
      attendanceRecords
          .where((r) {
            if (r.employeeId != employeeId) return false;
            try {
              final parts = r.date.split('-');
              return int.parse(parts[0]) == year &&
                  int.parse(parts[1]) == month &&
                  r.status == 'Present';
            } catch (_) {
              return false;
            }
          })
          .fold(0.0, (sum, r) => sum + 1);

  double calculateUnpaidEarnings(Employee emp) {
    if (emp.salaryType == 'Daily') {
      final days = attendanceRecords
          .where((r) {
            if (r.employeeId != emp.id) return false;
            final alreadyPaid = payouts.any(
              (p) => p.employeeId == emp.id && p.date.compareTo(r.date) >= 0,
            );
            return !alreadyPaid && r.status == 'Present';
          })
          .fold(0.0, (sum, r) => sum + 1);
      return days * emp.salary;
    } else {
      return emp.salary - emp.advancePaid;
    }
  }
}
