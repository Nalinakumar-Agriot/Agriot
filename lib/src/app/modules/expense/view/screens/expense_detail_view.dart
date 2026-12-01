import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:argiot/src/app/widgets/custom_app_bar.dart';
import 'package:argiot/src/app/modules/expense/controller/expense_controller.dart';
import 'package:argiot/src/app/modules/expense/model/expense_edit_history_model.dart';
import 'package:argiot/src/app/modules/forming/model/transaction_model.dart';
import 'package:argiot/src/app/routes/app_routes.dart';

import '../../../../../core/app_colors.dart';
import '../../../../../core/app_style.dart';

class ExpenseDetailView extends GetView<ExpenseController> {
  const ExpenseDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final tx = Get.arguments as Transaction;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: const CustomAppBar(
          titleText: 'Expense Details',
          bottom: TabBar(
            tabs: [
              Tab(text: 'Details'),
              Tab(text: 'Edit History'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    // Hero Amount Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: AppStyle.decoration,
                      child: Column(
                        children: [
                          // Category Badge
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.green.withValues(
                                    alpha: 0.12,
                                  ),
                                  borderRadius: BorderRadius.circular(100),
                                ),
                                child: Text(
                                  tx.category,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.green,
                                  ),
                                ),
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.calendar_today_rounded,
                                    size: 14,
                                    color: Color(0xFF94A3B8),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    tx.closeDate.length >= 10
                                        ? tx.closeDate.substring(0, 10)
                                        : tx.closeDate,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF64748B),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          // Amount
                          Text(
                            '- ${tx.formattedAmount}',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: tx.isCost
                                  ? const Color(0xFFEF4444)
                                  : const Color(0xFF10B981),
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Description
                          if (tx.description.isNotEmpty)
                            Text(
                              tx.description,

                              style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF4B5563),
                                fontWeight: FontWeight.w500,
                                height: 1.4,
                              ),
                            ),

                          // Date
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Amount Breakdown Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: AppStyle.decoration,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'AMOUNT BREAKDOWN',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildAmountRow(
                            'Actual Price',
                            '₹${tx.actualPrice.toStringAsFixed(2)}',
                            const Color(0xFF374151),
                          ),
                          const SizedBox(height: 8),
                          _buildAmountRow(
                            'Paid Amount',
                            '₹${tx.paidAmount.toStringAsFixed(2)}',
                            const Color(0xFF10B981),
                          ),
                          if ((tx.balanceDue ?? 0) > 0) ...[
                            const SizedBox(height: 8),
                            _buildAmountRow(
                              'Outstanding Balance',
                              '₹${tx.balanceDue!.toStringAsFixed(2)}',
                              const Color(0xFFEF4444),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Transaction Details Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: AppStyle.decoration,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'TRANSACTION DETAILS',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF94A3B8),
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildDetailTile(
                            icon: Icons.category_rounded,
                            label: 'Category',
                            value: tx.category,
                            iconColor: const Color(0xFFF59E0B),
                          ),
                          if (tx.farmName != null && tx.farmName!.isNotEmpty)
                            _buildDetailTile(
                              icon: Icons.landscape_rounded,
                              label: 'Farm Land',
                              value: tx.farmName!,
                              iconColor: const Color(0xFF10B981),
                            ),
                          if (tx.vendorName != null &&
                              tx.vendorName!.isNotEmpty)
                            _buildDetailTile(
                              icon: Icons.store_rounded,
                              label: 'Vendor',
                              value: tx.vendorName!,
                              iconColor: const Color(0xFF6366F1),
                            ),
                          _buildDetailTile(
                            icon: Icons.payment_rounded,
                            label: 'Payment Method',
                            value: tx.paymentMethod.isNotEmpty
                                ? tx.paymentMethod
                                : '—',
                            iconColor: const Color(0xFF8B5CF6),
                          ),
                          if (tx.quantity != null && tx.quantity!.isNotEmpty)
                            _buildDetailTile(
                              icon: Icons.straighten_rounded,
                              label: 'Quantity & Unit',
                              value: '${tx.quantity} ${tx.unit ?? ''}',
                              iconColor: const Color(0xFF0D9488),
                            ),
                        ],
                      ),
                    ),

                    // Recurring Section
                    if (tx.isRecurring) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withAlpha(50),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.primary),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(
                                  Icons.repeat_rounded,
                                  size: 18,
                                  color: Color(0xFFD97706),
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'RECURRING EXPENSE',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFFD97706),
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            if (tx.repeatCycle != null)
                              _buildDetailRow('Repeat Cycle', tx.repeatCycle!),
                            if (tx.reminderType != null)
                              _buildDetailRow('Reminder', tx.reminderType!),
                            if (tx.reminderCustomDate != null &&
                                tx.reminderCustomDate!.isNotEmpty)
                              _buildDetailRow(
                                'Custom Date',
                                tx.reminderCustomDate!,
                              ),
                          ],
                        ),
                      ),
                    ],
                    if (!tx.isEditable) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.textSecondary.withValues(
                            alpha: 0.08,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'This expense belongs to an inactive farm or crop and is view-only.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: tx.isEditable
                            ? () async {
                                final updated = await Get.toNamed(
                                  Routes.addExpense,
                                  arguments: tx,
                                );
                                if (updated == true) Get.back(result: true);
                              }
                            : null,
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Edit Expense'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: AppColors.textSecondary
                              .withValues(alpha: 0.25),
                          disabledForegroundColor: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            _ExpenseEditHistoryTab(controller: controller, expenseId: tx.id),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountRow(String label, String value, Color valueColor) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        label,
        style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
      ),
      Text(
        value,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.bold,
          color: valueColor,
        ),
      ),
    ],
  );

  Widget _buildDetailTile({
    required IconData icon,
    required String label,
    required String value,
    required Color iconColor,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 18, color: iconColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1F2937),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _buildDetailRow(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Color(0xFF92400E)),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF92400E),
          ),
        ),
      ],
    ),
  );
}

class _ExpenseEditHistoryTab extends StatefulWidget {
  const _ExpenseEditHistoryTab({
    required this.controller,
    required this.expenseId,
  });

  final ExpenseController controller;
  final int expenseId;

  @override
  State<_ExpenseEditHistoryTab> createState() => _ExpenseEditHistoryTabState();
}

class _ExpenseEditHistoryTabState extends State<_ExpenseEditHistoryTab> {
  TabController? _tabController;
  int _lastHandledIndex = -1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tabController = DefaultTabController.of(context);
    if (identical(tabController, _tabController)) return;

    _tabController?.removeListener(_handleTabChange);
    _tabController = tabController;
    _lastHandledIndex = -1;
    tabController.addListener(_handleTabChange);
    _handleTabChange();
  }

  @override
  void dispose() {
    _tabController?.removeListener(_handleTabChange);
    super.dispose();
  }

  void _handleTabChange() {
    final tabController = _tabController;
    if (tabController == null || tabController.indexIsChanging) return;

    final selectedIndex = tabController.index;
    if (selectedIndex == _lastHandledIndex) return;
    _lastHandledIndex = selectedIndex;
    if (selectedIndex == 1) {
      unawaited(widget.controller.fetchExpenseEditHistory(widget.expenseId));
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Obx(() {
      if (widget.controller.isLoadingExpenseEditHistory.value) {
        return const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        );
      }

      final error = widget.controller.expenseEditHistoryError.value;
      if (error.isNotEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  error,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => widget.controller.fetchExpenseEditHistory(
                    widget.expenseId,
                  ),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        );
      }

      final logs = widget.controller.expenseEditHistory.toList();
      if (logs.isEmpty) {
        return const Center(
          child: Text(
            'No edit history yet',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        );
      }

      return _ExpenseEditHistoryList(logs: logs);
    }),
  );
}

class _ExpenseEditHistoryList extends StatefulWidget {
  const _ExpenseEditHistoryList({required this.logs});

  final List<ExpenseEditLog> logs;

  @override
  State<_ExpenseEditHistoryList> createState() =>
      _ExpenseEditHistoryListState();
}

class _ExpenseEditHistoryListState extends State<_ExpenseEditHistoryList> {
  final Set<int> _expandedLogs = <int>{};

  @override
  Widget build(BuildContext context) => ListView.separated(
    padding: const EdgeInsets.all(16),
    itemCount: widget.logs.length,
    separatorBuilder: (_, _) => const SizedBox(height: 8),
    itemBuilder: (context, index) {
      final log = widget.logs[index];
      final isExpanded = _expandedLogs.contains(index);
      return _ExpenseEditLogCard(
        log: log,
        isExpanded: isExpanded,
        onTap: () {
          setState(() {
            if (isExpanded) {
              _expandedLogs.remove(index);
            } else {
              _expandedLogs.add(index);
            }
          });
        },
      );
    },
  );
}

class _ExpenseEditLogCard extends StatelessWidget {
  const _ExpenseEditLogCard({
    required this.log,
    required this.isExpanded,
    required this.onTap,
  });

  final ExpenseEditLog log;
  final bool isExpanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: const Color(0xFFE6EBF2)),
    ),
    child: Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        log.editorName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        DateFormat(
                          'd MMM yyyy, h:mm a',
                        ).format(log.editedAt.toLocal()),
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${log.changes.length} ${log.changes.length == 1 ? 'change' : 'changes'}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  isExpanded
                      ? Icons.expand_less_rounded
                      : Icons.expand_more_rounded,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
        ),
        if (isExpanded) ...[
          const Divider(height: 1, color: Color(0xFFEDF1F7)),
          if (log.changes.isEmpty)
            const Padding(
              padding: EdgeInsets.all(14),
              child: Text(
                'No field changes recorded.',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            )
          else
            ...log.changes.map(_buildChange),
        ],
      ],
    ),
  );

  Widget _buildChange(ExpenseEditChange change) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          change.field,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF475569),
          ),
        ),
        const SizedBox(height: 7),
        _valueLine('Old', _formatValue(change.field, change.before), false),
        const SizedBox(height: 4),
        _valueLine('New', _formatValue(change.field, change.after), true),
      ],
    ),
  );

  Widget _valueLine(String label, String value, bool isNew) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 30,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: isNew ? const Color(0xFF16834A) : const Color(0xFFB45353),
          ),
        ),
      ),
      const SizedBox(width: 6),
      Expanded(
        child: Text(
          value,
          style: TextStyle(
            fontSize: 12,
            height: 1.35,
            color: value == 'Not set'
                ? AppColors.textSecondary
                : const Color(0xFF334155),
            fontStyle: value == 'Not set' ? FontStyle.italic : FontStyle.normal,
          ),
        ),
      ),
    ],
  );

  String _formatValue(String field, String? rawValue) {
    final value = rawValue?.trim() ?? '';
    if (value.isEmpty) return 'Not set';
    final key = field.toLowerCase();
    if (key.contains('price') ||
        key.contains('amount') ||
        key.contains('balance')) {
      final amount = double.tryParse(value);
      if (amount != null && amount.isFinite) {
        return NumberFormat.currency(
          locale: 'en_IN',
          symbol: '₹',
          decimalDigits: 2,
        ).format(amount);
      }
    }
    return value;
  }
}
