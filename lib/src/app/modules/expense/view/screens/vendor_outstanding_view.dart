import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:argiot/src/app/widgets/custom_app_bar.dart';
import 'package:argiot/src/app/modules/expense/controller/vendor_outstanding_controller.dart';
import 'package:argiot/src/app/modules/trade_sales_ledger/model/trade_outstanding_model.dart';
import 'package:argiot/src/app/widgets/searchable_dropdown.dart';

import '../../../../../core/app_colors.dart';

class VendorOutstandingView extends GetView<VendorOutstandingController> {
  const VendorOutstandingView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: const CustomAppBar(titleText: 'Outstanding', showBackButton: true),
    floatingActionButton: FloatingActionButton(
      onPressed: () => _showAddInvoiceSheet(context),
      backgroundColor: const Color(0xFFF79D4E),
      child: const Icon(Icons.add, color: Colors.white),
    ),
    body: Obx(() {
      if (controller.isLoading.value &&
          controller.outstandings.value.results.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }
      return RefreshIndicator(
        onRefresh: () async {
          await controller.fetchOutstandings();
          await controller.fetchSummary();
        },
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            // _buildSummaryCards(),
            // const SizedBox(height: 8),
            // _buildFilterTabs(),
            // const SizedBox(height: 8),
            _buildOutstandingList(),
            const SizedBox(height: 80),
          ],
        ),
      );
    }),
  );

  Widget _buildOutstandingList() {
    final items = controller.outstandings.value.results;
    if (items.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(
              Icons.check_circle_outline,
              size: 48,
              color: const Color(0xFF10B981).withValues(alpha: 0.5),
            ),
            const SizedBox(height: 12),
            const Text(
              'No Pending Vendor Liabilities',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'All your vendor invoices have been fully paid.',
              style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
            ),
          ],
        ),
      );
    }
    return Column(
      children: items.map((item) => _buildOutstandingCard(item)).toList(),
    );
  }

  Widget _buildOutstandingCard(TradeOutstanding item) {
    final isOverdue = item.status == 'Overdue';
    final statusColor = item.status == 'Paid'
        ? const Color(0xFF10B981)
        : isOverdue
        ? const Color(0xFFEF4444)
        : const Color(0xFFF59E0B);
    final statusBg = item.status == 'Paid'
        ? const Color(0xFFECFDF5)
        : isOverdue
        ? const Color(0xFFFEF2F2)
        : const Color(0xFFFFFBEB);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isOverdue
              ? const Color(0xFFEF4444).withValues(alpha: 0.3)
              : const Color(0xFFEEEEEE),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFF6B7280).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Center(
                  child: Icon(
                    Icons.receipt_long_outlined,
                    color: Color(0xFF6B7280),
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.invoiceNo,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1F2937),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          size: 12,
                          color: isOverdue
                              ? const Color(0xFFEF4444)
                              : const Color(0xFF9CA3AF),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Due: ${_formatDate(item.dueDate)}',
                          style: TextStyle(
                            fontSize: 11,
                            color: isOverdue
                                ? const Color(0xFFEF4444)
                                : const Color(0xFF6B7280),
                            fontWeight: isOverdue
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isOverdue ? 'OVERDUE' : item.status,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Balance Due',
                      style: TextStyle(fontSize: 10, color: Color(0xFF9CA3AF)),
                    ),
                    Text(
                      '₹${item.balanceDue.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: isOverdue
                            ? const Color(0xFFEF4444)
                            : const Color(0xFF1F2937),
                      ),
                    ),
                  ],
                ),
              ),
              if (item.status != 'Paid')
                GestureDetector(
                  onTap: () => _showSettleSheet(Get.context!, item),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF59E0B),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check, size: 14, color: Colors.white),
                        SizedBox(width: 4),
                        Text(
                          'Settle / Pay',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              // const SizedBox(width: 8),
              // GestureDetector(
              //   onTap: () => _showDeleteConfirm(Get.context!, item),
              //   child: Container(
              //     padding: const EdgeInsets.all(8),
              //     decoration: BoxDecoration(
              //       color: const Color(0xFFEF4444).withValues(alpha: 0.1),
              //       borderRadius: BorderRadius.circular(8),
              //     ),
              //     child: const Icon(
              //       Icons.delete_outline,
              //       size: 16,
              //       color: Color(0xFFEF4444),
              //     ),
              //   ),
              // ),
            ],
          ),
        ],
      ),
    );
  }

  void _showSettleSheet(BuildContext context, TradeOutstanding item) {
    String paymentType = 'full';
    String paymentMethod = 'Cash';
    final amountController = TextEditingController(
      text: item.balanceDue.toStringAsFixed(2),
    );
    final notesController = TextEditingController();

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
                    'Settle Payment',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close, color: Color(0xFF6B7280)),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                item.invoiceNo,
                style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
              ),
              Text(
                'Balance Due: ₹${item.balanceDue.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFEF4444),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Payment Type',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF374151),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          paymentType = 'full';
                          amountController.text = item.balanceDue
                              .toStringAsFixed(2);
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: paymentType == 'full'
                              ? const Color(0xFFECFDF5)
                              : const Color(0xFFF9FAFB),
                          border: Border.all(
                            color: paymentType == 'full'
                                ? const Color(0xFF10B981)
                                : const Color(0xFFE5E7EB),
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: paymentType == 'full'
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFF9CA3AF),
                              size: 24,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Full Payment',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: paymentType == 'full'
                                    ? const Color(0xFF10B981)
                                    : const Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          paymentType = 'partial';
                          amountController.text = '';
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: paymentType == 'partial'
                              ? const Color(0xFFFFFBEB)
                              : const Color(0xFFF9FAFB),
                          border: Border.all(
                            color: paymentType == 'partial'
                                ? const Color(0xFFF59E0B)
                                : const Color(0xFFE5E7EB),
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.edit_note_rounded,
                              color: paymentType == 'partial'
                                  ? const Color(0xFFF59E0B)
                                  : const Color(0xFF9CA3AF),
                              size: 24,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Partial Payment',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: paymentType == 'partial'
                                    ? const Color(0xFFF59E0B)
                                    : const Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (paymentType == 'partial') ...[
                const SizedBox(height: 12),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Amount',
                    prefixText: '₹ ',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFF59E0B)),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              const Text(
                'Payment Method',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF374151),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ['Cash', 'UPI', 'Bank Transfer', 'Cheque', 'Other']
                    .map((method) {
                      final isSelected = paymentMethod == method;
                      return GestureDetector(
                        onTap: () => setState(() => paymentMethod = method),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFFF59E0B).withValues(alpha: 0.1)
                                : const Color(0xFFF9FAFB),
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFFF59E0B)
                                  : const Color(0xFFE5E7EB),
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            method,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? const Color(0xFFF59E0B)
                                  : const Color(0xFF6B7280),
                            ),
                          ),
                        ),
                      );
                    })
                    .toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: notesController,
                decoration: InputDecoration(
                  labelText: 'Notes (optional)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFF59E0B)),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: controller.settlingIds.contains(item.id)
                      ? null
                      : () {
                          final amt =
                              double.tryParse(amountController.text) ?? 0;
                          if (amt <= 0) {
                            Get.snackbar(
                              'Error',
                              'Please enter a valid amount',
                            );
                            return;
                          }
                          controller.settleOutstanding(
                            outstandingId: item.id,
                            paymentType: paymentType,
                            amountPaid: amt,
                            paymentMethod: paymentMethod,
                            notes: notesController.text,
                          );
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF59E0B),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: controller.settlingIds.contains(item.id)
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'Pay ${paymentType == 'full' ? '₹${item.balanceDue.toStringAsFixed(2)}' : '₹${amountController.text}'}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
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

  void _showAddInvoiceSheet(BuildContext context) {
    final invoiceNoController = TextEditingController();
    final dueDateController = TextEditingController();
    final amountController = TextEditingController();
    String selectedStatus = 'Unpaid';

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
                  const Expanded(
                    child: Text(
                      'Add Vendor Outstanding',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close, color: Color(0xFF6B7280)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Invoice Owed Title',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF374151),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: invoiceNoController,
                decoration: InputDecoration(
                  hintText: 'e.g. Composting Chemical Supplies',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFF59E0B)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Amount Due',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF374151),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'Enter amount',
                  prefixText: '₹ ',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFF59E0B)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Due Date',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF374151),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: dueDateController,
                readOnly: true,
                onTap: () async {
                  final date = await showDatePicker(
                    context: ctx,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                  if (date != null) {
                    dueDateController.text = DateFormat(
                      'yyyy-MM-dd',
                    ).format(date);
                  }
                },
                decoration: InputDecoration(
                  hintText: 'Select due date',
                  suffixIcon: const Icon(Icons.calendar_today, size: 18),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFF59E0B)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Status',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF374151),
                ),
              ),
              const SizedBox(height: 8),
              SearchableDropdown<String>(
                value: selectedStatus,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFF59E0B)),
                  ),
                ),
                items: const [
                  DropdownMenuItem(value: 'Unpaid', child: Text('Unpaid')),
                  DropdownMenuItem(value: 'Overdue', child: Text('Overdue')),
                ],
                displayItem: (v) => v,
                onChanged: (val) =>
                    setState(() => selectedStatus = val ?? 'Unpaid'),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    final amt = double.tryParse(amountController.text) ?? 0;
                    if (dueDateController.text.isEmpty) {
                      Get.snackbar('Error', 'Please select a due date');
                      return;
                    }
                    if (amt <= 0) {
                      Get.snackbar('Error', 'Please enter a valid amount');
                      return;
                    }
                    controller.addVendorInvoice(
                      invoiceNo: invoiceNoController.text.isNotEmpty
                          ? invoiceNoController.text
                          : null,
                      dueDate: dueDateController.text,
                      amountTotal: amt,
                      status: selectedStatus,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF59E0B),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Publish Outstanding Liability',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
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

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd MMM yyyy').format(date);
    } catch (_) {
      return dateStr;
    }
  }
}
