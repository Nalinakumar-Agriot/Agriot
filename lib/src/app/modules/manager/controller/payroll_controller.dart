import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../model/payroll_model.dart';
import '../repository/payroll_repository.dart';
import 'advance_controller.dart';

class PayrollController extends GetxController {
  final PayrollRepository _repository = PayrollRepository();
  final _dateFormat = DateFormat('yyyy-MM-dd');

  // Pending advances (unpaid advance records) seeded into the run sheet
  Worker? _pendingAdvancesWorker;
  final _seededAdvances = <int, double>{};

  final payrolls = <PayrollRecord>[].obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  // Payroll Run Sheet
  final runSheet = <PayrollRunSheetItem>[].obs;
  final runSheetMonth = ''.obs;
  final isRunSheetLoading = false.obs;
  final runSheetFromDate = DateTime.now()
      .subtract(const Duration(days: 30))
      .obs;
  final runSheetToDate = DateTime.now().obs;
  final runSheetDraftFromDate = DateTime.now()
      .subtract(const Duration(days: 30))
      .obs;
  final runSheetDraftToDate = DateTime.now().obs;
  final isProcessing = false.obs;

  // Bulk selection
  final selectedIds = <int>{}.obs;
  final editedRates = <int, TextEditingController>{}.obs;
  final editedFrequencies = <int, String>{}.obs;
  final editedAdvances = <int, TextEditingController>{}.obs;
  final editedIncentives = <int, TextEditingController>{}.obs;
  final incentiveEnabledIds = <int>{}.obs;

  final historyFromDate = Rxn<DateTime>();
  final historyToDate = Rxn<DateTime>();
  final historyEmployeeId = Rxn<int>();

  // Pagination
  final currentPage = 1.obs;
  final pageSize = 20.obs;
  final totalCount = 0.obs;
  final hasNextPage = false.obs;
  final hasPreviousPage = false.obs;

  bool get allSelected =>
      runSheet.isNotEmpty &&
      runSheet.every(
        (item) =>
            item.alreadyPaid ||
            item.isSuspended ||
            selectedIds.contains(item.id),
      );

  bool get hasSelection => selectedIds.isNotEmpty;

  @override
  void onInit() {
    super.onInit();
    fetchRunSheet();
    fetchPayrolls();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _watchPendingAdvances(),
    );
  }

  @override
  void onClose() {
    _pendingAdvancesWorker?.dispose();
    for (final c in editedRates.values) {
      c.dispose();
    }
    for (final c in editedAdvances.values) {
      c.dispose();
    }
    for (final c in editedIncentives.values) {
      c.dispose();
    }
    super.onClose();
  }

  Future<void> fetchPayrolls({int? page}) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final targetPage = page ?? currentPage.value;
      final response = await _repository.getPayrolls(
        page: targetPage,
        pageSize: pageSize.value,
        staff: historyEmployeeId.value,
        start: historyFromDate.value == null
            ? null
            : _dateFormat.format(historyFromDate.value!),
        end: historyToDate.value == null
            ? null
            : _dateFormat.format(historyToDate.value!),
      );

      payrolls.value = response.results;
      totalCount.value = response.count;
      hasNextPage.value = response.next != null;
      hasPreviousPage.value = response.previous != null;
      currentPage.value = targetPage;
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadNextPage() async {
    if (hasNextPage.value && !isLoading.value) {
      await fetchPayrolls(page: currentPage.value + 1);
    }
  }

  Future<void> loadPreviousPage() async {
    if (hasPreviousPage.value && !isLoading.value) {
      await fetchPayrolls(page: currentPage.value - 1);
    }
  }

  Future<void> refreshPayrolls() async {
    await fetchPayrolls(page: 1);
  }

  Future<void> fetchRunSheet({DateTime? fromDate, DateTime? toDate}) async {
    final start = fromDate ?? runSheetFromDate.value;
    final end = toDate ?? runSheetToDate.value;
    isRunSheetLoading(true);
    try {
      final response = await _repository.getRunSheet(
        fromDate: start,
        toDate: end,
      );
      runSheet.value = response.sheet;
      runSheetMonth.value = response.month;
      runSheetFromDate.value = DateTime(start.year, start.month, start.day);
      runSheetToDate.value = DateTime(end.year, end.month, end.day);
      runSheetDraftFromDate.value = runSheetFromDate.value;
      runSheetDraftToDate.value = runSheetToDate.value;
      _initEditableFields();
    } catch (error) {
      Get.snackbar(
        'Unable to load payroll',
        error.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isRunSheetLoading(false);
    }
  }

  Future<void> applyRunSheetDateFilter() async {
    if (runSheetDraftFromDate.value.isAfter(runSheetDraftToDate.value)) {
      Get.snackbar(
        'Invalid date range',
        'The end date must be on or after the start date.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    await fetchRunSheet(
      fromDate: runSheetDraftFromDate.value,
      toDate: runSheetDraftToDate.value,
    );
  }

  Future<void> resetRunSheetDateFilter() async {
    final today = DateTime.now();
    final end = DateTime(today.year, today.month, today.day);
    final start = end.subtract(const Duration(days: 30));
    runSheetDraftFromDate.value = start;
    runSheetDraftToDate.value = end;
    await fetchRunSheet(fromDate: start, toDate: end);
  }

  Future<void> applyHistoryFilters() async {
    final start = historyFromDate.value;
    final end = historyToDate.value;
    if (start != null && end != null && start.isAfter(end)) {
      Get.snackbar(
        'Invalid date range',
        'Paid through must be on or after Paid from.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    currentPage.value = 1;
    await fetchPayrolls(page: 1);
  }

  Future<void> resetHistoryFilters() async {
    historyFromDate.value = null;
    historyToDate.value = null;
    historyEmployeeId.value = null;
    await applyHistoryFilters();
  }

  void _initEditableFields() {
    selectedIds.clear();
    incentiveEnabledIds.clear();
    for (final item in runSheet) {
      if (!editedRates.containsKey(item.id)) {
        editedRates[item.id] = TextEditingController(
          text: item.baseRateDouble.toStringAsFixed(0),
        );
      }
      editedFrequencies[item.id] = item.salaryFrequency;
      if (!editedAdvances.containsKey(item.id)) {
        editedAdvances[item.id] = TextEditingController(text: item.advance);
      } else {
        editedAdvances[item.id]!.text = item.advance;
      }
      if (!editedIncentives.containsKey(item.id)) {
        editedIncentives[item.id] = TextEditingController(text: '0');
      } else {
        editedIncentives[item.id]!.text = '0';
      }
    }
    _prefillPendingAdvances();
  }

  /// Ensures the advances list is loaded and keeps the run sheet advance
  /// inputs in sync with any pending (unpaid) advances.
  void _watchPendingAdvances() {
    if (!Get.isRegistered<AdvanceController>()) return;
    final advanceController = Get.find<AdvanceController>();
    if (advanceController.advances.isEmpty &&
        !advanceController.isLoading.value) {
      advanceController.fetchAdvances();
    }
    _pendingAdvancesWorker = ever(
      advanceController.advances,
      (_) => _prefillPendingAdvances(),
    );
    _prefillPendingAdvances();
  }

  /// Sum of unpaid advance amounts for a staff member.
  double pendingAdvanceFor(int staffId) {
    final item = runSheet.firstWhereOrNull((item) => item.id == staffId);
    if (item != null) {
      return (double.tryParse(item.advance) ?? 0).clamp(0, double.infinity);
    }
    if (!Get.isRegistered<AdvanceController>()) return 0;
    var total = 0.0;
    for (final advance in Get.find<AdvanceController>().advances) {
      if (!advance.isPaid && advance.staff == staffId) {
        total += advance.remainingBalanceDouble;
      }
    }
    return total;
  }

  String formatAdvanceAmount(double amount) =>
      amount % 1 == 0 ? amount.toStringAsFixed(0) : amount.toStringAsFixed(2);

  static bool isAdvanceAmountWithinLimit(double amount, double maximum) =>
      amount.isFinite &&
      maximum.isFinite &&
      amount >= 0 &&
      maximum >= 0 &&
      amount <= maximum;

  /// Prefills the advance input with the pending balance, clearing settled
  /// advances and clamping edited values if the available balance decreases.
  void _prefillPendingAdvances() {
    final pendingByStaff = <int, double>{};
    for (final item in runSheet) {
      final pending = double.tryParse(item.advance) ?? 0;
      if (pending > 0) pendingByStaff[item.id] = pending;
    }
    for (final item in runSheet) {
      final ctrl = editedAdvances[item.id];
      if (ctrl == null) continue;
      final pending = pendingByStaff[item.id] ?? 0;
      final current = double.tryParse(ctrl.text) ?? 0;
      if (pending <= 0) {
        ctrl.clear();
        _seededAdvances.remove(item.id);
        continue;
      }

      final seeded = _seededAdvances[item.id];
      final isUntouched = seeded != null ? current == seeded : current == 0;
      if (!current.isFinite ||
          current < 0 ||
          current > pending ||
          isUntouched) {
        ctrl.text = formatAdvanceAmount(pending);
        _seededAdvances[item.id] = pending;
      }
    }
  }

  double getDailyRate(int itemId) {
    final rate = double.tryParse(editedRates[itemId]?.text ?? '0') ?? 0;
    final freq = editedFrequencies[itemId] ?? 'Daily';
    switch (freq) {
      case 'Monthly':
        return rate / 30.0;
      case 'Weekly':
        return rate / 6.0;
      default:
        return rate;
    }
  }

  double computeGross(int itemId) {
    final item = runSheet.firstWhereOrNull((i) => i.id == itemId);
    if (item == null) return 0;
    final dailyRate = getDailyRate(itemId);
    return dailyRate * item.totalWorked;
  }

  double computeNetPay(int itemId) {
    final gross = computeGross(itemId);
    final advance = double.tryParse(editedAdvances[itemId]?.text ?? '0') ?? 0;
    final incentive = incentiveEnabledIds.contains(itemId)
        ? (double.tryParse(editedIncentives[itemId]?.text ?? '0') ?? 0).clamp(
            0,
            99999,
          )
        : 0;
    return (gross - advance + incentive).clamp(0, double.infinity);
  }

  void setIncentiveEnabled(int itemId, bool enabled) {
    if (enabled) {
      incentiveEnabledIds.add(itemId);
    } else {
      incentiveEnabledIds.remove(itemId);
      editedIncentives[itemId]?.text = '0';
    }
  }

  void toggleSelectAll() {
    if (allSelected) {
      selectedIds.clear();
    } else {
      for (final item in runSheet) {
        if (!item.alreadyPaid && !item.isSuspended) {
          selectedIds.add(item.id);
        }
      }
    }
  }

  void toggleSelection(int id) {
    if (selectedIds.contains(id)) {
      selectedIds.remove(id);
    } else {
      selectedIds.add(id);
    }
  }

  void setFrequency(int itemId, String? freq) {
    if (freq != null) {
      editedFrequencies[itemId] = freq;
    }
  }

  Future<void> executePaycheck({
    required PayrollRunSheetItem item,
    required String method,
    required DateTime paymentDate,
    String advance = '',
    String incentive = '0',
  }) async {
    if (isProcessing.value) return;
    isProcessing.value = true;
    final adv = advance.isNotEmpty ? advance : item.advance;
    final dailyRate = getDailyRate(item.id);
    final gross = (dailyRate * item.totalWorked).toStringAsFixed(2);
    final advVal = double.tryParse(adv) ?? 0;
    final incVal = double.tryParse(incentive) ?? 0;
    final net = ((double.tryParse(gross) ?? 0) - advVal + incVal)
        .toStringAsFixed(2);
    try {
      await _repository.executePaycheck(
        staffId: item.id,
        presentDays: item.totalWorked,
        gross: gross,
        advance: adv,
        incentive: incentive,
        netPay: net,
        method: method,
        fromDate: runSheetFromDate.value,
        toDate: runSheetToDate.value,
        paymentDate: paymentDate,
      );
      await fetchRunSheet();
      if (Get.isRegistered<AdvanceController>()) {
        await Get.find<AdvanceController>().fetchAdvances(page: 1);
      }
      await fetchPayrolls(page: 1);
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to disburse: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> saveRateFrequency(int itemId) async {
    final item = runSheet.firstWhereOrNull((i) => i.id == itemId);
    if (item == null) return;
    final rate = editedRates[itemId]?.text ?? item.baseRate;
    final freq = editedFrequencies[itemId] ?? item.salaryFrequency;
    try {
      await _repository.updateEmployeeRate(
        staffId: itemId,
        rate: rate,
        frequency: freq,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to save rate: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
    }
  }

  Future<void> bulkDisburse(
    String method, {
    required DateTime paymentDate,
  }) async {
    if (selectedIds.isEmpty || isProcessing.value) return;

    for (final id in selectedIds) {
      final item = runSheet.firstWhereOrNull((i) => i.id == id);
      if (item == null || item.alreadyPaid || item.isSuspended) continue;

      final text = editedAdvances[id]?.text.trim() ?? '';
      final advance = text.isEmpty ? 0.0 : double.tryParse(text);
      final maximum = pendingAdvanceFor(id);
      if (advance == null || !isAdvanceAmountWithinLimit(advance, maximum)) {
        Get.snackbar(
          'Invalid advance deduction',
          'For ${item.name}, the amount cannot exceed the pending advance of ₹${formatAdvanceAmount(maximum)}.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }
    }

    isProcessing.value = true;

    final items = <Map<String, dynamic>>[];
    for (final id in selectedIds) {
      final item = runSheet.firstWhereOrNull((i) => i.id == id);
      if (item == null || item.alreadyPaid || item.isSuspended) continue;

      final dailyRate = getDailyRate(id);
      final gross = dailyRate * item.totalWorked;
      final advance = double.tryParse(editedAdvances[id]?.text ?? '0') ?? 0;
      final incentive = incentiveEnabledIds.contains(id)
          ? (double.tryParse(editedIncentives[id]?.text ?? '0') ?? 0).clamp(
              0,
              99999,
            )
          : 0;
      final net = (gross - advance + incentive).clamp(0, double.infinity);

      items.add({
        'employee_id': item.id,
        'name': item.name,
        'advance': advance,
        'incentive': incentive,
        'gross': gross,
        'present': item.totalWorked,
        'net_pay': net,
      });
    }

    try {
      final result = await _repository.bulkExecutePaycheck(
        items: items,
        method: method,
        fromDate: runSheetFromDate.value,
        toDate: runSheetToDate.value,
        paymentDate: paymentDate,
      );
      final created = result['created'] ?? 0;
      final failed = result['failed'] as List<dynamic>? ?? [];
      selectedIds.clear();
      await fetchRunSheet();
      if (Get.isRegistered<AdvanceController>()) {
        await Get.find<AdvanceController>().fetchAdvances(page: 1);
      }
      await fetchPayrolls(page: 1);
      if (failed.isEmpty) {
        Get.snackbar(
          'Success',
          '$created payroll(s) disbursed successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'Partial payout',
          '$created succeeded, ${failed.length} failed: ${failed.join(', ')}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFEF4444),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to bulk disburse: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
    } finally {
      isProcessing.value = false;
    }
  }
}
