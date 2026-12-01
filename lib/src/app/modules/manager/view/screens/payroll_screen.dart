import 'package:argiot/src/app/widgets/custom_app_bar.dart';
import 'package:argiot/src/app/widgets/inputfiled_lable_text.dart';
import 'package:argiot/src/app/widgets/searchable_dropdown.dart';
import 'package:argiot/src/app/routes/app_routes.dart';
import 'package:argiot/src/core/app_colors.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../controller/payroll_controller.dart';
import '../../controller/advance_controller.dart';
import '../../model/payroll_model.dart';
import '../../model/advance_model.dart';

class PayrollScreen extends StatelessWidget {
  const PayrollScreen({super.key});

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 3,
    child: Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(
        titleText: 'Payment',
        centerTitle: true,
        bottom: TabBar(
          indicatorColor: Color(0xFF005C3A),
          indicatorWeight: 3,
          labelColor: Colors.black,
          unselectedLabelColor: Colors.black54,
          labelStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          unselectedLabelStyle: TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 13,
          ),
          tabs: [
            Tab(text: 'Payroll Runs'),
            Tab(text: 'Advances'),
            Tab(text: 'Payroll History'),
          ],
        ),
      ),
      body: TabBarView(
        children: [_PayrollRunsTab(), _AdvancesTab(), _PayrollHistoryTab()],
      ),
    ),
  );
}

Future<DateTime?> _pickPayrollFilterDate(
  BuildContext context,
  DateTime? initialDate,
) => showDatePicker(
  context: context,
  initialDate: initialDate ?? DateTime.now(),
  firstDate: DateTime(2000),
  lastDate: DateTime(2100),
);

Widget _buildPayrollFilterDateField({
  required String label,
  required DateTime? date,
  required VoidCallback onTap,
}) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    InputfiledLableText(label),
    const SizedBox(height: 6),
    InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: InputDecorator(
        decoration: _payrollFilterFieldDecoration(
          suffixIcon: const Icon(
            Icons.calendar_today_outlined,
            size: 16,
            color: Color(0xFF7B8D99),
          ),
        ),
        child: Text(
          date == null ? 'Select date' : DateFormat('dd MMM yyyy').format(date),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13,
            color: date == null
                ? const Color(0xFFA0AAB4)
                : const Color(0xFF1A1A2E),
          ),
        ),
      ),
    ),
  ],
);

InputDecoration _payrollFilterFieldDecoration({
  String? hintText,
  Widget? suffixIcon,
}) => InputDecoration(
  hintText: hintText,
  hintStyle: const TextStyle(color: Color(0xFFA0AAB4), fontSize: 12),
  suffixIcon: suffixIcon,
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
    borderSide: const BorderSide(color: AppColors.green),
  ),
  disabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: const BorderSide(color: Color(0xFFE8ECF2)),
  ),
  filled: true,
  fillColor: Colors.white,
);

Widget _buildPayrollFilterBottomSheet({
  required BuildContext context,
  required IconData icon,
  required String title,
  required String subtitle,
  required List<Widget> fields,
  required String resetLabel,
  required String applyLabel,
  required VoidCallback? onReset,
  required VoidCallback? onApply,
}) => Container(
  height: MediaQuery.of(context).size.height * 0.72,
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
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.green.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: AppColors.green, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF7B8D99),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close),
              tooltip: 'Close',
            ),
          ],
        ),
      ),
      const Divider(height: 1),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          children: fields,
        ),
      ),
      const Divider(height: 1),
      Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          10,
          16,
          12 + MediaQuery.of(context).padding.bottom,
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: onReset,
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF5A6B7C),
                  side: const BorderSide(color: Color(0xFFE8ECF2)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(resetLabel),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: onApply,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.green,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(applyLabel),
              ),
            ),
          ],
        ),
      ),
    ],
  ),
);

class _PayrollRunsTab extends GetView<PayrollController> {
  Future<DateTime?> _pickDate(DateTime initialDate) => showDatePicker(
    context: Get.context!,
    initialDate: initialDate,
    firstDate: DateTime(2000),
    lastDate: DateTime(2100),
  );

  Widget _paymentDateButton(Rx<DateTime> selectedDate) => Obx(
    () => OutlinedButton.icon(
      onPressed: () async {
        final date = await _pickDate(selectedDate.value);
        if (date != null) {
          selectedDate.value = DateTime(date.year, date.month, date.day);
        }
      },
      icon: const Icon(Icons.calendar_today_outlined, size: 16),
      label: Text(
        'Payment date: ${DateFormat('dd MMM yyyy').format(selectedDate.value)}',
      ),
    ),
  );

  void _showDisburseDialog(PayrollRunSheetItem item) {
    final incentiveEnabled = controller.incentiveEnabledIds.contains(item.id);
    final rowIncentive = incentiveEnabled
        ? controller.editedIncentives[item.id]?.text.trim() ?? ''
        : '0';
    final pendingAdvance = controller.pendingAdvanceFor(item.id);
    final rowAdvance = pendingAdvance > 0
        ? controller.editedAdvances[item.id]?.text ?? item.advance
        : '';
    final advanceCtrl = TextEditingController(text: rowAdvance);
    final incentiveCtrl = TextEditingController(
      text: rowIncentive.isEmpty ? '0' : rowIncentive,
    );
    final selectedMethod = 'Bank Transfer Wire'.obs;
    final selectedPaymentDate = DateTime.now().obs;
    final dailyRate = controller.getDailyRate(item.id);
    final gross = dailyRate * item.totalWorked;
    final rate = controller.editedRates[item.id]?.text ?? item.baseRate;
    final frequency =
        controller.editedFrequencies[item.id] ?? item.salaryFrequency;
    final methods = [
      {
        'label': 'Bank Transfer Wire',
        'icon': Icons.account_balance,
        'value': 'Bank Transfer Wire',
      },
      {
        'label': 'Hard Cash Handout',
        'icon': Icons.money,
        'value': 'Hard Cash Handout',
      },
      {
        'label': 'Instant UPI / PhonePe',
        'icon': Icons.phone_android,
        'value': 'Instant UPI',
      },
      {
        'label': 'Certified Paper Cheque',
        'icon': Icons.edit_note,
        'value': 'Certified Paper Cheque',
      },
    ];

    final advVal = (double.tryParse(advanceCtrl.text) ?? 0).obs;
    final incVal = (double.tryParse(incentiveCtrl.text) ?? 0)
        .clamp(0, 99999)
        .obs;

    void updateNetPay() {
      advVal.value = double.tryParse(advanceCtrl.text) ?? 0;
      incVal.value = (double.tryParse(incentiveCtrl.text) ?? 0).clamp(0, 99999);
    }

    final media = MediaQuery.of(Get.context!);

    Get.bottomSheet(
      isScrollControlled: true,
      Container(
        constraints: BoxConstraints(maxHeight: media.size.height * 0.9),
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + media.padding.bottom),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Disburse Payout',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.close,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFC107),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        item.name.isNotEmpty ? item.name[0].toUpperCase() : '?',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          controller.runSheetMonth.value,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  border: Border.all(color: const Color(0xFFD1FAE5)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    _summRow('Base Daily Rate:', '₹$rate / $frequency'),
                    const SizedBox(height: 6),
                    _summRow(
                      'Worked Attendance:',
                      '${item.totalWorked} Days Present',
                    ),
                    _summRow(
                      'Payout Period:',
                      '${DateFormat('dd MMM yyyy').format(controller.runSheetFromDate.value)} - '
                          '${DateFormat('dd MMM yyyy').format(controller.runSheetToDate.value)}',
                    ),
                    const Divider(color: Color(0xFFD1FAE5), height: 16),
                    _summRow(
                      'Gross Salary Earned:',
                      '₹${gross.toStringAsFixed(2)}',
                      bold: true,
                    ),
                    const SizedBox(height: 8),
                    Obx(() {
                      final net = (gross - advVal.value + incVal.value).clamp(
                        0.0,
                        double.infinity,
                      );
                      return _summRow(
                        'Estimated Net Payout:',
                        '₹${net.toStringAsFixed(2)}',
                        large: true,
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              const Text(
                'Disbursement Payment Type *',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Obx(
                () => DropdownButtonFormField<String>(
                  initialValue: selectedMethod.value,
                  isExpanded: true,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.primary),
                    ),
                  ),
                  items: methods
                      .map(
                        (method) => DropdownMenuItem<String>(
                          value: method['value'] as String,
                          child: Row(
                            children: [
                              Icon(
                                method['icon'] as IconData,
                                size: 18,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: 10),
                              Text(method['label'] as String),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) selectedMethod.value = value;
                  },
                ),
              ),

              const SizedBox(height: 8),
              _paymentDateButton(selectedPaymentDate),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Advance Deduction (₹)',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        if (pendingAdvance > 0)
                          TextField(
                            controller: advanceCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            inputFormatters: [
                              TextInputFormatter.withFunction((
                                oldValue,
                                newValue,
                              ) {
                                final text = newValue.text;
                                if (text.isEmpty) return newValue;
                                if (!RegExp(
                                  r'^\d+(\.\d{0,2})?$',
                                ).hasMatch(text)) {
                                  return oldValue;
                                }
                                final value = double.tryParse(text);
                                return value != null &&
                                        PayrollController.isAdvanceAmountWithinLimit(
                                          value,
                                          pendingAdvance,
                                        )
                                    ? newValue
                                    : oldValue;
                              }),
                            ],
                            onChanged: (_) => updateNetPay(),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                            decoration: const InputDecoration(
                              isDense: true,
                              prefixText: '-₹ ',
                              prefixStyle: TextStyle(
                                color: Color(0xFFDC2626),
                                fontWeight: FontWeight.w600,
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(6),
                                ),
                              ),
                            ),
                          )
                        else
                          Container(
                            height: 42,
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              border: Border.all(
                                color: const Color(0xFFE5E7EB),
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'No advance',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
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
                        const Text(
                          'Incentives & Bonuses (₹)',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        TextField(
                          controller: incentiveCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            TextInputFormatter.withFunction((
                              oldValue,
                              newValue,
                            ) {
                              final text = newValue.text;
                              if (text.isEmpty) return newValue;
                              if (!RegExp(
                                r'^\d{0,5}(\.\d{0,2})?$',
                              ).hasMatch(text)) {
                                return oldValue;
                              }
                              final value = double.tryParse(text);
                              return value != null &&
                                      value.isFinite &&
                                      value <= 99999
                                  ? newValue
                                  : oldValue;
                            }),
                          ],
                          onChanged: (_) => updateNetPay(),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF16A34A),
                          ),
                          decoration: const InputDecoration(
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(6),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    final adv = advanceCtrl.text.trim().isEmpty
                        ? '0'
                        : advanceCtrl.text.trim();
                    final inc = incentiveCtrl.text.trim().isEmpty
                        ? '0'
                        : incentiveCtrl.text.trim();
                    final advanceAmount = double.tryParse(adv) ?? 0;
                    if (!PayrollController.isAdvanceAmountWithinLimit(
                      advanceAmount,
                      pendingAdvance,
                    )) {
                      Get.snackbar(
                        'Invalid advance deduction',
                        'The amount cannot exceed the pending advance of ₹${controller.formatAdvanceAmount(pendingAdvance)}.',
                        snackPosition: SnackPosition.BOTTOM,
                      );
                      return;
                    }
                    final incentiveAmount = double.tryParse(inc);
                    if (incentiveAmount == null ||
                        !incentiveAmount.isFinite ||
                        incentiveAmount < 0 ||
                        incentiveAmount > 99999) {
                      Get.snackbar(
                        'Invalid incentive',
                        'Enter an incentive between ₹0 and ₹99,999.',
                        snackPosition: SnackPosition.BOTTOM,
                      );
                      return;
                    }
                    controller.editedAdvances
                            .putIfAbsent(item.id, () => TextEditingController())
                            .text =
                        adv;
                    controller.editedIncentives
                            .putIfAbsent(item.id, () => TextEditingController())
                            .text =
                        inc;
                    if (incentiveAmount > 0) {
                      controller.setIncentiveEnabled(item.id, true);
                    }
                    controller.executePaycheck(
                      item: item,
                      method: selectedMethod.value,
                      paymentDate: selectedPaymentDate.value,
                      advance: adv,
                      incentive: inc,
                    );
                    Get.back();
                  },
                  icon: const Icon(Icons.check_circle_outline, size: 18),
                  label: Obx(
                    () => Text(
                      controller.isProcessing.value
                          ? 'Processing...'
                          : 'Confirm & Disburse Payout',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.green,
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
    );
  }

  void _showBulkDisburseDialog() {
    final selectedMethod = 'Bank Transfer Wire'.obs;
    final selectedPaymentDate = DateTime.now().obs;
    final methods = [
      {
        'label': 'Bank Transfer Wire',
        'icon': Icons.account_balance,
        'value': 'Bank Transfer Wire',
      },
      {
        'label': 'Hard Cash Handout',
        'icon': Icons.money,
        'value': 'Hard Cash Handout',
      },
      {
        'label': 'Instant UPI / PhonePe',
        'icon': Icons.phone_android,
        'value': 'Instant UPI',
      },
      {
        'label': 'Certified Paper Cheque',
        'icon': Icons.edit_note,
        'value': 'Certified Paper Cheque',
      },
    ];

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.payments_outlined,
                    color: AppColors.green,
                    size: 24,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Bulk Disburse (${controller.selectedIds.length} staff)',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F9FF),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFBAE6FD)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ...controller.selectedIds.map((id) {
                      final item = controller.runSheet.firstWhereOrNull(
                        (i) => i.id == id,
                      );
                      if (item == null) return const SizedBox.shrink();
                      final net = controller.computeNetPay(id);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                item.name,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              '₹${net.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF065F46),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    const Divider(color: Color(0xFFBAE6FD)),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Obx(() {
                          double total = 0;
                          for (final id in controller.selectedIds) {
                            total += controller.computeNetPay(id);
                          }
                          return Text(
                            '₹${total.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF065F46),
                            ),
                          );
                        }),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              const Text(
                'Payment Method *',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              ...methods.map(
                (m) => Obx(() {
                  final isSel = selectedMethod.value == m['value'];
                  return GestureDetector(
                    onTap: () => selectedMethod.value = m['value'] as String,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isSel ? const Color(0xFFF0FDF4) : Colors.white,
                        border: Border.all(
                          color: isSel
                              ? const Color(0xFF34D399)
                              : const Color(0xFFE5E7EB),
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            m['icon'] as IconData,
                            size: 18,
                            color: isSel
                                ? const Color(0xFF065F46)
                                : AppColors.textSecondary,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            m['label'] as String,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isSel
                                  ? const Color(0xFF065F46)
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  'Payout period: '
                  '${DateFormat('dd MMM yyyy').format(controller.runSheetFromDate.value)} - '
                  '${DateFormat('dd MMM yyyy').format(controller.runSheetToDate.value)}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              // _paymentDateButton(selectedPaymentDate),
              // const SizedBox(height: 8),
              const SizedBox(height: 8),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    controller.bulkDisburse(
                      selectedMethod.value,
                      paymentDate: selectedPaymentDate.value,
                    );
                    Get.back();
                  },
                  icon: const Icon(Icons.check_circle_outline, size: 18),
                  label: Obx(
                    () => Text(
                      controller.isProcessing.value
                          ? 'Processing...'
                          : 'Confirm & Disburse All',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.green,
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
    );
  }

  Widget _summRow(
    String label,
    String value, {
    bool bold = false,
    bool large = false,
  }) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        label,
        style: TextStyle(
          fontSize: large ? 12 : 11,
          color: AppColors.textSecondary,
        ),
      ),
      Text(
        value,
        style: TextStyle(
          fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
          fontSize: large ? 18 : 12,
          color: large ? const Color(0xFF065F46) : AppColors.textPrimary,
        ),
      ),
    ],
  );

  Future<void> _showRunSheetDateFilter() async {
    var fromDate = controller.runSheetDraftFromDate.value;
    var toDate = controller.runSheetDraftToDate.value;
    await showModalBottomSheet<void>(
      context: Get.context!,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          Future<void> pickDate({required bool isFromDate}) async {
            final picked = await _pickPayrollFilterDate(
              context,
              isFromDate ? fromDate : toDate,
            );
            if (picked == null) return;
            final normalized = DateTime(picked.year, picked.month, picked.day);
            setSheetState(() {
              if (isFromDate) {
                fromDate = normalized;
              } else {
                toDate = normalized;
              }
            });
          }

          return _buildPayrollFilterBottomSheet(
            context: context,
            icon: Icons.payments_outlined,
            title: 'Filter payroll runs',
            subtitle: 'Choose a date range for the payroll run sheet',
            fields: [
              const InputfiledLableText('Date range'),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: _buildPayrollFilterDateField(
                      label: 'From date',
                      date: fromDate,
                      onTap: () => pickDate(isFromDate: true),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildPayrollFilterDateField(
                      label: 'To date',
                      date: toDate,
                      onTap: () => pickDate(isFromDate: false),
                    ),
                  ),
                ],
              ),
            ],
            resetLabel: 'Last 30 days',
            applyLabel: 'Apply filters',
            onReset: controller.isRunSheetLoading.value
                ? null
                : () {
                    Navigator.of(sheetContext).pop();
                    controller.resetRunSheetDateFilter();
                  },
            onApply: controller.isRunSheetLoading.value
                ? null
                : () {
                    if (fromDate.isAfter(toDate)) {
                      Get.snackbar(
                        'Invalid date range',
                        'The end date must be on or after the start date.',
                        snackPosition: SnackPosition.BOTTOM,
                      );
                      return;
                    }
                    controller.runSheetDraftFromDate.value = fromDate;
                    controller.runSheetDraftToDate.value = toDate;
                    Navigator.of(sheetContext).pop();
                    controller.applyRunSheetDateFilter();
                  },
          );
        },
      ),
    );
  }

  Widget _buildRunSheetDateFilter() => Obx(() {
    final fromDate = controller.runSheetFromDate.value;
    final toDate = controller.runSheetToDate.value;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 10, 12, 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE8ECF2)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.green.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.date_range_outlined,
              color: AppColors.green,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Payroll run dates',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${DateFormat('dd MMM yyyy').format(fromDate)} - '
                  '${DateFormat('dd MMM yyyy').format(toDate)}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: controller.isRunSheetLoading.value
                ? null
                : _showRunSheetDateFilter,
            icon: const Icon(Icons.filter_alt_outlined, size: 16),
            label: const Text('Filter'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.green,
              side: const BorderSide(color: Color(0xFFE8ECF2)),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  });

  @override
  Widget build(BuildContext context) => Obx(() {
    final sheet = controller.runSheet;

    if (controller.isRunSheetLoading.value && sheet.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.green),
      );
    }

    if (controller.errorMessage.value.isNotEmpty && sheet.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              controller.errorMessage.value,
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => controller.refreshPayrolls(),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        await controller.fetchRunSheet();
      },
      child: ListView(
        padding: const EdgeInsets.only(bottom: 100),
        children: [
          _buildRunSheetDateFilter(),
          if (controller.isRunSheetLoading.value)
            const LinearProgressIndicator(color: AppColors.green),
          //  Run Sheet Header with Select All & Bulk Disburse
          if (sheet.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.fromLTRB(16, 5, 16, 5),
              decoration: const BoxDecoration(
                color: Color(0xFFF1F5F9),
                border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
              ),
              child: Row(
                children: [
                  Obx(
                    () => Checkbox(
                      value: controller.allSelected,
                      onChanged: (_) => controller.toggleSelectAll(),
                      activeColor: AppColors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Expanded(
                    child: Text(
                      'PAYROLL',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  Text(
                    controller.runSheetMonth.value,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Obx(
                    () => controller.hasSelection
                        ? ElevatedButton.icon(
                            onPressed: () => _showBulkDisburseDialog(),
                            icon: const Icon(Icons.payments_outlined, size: 14),
                            label: Text(
                              'Disburse (${controller.selectedIds.length})',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.green,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
            ...sheet.map((item) => _buildRunSheetRow(item)),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(24),
              alignment: Alignment.center,
              child: const Text(
                'No unpaid payroll items in this period.',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  });

  Widget _buildRunSheetRow(PayrollRunSheetItem item) {
    final isLocked = item.alreadyPaid || item.isSuspended;
    final rateCtrl = controller.editedRates[item.id];
    final advCtrl = controller.editedAdvances[item.id];
    final incCtrl = controller.editedIncentives[item.id];

    return ListenableBuilder(
      listenable: Listenable.merge([rateCtrl, advCtrl, incCtrl]),
      builder: (context, _) => Obx(() {
        final isSelected = controller.selectedIds.contains(item.id);
        final pendingAdvance = controller.pendingAdvanceFor(item.id);
        final incentiveEnabled = controller.incentiveEnabledIds.contains(
          item.id,
        );

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
          decoration: BoxDecoration(
            color: isLocked ? const Color(0xFFF8FAFC) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFF22C55E)
                  : const Color(0xFFE5E7EB),
              width: isSelected ? 1.6 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              // Row 1: Checkbox, Avatar, Name, Role, Rate, Frequency
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 45,
                        height: 45,
                        decoration: BoxDecoration(
                          color: item.isSuspended
                              ? const Color(0xFFE2E8F0)
                              : const Color(0xFFFFF3D1),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: item.isSuspended
                              ? const Icon(
                                  Icons.lock,
                                  size: 14,
                                  color: AppColors.textSecondary,
                                )
                              : Text(
                                  item.name.isNotEmpty
                                      ? item.name[0].toUpperCase()
                                      : '?',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFFB77900),
                                    fontSize: 13,
                                  ),
                                ),
                        ),
                      ),
                      if (!isLocked)
                        Positioned(
                          bottom: -15,
                          right: -15,
                          child: Checkbox(
                            value: isSelected,
                            onChanged: (_) =>
                                controller.toggleSelection(item.id),
                            activeColor: AppColors.green,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                item.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: AppColors.textPrimary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (item.isSuspended) ...[
                              const SizedBox(width: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEE2E2),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  'Suspended',
                                  style: TextStyle(
                                    fontSize: 8,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFFDC2626),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        Text(
                          item.role.isEmpty ? 'Employee' : item.role,
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.textSecondary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 5),
              // Row 3: Advance & Incentive inputs + Disburse/Settled
              if (!isLocked) ...[
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Advance (-₹)',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              if (pendingAdvance > 0)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFF7ED),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'Pending ₹${controller.formatAdvanceAmount(pendingAdvance)}',
                                    style: const TextStyle(
                                      fontSize: 8,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFFF59E0B),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          if (pendingAdvance > 0)
                            SizedBox(
                              height: 38,
                              child: TextField(
                                controller: advCtrl,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                inputFormatters: [
                                  TextInputFormatter.withFunction((
                                    oldValue,
                                    newValue,
                                  ) {
                                    final text = newValue.text;
                                    if (text.isEmpty) return newValue;
                                    if (!RegExp(
                                      r'^\d+(\.\d{0,2})?$',
                                    ).hasMatch(text)) {
                                      return oldValue;
                                    }
                                    final value = double.tryParse(text);
                                    return value != null &&
                                            PayrollController.isAdvanceAmountWithinLimit(
                                              value,
                                              pendingAdvance,
                                            )
                                        ? newValue
                                        : oldValue;
                                  }),
                                ],
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFDC2626),
                                ),
                                decoration: const InputDecoration(
                                  isDense: true,
                                  prefixText: '-₹ ',
                                  prefixStyle: TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFFDC2626),
                                    fontWeight: FontWeight.w600,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(4),
                                    ),
                                  ),
                                ),
                              ),
                            )
                          else
                            Container(
                              height: 38,
                              alignment: Alignment.centerLeft,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: const Color(0xFFE5E7EB),
                                ),
                                borderRadius: BorderRadius.circular(4),
                                color: const Color(0xFFF8FAFC),
                              ),
                              child: const Text(
                                'No advance',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Checkbox(
                                value: incentiveEnabled,
                                onChanged: (enabled) =>
                                    controller.setIncentiveEnabled(
                                      item.id,
                                      enabled ?? false,
                                    ),
                                visualDensity: VisualDensity.compact,
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                              ),
                              const Expanded(
                                child: Text(
                                  'Incentive',
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (incentiveEnabled)
                            SizedBox(
                              height: 38,
                              child: TextField(
                                controller: incCtrl,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF16A34A),
                                ),
                                decoration: const InputDecoration(
                                  isDense: true,
                                  prefixText: '+₹ ',
                                  prefixStyle: TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF16A34A),
                                    fontWeight: FontWeight.w600,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(4),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          'Disburse',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        // const SizedBox(height: 2),
                        ElevatedButton.icon(
                          onPressed: () => _showDisburseDialog(item),
                          icon: const Icon(Icons.payments_outlined, size: 12),
                          label: const Text(
                            'Pay',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.green,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 0,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ] else ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: item.alreadyPaid
                        ? const Color(0xFFF0FDF4)
                        : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        item.alreadyPaid ? Icons.check_circle : Icons.lock,
                        size: 14,
                        color: item.alreadyPaid
                            ? const Color(0xFF16A34A)
                            : AppColors.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        item.alreadyPaid ? 'Settled' : 'Suspended',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: item.alreadyPaid
                              ? const Color(0xFF16A34A)
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      }),
    );
  }
}

class _PayrollHistoryTab extends GetView<PayrollController> {
  Future<void> _showHistoryFilterSheet() async {
    var fromDate = controller.historyFromDate.value;
    var toDate = controller.historyToDate.value;
    var employeeId = controller.historyEmployeeId.value;
    final employees = controller.runSheet.toList();

    await showModalBottomSheet<void>(
      context: Get.context!,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          Future<void> pickDate({required bool isFromDate}) async {
            final picked = await _pickPayrollFilterDate(
              context,
              isFromDate ? fromDate : toDate,
            );
            if (picked == null) return;
            final normalized = DateTime(picked.year, picked.month, picked.day);
            setSheetState(() {
              if (isFromDate) {
                fromDate = normalized;
              } else {
                toDate = normalized;
              }
            });
          }

          return _buildPayrollFilterBottomSheet(
            context: context,
            icon: Icons.receipt_long_outlined,
            title: 'Filter payroll history',
            subtitle: 'Choose a payment period and employee',
            fields: [
              const InputfiledLableText('Paid date range'),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: _buildPayrollFilterDateField(
                      label: 'Paid from',
                      date: fromDate,
                      onTap: () => pickDate(isFromDate: true),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildPayrollFilterDateField(
                      label: 'Paid through',
                      date: toDate,
                      onTap: () => pickDate(isFromDate: false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const InputfiledLableText('Employee'),
              const SizedBox(height: 6),
              DropdownButtonFormField<int?>(
                key: ValueKey(employeeId),
                initialValue: employeeId,
                isExpanded: true,
                style: const TextStyle(fontSize: 13, color: Color(0xFF1A1A2E)),
                decoration: _payrollFilterFieldDecoration(),
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text('All employees'),
                  ),
                  ...employees.map(
                    (item) => DropdownMenuItem<int?>(
                      value: item.id,
                      child: Text(item.name, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ],
                onChanged: (value) => setSheetState(() => employeeId = value),
              ),
            ],
            resetLabel: 'Reset filters',
            applyLabel: 'Apply filters',
            onReset: controller.isLoading.value
                ? null
                : () {
                    Navigator.of(sheetContext).pop();
                    controller.resetHistoryFilters();
                  },
            onApply: controller.isLoading.value
                ? null
                : () {
                    if (fromDate != null &&
                        toDate != null &&
                        fromDate!.isAfter(toDate!)) {
                      Get.snackbar(
                        'Invalid date range',
                        'Paid through must be on or after Paid from.',
                        snackPosition: SnackPosition.BOTTOM,
                      );
                      return;
                    }
                    controller.historyFromDate.value = fromDate;
                    controller.historyToDate.value = toDate;
                    controller.historyEmployeeId.value = employeeId;
                    Navigator.of(sheetContext).pop();
                    controller.applyHistoryFilters();
                  },
          );
        },
      ),
    );
  }

  Widget _buildHistoryFilters() => Obx(() {
    final fromDate = controller.historyFromDate.value;
    final toDate = controller.historyToDate.value;
    var employeeName = 'All employees';
    final employeeId = controller.historyEmployeeId.value;
    if (employeeId != null) {
      employeeName = 'Selected employee';
      for (final item in controller.runSheet) {
        if (item.id == employeeId) {
          employeeName = item.name;
          break;
        }
      }
    }
    final dateSummary = fromDate == null && toDate == null
        ? 'All dates'
        : '${fromDate == null ? 'Any' : DateFormat('dd MMM yyyy').format(fromDate)} - '
              '${toDate == null ? 'Any' : DateFormat('dd MMM yyyy').format(toDate)}';

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE8ECF2)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.green.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.receipt_long_outlined,
              color: AppColors.green,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Payroll history',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '$dateSummary | $employeeName',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: controller.isLoading.value
                ? null
                : _showHistoryFilterSheet,
            icon: const Icon(Icons.filter_alt_outlined, size: 16),
            label: const Text('Filter'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.green,
              side: const BorderSide(color: Color(0xFFE8ECF2)),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  });

  @override
  Widget build(BuildContext context) => Obx(() {
    final historic = controller.payrolls;

    if (controller.isLoading.value && historic.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.green),
      );
    }

    if (controller.errorMessage.value.isNotEmpty && historic.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              controller.errorMessage.value,
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => controller.refreshPayrolls(),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => controller.refreshPayrolls(),
      child: ListView(
        padding: const EdgeInsets.only(bottom: 100),
        children: [
          _buildHistoryFilters(),
          if (historic.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'No payroll history found for these filters.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
            )
          else ...[
            ..._groupPayrollsByDate(historic).entries.expand(
              (entry) => [
                _buildPayrollDateHeader(entry.key),
                ...entry.value.map(_buildHistoricCard),
              ],
            ),
            _buildPaginationControls(controller),
          ],
        ],
      ),
    );
  });
}

class _AdvancesTab extends GetView<AdvanceController> {
  @override
  Widget build(BuildContext context) => Obx(() {
    if (controller.isLoading.value && controller.advances.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.green),
      );
    }

    if (controller.errorMessage.value.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              controller.errorMessage.value,
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => controller.refreshAdvances(),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (controller.advances.isEmpty) {
      return Stack(
        children: [
          const Center(
            child: Text(
              'No advance records found',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
          ),
          Positioned(
            right: 16,
            bottom: 16,
            child: FloatingActionButton(
              heroTag: 'add_advance_empty',
              backgroundColor: const Color(0xFF005C3A),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              onPressed: _showAddAdvanceDialog,
              child: const Icon(Icons.add, color: Colors.white),
            ),
          ),
        ],
      );
    }

    return Stack(
      children: [
        RefreshIndicator(
          onRefresh: () => controller.refreshAdvances(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(0, 0, 0, 80),
            children: [
              ..._groupAdvancesByDate(controller.advances).entries.expand(
                (entry) => [
                  _buildPayrollDateHeader(entry.key),
                  ...entry.value.map(_buildAdvanceCard),
                ],
              ),
              _buildPaginationControls(),
            ],
          ),
        ),
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton(
            heroTag: 'add_advance',
            backgroundColor: const Color(0xFF005C3A),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            onPressed: _showAddAdvanceDialog,
            child: const Icon(Icons.add, color: Colors.white),
          ),
        ),
      ],
    );
  });

  void _showAddAdvanceDialog() {
    final selectedStaff = 0.obs;
    final amountCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final selectedMethod = 'Bank Transfer Wire'.obs;
    final selectedPaymentDate = DateTime.now().obs;
    final selectedAttachmentPath = RxnString();
    final selectedAttachmentName = ''.obs;
    final isSubmitting = false.obs;
    const methods = [
      'Bank Transfer Wire',
      'Hard Cash Handout',
      'Instant UPI',
      'Certified Paper Cheque',
    ];

    final media = MediaQuery.of(Get.context!);

    Future<void> pickAttachment() async {
      try {
        final result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: const [
            'pdf',
            'png',
            'jpg',
            'jpeg',
            'webp',
            'doc',
            'docx',
            'xls',
            'xlsx',
          ],
        );
        if (result == null || result.files.isEmpty) return;

        final file = result.files.single;
        if (file.size > 10 * 1024 * 1024) {
          Get.snackbar(
            'Attachment too large',
            'Choose a bill or receipt up to 10 MB.',
            snackPosition: SnackPosition.BOTTOM,
          );
          return;
        }
        final path = file.path;
        if (path == null || path.isEmpty) {
          Get.snackbar(
            'Attachment unavailable',
            'Choose a file that can be accessed by the app.',
            snackPosition: SnackPosition.BOTTOM,
          );
          return;
        }
        selectedAttachmentPath.value = path;
        selectedAttachmentName.value = file.name;
      } on PlatformException catch (error) {
        Get.snackbar(
          'Unable to select attachment',
          error.message ?? error.code,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    }

    Future<void> pickPaymentDate() async {
      final current = selectedPaymentDate.value;
      final selected = await showDatePicker(
        context: Get.context!,
        initialDate: current,
        firstDate: DateTime(1),
        lastDate: DateTime(9999),
      );
      if (selected != null) {
        selectedPaymentDate.value = DateTime(
          selected.year,
          selected.month,
          selected.day,
        );
      }
    }

    Get.bottomSheet(
      isScrollControlled: true,
      Container(
        constraints: BoxConstraints(maxHeight: media.size.height * 0.9),
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + media.padding.bottom),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Advance Amount',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.close,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Employee *',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              Obx(() {
                final eligibleStaff = controller.staffList
                    .where((staff) => staff.status != '1')
                    .toList();
                return SearchableDropdown<int>(
                  value: selectedStaff.value == 0 ? null : selectedStaff.value,
                  displayItem: (id) =>
                      eligibleStaff.firstWhere((s) => s.id == id).name,
                  hint: const Text(
                    'Select employee',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  items: eligibleStaff
                      .map(
                        (s) => DropdownMenuItem(
                          value: s.id,
                          child: Text(
                            s.name,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) selectedStaff.value = v;
                  },
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 14),
              const Text(
                'Payment Type',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              Obx(
                () => DropdownButtonFormField<String>(
                  initialValue: selectedMethod.value,
                  isExpanded: true,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.primary),
                    ),
                  ),
                  items: methods
                      .map(
                        (method) => DropdownMenuItem(
                          value: method,
                          child: Text(
                            method == 'Instant UPI'
                                ? 'Instant UPI / PhonePe'
                                : method,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) selectedMethod.value = value;
                  },
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Payment Date *',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              Obx(
                () => OutlinedButton.icon(
                  onPressed: pickPaymentDate,
                  icon: const Icon(Icons.calendar_today_outlined, size: 16),
                  label: Text(
                    DateFormat('dd MMM yyyy').format(selectedPaymentDate.value),
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 44),
                    alignment: Alignment.centerLeft,
                    foregroundColor: AppColors.textPrimary,
                    side: const BorderSide(color: Color(0xFFE5E7EB)),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Advance Amount (₹) *',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: amountCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  TextInputFormatter.withFunction((oldValue, newValue) {
                    final value = newValue.text;
                    if (!RegExp(r'^\d{0,5}(\.\d{0,2})?$').hasMatch(value)) {
                      return oldValue;
                    }
                    final parsed = double.tryParse(value);
                    return parsed == null || parsed <= 99999
                        ? newValue
                        : oldValue;
                  }),
                ],
                decoration: InputDecoration(
                  prefixText: '₹ ',
                  prefixStyle: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                  hintText: '0',
                  hintStyle: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Description',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: descCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: 'Optional notes...',
                  hintStyle: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Bill / Receipt Attachment',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              Obx(() {
                final hasAttachment =
                    selectedAttachmentPath.value?.isNotEmpty == true;
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.attach_file,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              hasAttachment
                                  ? selectedAttachmentName.value
                                  : 'Choose a bill or receipt',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Text(
                              'PDF, image or Office document (max 10 MB)',
                              style: TextStyle(
                                fontSize: 10,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (hasAttachment)
                        IconButton(
                          onPressed: () {
                            selectedAttachmentPath.value = null;
                            selectedAttachmentName.value = '';
                          },
                          icon: const Icon(
                            Icons.close,
                            size: 18,
                            color: Color(0xFFEF4444),
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                        )
                      else
                        TextButton(
                          onPressed: pickAttachment,
                          child: const Text('Choose'),
                        ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 20),
              Obx(
                () => SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF005C3A),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    onPressed: isSubmitting.value
                        ? null
                        : () async {
                            if (selectedStaff.value == 0) {
                              Get.snackbar(
                                'Error',
                                'Please select an employee',
                                backgroundColor: Colors.red,
                                colorText: Colors.white,
                              );
                              return;
                            }
                            final amount = amountCtrl.text.trim();
                            final parsedAmount = double.tryParse(amount);
                            if (parsedAmount == null ||
                                !parsedAmount.isFinite ||
                                parsedAmount <= 0) {
                              Get.snackbar(
                                'Error',
                                'Please enter an advance amount greater than 0',
                                backgroundColor: Colors.red,
                                colorText: Colors.white,
                              );
                              return;
                            }
                            if (parsedAmount > 99999) {
                              Get.snackbar(
                                'Error',
                                'Maximum advance amount allowed is ₹99,999',
                                backgroundColor: Colors.red,
                                colorText: Colors.white,
                              );
                              return;
                            }
                            isSubmitting.value = true;
                            try {
                              await controller.createAdvance(
                                staff: selectedStaff.value,
                                amount: amount,
                                paymentMethod: selectedMethod.value,
                                date: selectedPaymentDate.value,
                                description: descCtrl.text.trim(),
                                documentFilePath: selectedAttachmentPath.value,
                              );
                              if (Get.isRegistered<PayrollController>()) {
                                await Get.find<PayrollController>()
                                    .fetchRunSheet();
                              }
                              Get.back();
                              Get.snackbar(
                                'Success',
                                'Advance added successfully',
                                backgroundColor: Colors.green,
                                colorText: Colors.white,
                              );
                            } catch (e) {
                              Get.snackbar(
                                'Error',
                                e.toString().replaceFirst('Exception: ', ''),
                                backgroundColor: Colors.red,
                                colorText: Colors.white,
                              );
                            } finally {
                              isSubmitting.value = false;
                            }
                          },
                    child: isSubmitting.value
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Pay Advance',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAdvanceCard(AdvanceRecord advance) {
    final isPaid = advance.isPaid;
    final isPartiallyPaid = advance.paymentStatus == 'Partially Paid';
    final statusColor = isPaid
        ? const Color(0xFF16A34A)
        : isPartiallyPaid
        ? const Color(0xFF2563EB)
        : const Color(0xFFF59E0B);
    return InkWell(
      onTap: () => Get.toNamed(Routes.advanceDetail, arguments: advance),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Center(
                    child: Icon(
                      isPaid
                          ? Icons.check_circle_outline
                          : isPartiallyPaid
                          ? Icons.timelapse_outlined
                          : Icons.pending_outlined,
                      color: statusColor,
                      size: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        advance.staffLabel,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        advance.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,

                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildPaidStatusBadge(advance.paymentStatus),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total Advance',
                      style: TextStyle(
                        fontSize: 9,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '₹${advance.amount}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Recovered ₹${advance.totalPaidAmount}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      'Balance ₹${advance.remainingBalance}',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'Payment Method',
                      style: TextStyle(
                        fontSize: 9,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      advance.paymentMethod,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (advance.documentFile != null &&
                advance.documentFile!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () =>
                      _openAdvanceAttachment(advance.documentFile!),
                  icon: const Icon(Icons.receipt_long_outlined, size: 16),
                  label: const Text('View bill / receipt'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _openAdvanceAttachment(String fileUrl) async {
    final uri = Uri.tryParse(fileUrl);
    if (uri == null || !uri.hasScheme) {
      Get.snackbar(
        'Unable to open attachment',
        'The saved attachment URL is invalid.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        Get.snackbar(
          'Unable to open attachment',
          'No app could open this bill or receipt.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } on PlatformException catch (error) {
      Get.snackbar(
        'Unable to open attachment',
        error.message ?? error.code,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Widget _buildPaidStatusBadge(String status) {
    final color = status == 'Fully Paid'
        ? const Color(0xFF16A34A)
        : status == 'Partially Paid'
        ? const Color(0xFF2563EB)
        : const Color(0xFFF59E0B);
    final label = status == 'Fully Paid'
        ? 'Paid'
        : status == 'Partially Paid'
        ? 'Partial'
        : 'Pending';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _buildPaginationControls() {
    if (controller.totalCount.value <= controller.pageSize.value) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Page ${controller.currentPage.value} of ${(controller.totalCount.value / controller.pageSize.value).ceil()}',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          Row(
            children: [
              if (controller.hasPreviousPage.value)
                IconButton(
                  icon: const Icon(Icons.chevron_left, size: 20),
                  onPressed: () => controller.loadPreviousPage(),
                  color: AppColors.green,
                ),
              if (controller.hasNextPage.value)
                IconButton(
                  icon: const Icon(Icons.chevron_right, size: 20),
                  onPressed: () => controller.loadNextPage(),
                  color: AppColors.green,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

//  Top-level helpers (shared by Payroll tabs)
Map<DateTime, List<PayrollRecord>> _groupPayrollsByDate(
  List<PayrollRecord> records,
) {
  final grouped = <DateTime, List<PayrollRecord>>{};
  for (final record in records) {
    final parsed = DateTime.tryParse(record.paidOn);
    if (parsed == null) continue;
    final date = DateTime(parsed.year, parsed.month, parsed.day);
    grouped.putIfAbsent(date, () => <PayrollRecord>[]).add(record);
  }
  final dates = grouped.keys.toList()..sort((a, b) => b.compareTo(a));
  return {for (final date in dates) date: grouped[date]!};
}

Map<DateTime, List<AdvanceRecord>> _groupAdvancesByDate(
  List<AdvanceRecord> records,
) {
  final grouped = <DateTime, List<AdvanceRecord>>{};
  for (final record in records) {
    final parsed = DateTime.tryParse(record.date);
    if (parsed == null) continue;
    final date = DateTime(parsed.year, parsed.month, parsed.day);
    grouped.putIfAbsent(date, () => <AdvanceRecord>[]).add(record);
  }
  final dates = grouped.keys.toList()..sort((a, b) => b.compareTo(a));
  return {for (final date in dates) date: grouped[date]!};
}

Widget _buildPayrollDateHeader(DateTime date) => Padding(
  padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
  child: Row(
    children: [
      const Icon(Icons.event_rounded, size: 17, color: AppColors.green),
      const SizedBox(width: 7),
      Text(
        DateFormat('EEEE, dd MMMM yyyy').format(date),
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: AppColors.textPrimary,
        ),
      ),
    ],
  ),
);

Widget _buildHistoricCard(PayrollRecord p) {
  final periodStart = DateTime.tryParse(p.periodStart);
  final periodEnd = DateTime.tryParse(p.periodEnd);
  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFFE8ECF2)),
    ),
    child: Row(
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: const Color(0xFFFFC107),
          child: Text(
            p.employeeName.isNotEmpty ? p.employeeName[0].toUpperCase() : '?',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                p.employeeName,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              Text(
                '${p.month} • Paid via ${p.paymentMethod}',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
              if (periodStart != null && periodEnd != null)
                Text(
                  'Payout period: ${DateFormat('dd MMM yyyy').format(periodStart)} - '
                  '${DateFormat('dd MMM yyyy').format(periodEnd)}',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
        Text(
          '₹${p.netPay}',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: AppColors.green,
          ),
        ),
      ],
    ),
  );
}

Widget _buildPaginationControls(PayrollController controller) {
  if (controller.totalCount.value <= controller.pageSize.value) {
    return const SizedBox.shrink();
  }
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Page ${controller.currentPage.value} of ${(controller.totalCount.value / controller.pageSize.value).ceil()}',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
        Row(
          children: [
            if (controller.hasPreviousPage.value)
              IconButton(
                icon: const Icon(Icons.chevron_left, size: 20),
                onPressed: () => controller.loadPreviousPage(),
                color: AppColors.green,
              ),
            if (controller.hasNextPage.value)
              IconButton(
                icon: const Icon(Icons.chevron_right, size: 20),
                onPressed: () => controller.loadNextPage(),
                color: AppColors.green,
              ),
          ],
        ),
      ],
    ),
  );
}
