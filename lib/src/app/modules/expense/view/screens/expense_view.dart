import 'package:argiot/src/app/widgets/ledger_filter_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../../core/app_colors.dart';
import '../../../../../core/app_style.dart';
import '../../../../routes/app_routes.dart';
import '../../../../widgets/empty_state_card.dart';
import '../../../../widgets/page_loading.dart';
import '../../../../widgets/custom_app_bar.dart';
import '../../controller/expense_controller.dart';
import '../../../forming/model/transaction_model.dart';

class ExpenseView extends GetView<ExpenseController> {
  const ExpenseView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    body: Obx(() {
      if (controller.isLoading.value) {
        return const PageLoading();
      }
      if (controller.error.isNotEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 48,
                color: Color(0xFF94A3B8),
              ),
              const SizedBox(height: 12),
              Text(
                controller.error.value,
                style: const TextStyle(color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => controller.fetchAll(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),
                child: const Text(
                  'Retry',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        );
      }
      return RefreshIndicator(
        color: AppColors.primary,
        onRefresh: controller.refreshExpenses,
        child: NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            // Lazy loading: fetch the next page near the bottom.
            if (notification.metrics.axis == Axis.vertical) {
              final metrics = notification.metrics;
              if (metrics.pixels >= metrics.maxScrollExtent - 400) {
                controller.loadMore();
              }
            }
            return false;
          },
          child: _buildContent(context),
        ),
      );
    }),
    floatingActionButton: FloatingActionButton(
      onPressed: () {
        Get.toNamed(Routes.addExpense)?.then((result) {
          if (result ?? false) {
            controller.refreshExpenses();
          }
        });
      },
      backgroundColor: AppColors.primary,
      child: const Icon(Icons.add, color: Colors.white),
    ),
  );

  void showSubscriptionExpiryDialog({
    required BuildContext context,
    required String packageName,
    required String expiryDate,
    int?
    daysRemaining, // Pass remaining days if expiring soon, or null/0 if expired
    VoidCallback? onRenew,
  }) {
    final bool isExpired = (daysRemaining ?? 0) <= 0;

    // Dynamic Theme Colors based on status
    final Gradient headerGradient = isExpired
        ? const LinearGradient(
            colors: [Color(0xFFFF416C), Color(0xFFFF4B2B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
        : const LinearGradient(
            colors: [Color(0xFFFF9900), Color(0xFFFF5E00)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          );

    final Color accentColor = isExpired
        ? const Color(0xFFFF416C)
        : const Color(0xFFFF9900);

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.0),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 25,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ─── Header Banner with Glowing Icon ───
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 24,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  gradient: headerGradient,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                ),
                child: Center(
                  child: Column(
                    children: [
                      Container(
                        height: 64,
                        width: 64,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white38, width: 2),
                        ),
                        child: Icon(
                          isExpired
                              ? Icons.warning_amber_rounded
                              : Icons.timer_rounded,
                          size: 36,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        isExpired
                            ? 'Subscription Expired!'
                            : 'Subscription Expiring Soon!',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),

              // ─── Dialog Body Content ───
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      isExpired
                          ? 'Your access to premium features has been suspended. Please renew your plan to continue.'
                          : 'Your active plan will expire in $daysRemaining day(s). Renew now to keep enjoying uninterrupted services.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF6C757D),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Info Card
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F9FA),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE9ECEF)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildSummaryChip(
                            'Plan',
                            packageName,
                            Icons.workspace_premium_rounded,
                            accentColor,
                          ),
                          Container(
                            height: 24,
                            width: 1,
                            color: Colors.grey[300],
                          ),
                          _buildSummaryChip(
                            isExpired ? 'Expired On' : 'Expires On',
                            expiryDate,
                            Icons.event_rounded,
                            accentColor,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ─── Action Buttons ───
                    Row(
                      children: [
                        // Remind Me Later / Cancel
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Get.back(),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              side: BorderSide(color: Colors.grey[300]!),
                            ),
                            child: const Text(
                              'Dismiss',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF6C757D),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),

                        // Renew Now Button
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: headerGradient,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: accentColor.withValues(alpha: 0.35),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: () {
                                Get.back();
                                if (onRenew != null) onRenew();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 13,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'Renew Now',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: !isExpired, // Prevent dismiss if already expired
    );
  }

  Widget _buildSummaryChip(
    String title,
    String value,
    IconData icon,
    Color accentColor,
  ) => Expanded(
    child: Row(
      children: [
        Icon(icon, size: 18, color: accentColor),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 10, color: Color(0xFF8C98A4)),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _buildContent(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            const Text(
              'Expenses',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const Spacer(),
            Obx(() {
              final activeCount = controller.activeFilterCount;
              return IconButton(
                tooltip: 'Filter expenses',
                onPressed: () => _showFilters(context),
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(Icons.filter_list, color: Color(0xFF64748B)),
                    if (activeCount > 0)
                      Positioned(
                        right: -7,
                        top: -7,
                        child: _filterCountBadge(activeCount),
                      ),
                  ],
                ),
              );
            }),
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
        const SizedBox(height: 5),

        // // Search & Filter Bar
        if (controller.isSearchOpen.value) ...[
          _buildSearchAndFilters(),
          const SizedBox(height: 8),
        ],
        if (controller.hasActiveFilters)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Text(
                  '${controller.activeFilterCount} filter(s) applied',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: controller.clearFilters,
                  child: const Text('Clear filters'),
                ),
              ],
            ),
          ),
        Expanded(
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Expense List
                Obx(() {
                  if (controller.expenses.isEmpty) {
                    final filtered =
                        controller.searchQuery.value.isNotEmpty ||
                        controller.hasActiveFilters;
                    return EmptyStateCard(
                      icon: filtered
                          ? Icons.filter_alt_off_outlined
                          : Icons.receipt_long_rounded,
                      screenName: filtered
                          ? 'No expenses match your filters'
                          : 'No expenses found',
                      actionName: filtered ? 'Clear Filters' : 'Add Expense',
                      desctiption: filtered
                          ? 'Try adjusting or clearing your search and filters.'
                          : 'Start tracking your farm expenses by adding your first entry.',
                      onPressed: filtered
                          ? controller.clearFilters
                          : () => Get.toNamed(Routes.addExpense),
                    );
                  }
                  final groupedExpenses = <DateTime, List<Transaction>>{};
                  for (final expense in controller.expenses) {
                    final date = _expenseDate(expense);
                    if (date == null) continue;
                    groupedExpenses
                        .putIfAbsent(date, () => <Transaction>[])
                        .add(expense);
                  }
                  final sortedDates = groupedExpenses.keys.toList()
                    ..sort((a, b) => b.compareTo(a));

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
                        ...groupedExpenses[date]!.map(
                          (expense) => _buildExpenseCard(expense),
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
                      const SizedBox(height: 80),
                    ],
                  );
                }),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  DateTime? _expenseDate(Transaction expense) {
    if (expense.closeDate.isEmpty) return null;
    final parsed = DateTime.tryParse(expense.closeDate);
    return parsed == null
        ? null
        : DateTime(parsed.year, parsed.month, parsed.day);
  }

  Future<void> _showFilters(BuildContext context) async {
    final from = controller.dateFrom.value;
    final to = controller.dateTo.value;
    final selected = await LedgerFilterBottomSheet.show(
      context: context,
      categories: controller.categoryOptions.toList(),
      customers: const [],
      farms: const [],
      paymentMethods: controller.paymentMethodOptions.toList(),
      showInventorySearch: true,
      initial: LedgerFilterValues(
        category: controller.selectedCategory.value,
        paymentMethod: controller.selectedPaymentMethod.value,
        inventoryQuery: controller.inventoryQuery.value,
        fromDate: from,
        toDate: to,
        outstandingOnly: controller.outstandingOnly.value,
      ),
    );
    if (selected == null) return;
    controller.setFilters(
      category: selected.category,
      paymentMethod: selected.paymentMethod,
      from: selected.fromDate,
      to: selected.toDate,
      onlyOutstanding: selected.outstandingOnly,
      inventorySearch: selected.inventoryQuery,
    );
  }

  Widget _filterCountBadge(int count) => Container(
    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
    decoration: const BoxDecoration(
      color: AppColors.primary,
      shape: BoxShape.circle,
    ),
    child: Text(
      '$count',
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 9,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  Widget _buildSearchAndFilters() => Column(
    children: [
      Container(
        height: 42,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: TextField(
          onChanged: controller.setSearch,
          style: const TextStyle(fontSize: 13),
          decoration: const InputDecoration(
            hintText: 'Search expenses...',
            hintStyle: TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
            prefixIcon: Icon(Icons.search, color: Color(0xFF9CA3AF), size: 18),
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      ),
    ],
  );

  Widget _buildExpenseCard(Transaction tx) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    decoration: AppStyle.decoration,
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () async {
        final updated = await Get.toNamed(
          Routes.expenseDetails,
          arguments: tx,
        );
        if (updated == true) await controller.refreshExpenses();
      },
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    tx.description.isNotEmpty ? tx.description : tx.category,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  tooltip: tx.isEditable
                      ? 'Edit expense'
                      : 'Linked inactive farm or crop is view-only',
                  onPressed: tx.isEditable
                      ? () async {
                          final updated = await Get.toNamed(
                            Routes.addExpense,
                            arguments: tx,
                          );
                          if (updated == true) {
                            await controller.refreshExpenses();
                          }
                        }
                      : null,
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.all(4),
                  icon: Icon(
                    tx.isEditable ? Icons.edit_outlined : Icons.lock_outline,
                    size: 18,
                    color: tx.isEditable
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                ),
                Text(
                  tx.formattedAmount,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: tx.isCost
                        ? const Color(0xFFEF4444)
                        : const Color(0xFF10B981),
                  ),
                ),
              ],
            ),
            // const SizedBox(height: 4),
            if (tx.farmName != null && tx.farmName!.isNotEmpty) ...[
              Row(
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.inventory_2_outlined,
                        size: 13,
                        color: Color(0xFF198754),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        tx.category,
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.place_outlined,
                    size: 13,
                    color: Color(0xFF198754),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    tx.farmName!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.credit_card_rounded,
                      size: 12,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      tx.paymentMethod,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                if ((tx.balanceDue ?? 0) > 0) ...[
                  Row(
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        size: 12,
                        color: Color(0xFFEF4444),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        'Outstanding: ₹${tx.balanceDue!.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 10,
                          color: Color(0xFFEF4444),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class ExpenseScreen extends StatelessWidget {
  const ExpenseScreen({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
    appBar: CustomAppBar(titleText: 'Expenses', showBackButton: true),
    body: ExpenseView(),
  );
}
