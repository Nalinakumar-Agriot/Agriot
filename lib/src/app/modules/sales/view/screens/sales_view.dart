import 'package:argiot/src/app/widgets/empty_state_card.dart';
import 'package:argiot/src/app/widgets/ledger_filter_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../../core/app_colors.dart';
import '../../../../../core/app_style.dart';
import '../../../../routes/app_routes.dart';
import '../../../../widgets/page_loading.dart';
import '../../controller/sales_list_controller.dart';
import '../../model/sales_transaction_model.dart';

class SalesScreen extends GetView<SalesListController> {
  const SalesScreen({super.key});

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
        onRefresh: controller.refreshSales,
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
      onPressed: () => Get.toNamed(Routes.newSales),
      backgroundColor: AppColors.primary,
      child: const Icon(Icons.add, color: Colors.white),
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
              'Sales',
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
                tooltip: 'Filter sales',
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
        const SizedBox(height: 6),
        // _buildStatsCards(),
        if (controller.isSearchOpen.value) ...[
          _buildSearchAndFilters(context),
          const SizedBox(height: 8),
        ],

        Expanded(
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Obx(() {
                  final sales = controller.transactions;
                  if (sales.isEmpty) {
                    final filtered =
                        controller.searchQuery.value.isNotEmpty ||
                        controller.hasActiveFilters;
                    return EmptyStateCard(
                      icon: filtered
                          ? Icons.filter_alt_off_outlined
                          : Icons.sell_rounded,
                      screenName: filtered
                          ? 'No sales match your search'
                          : 'No sales found',
                      actionName: filtered ? 'Clear Search' : 'Add Sale',
                      desctiption: filtered
                          ? 'Try adjusting or clearing your search.'
                          : 'No sales records found. Add one to get started.',
                      onPressed: filtered
                          ? controller.clearFilters
                          : () => Get.toNamed(Routes.newSales),
                    );
                  }
                  final groupedSales = <DateTime, List<SalesTransaction>>{};
                  for (final sale in sales) {
                    final date = _saleDate(sale);
                    if (date == null) continue;
                    groupedSales
                        .putIfAbsent(date, () => <SalesTransaction>[])
                        .add(sale);
                  }
                  final sortedDates = groupedSales.keys.toList()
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
                        ...groupedSales[date]!.map(
                          (sale) => _buildSaleCard(sale, context),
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

  DateTime? _saleDate(SalesTransaction sale) {
    if (sale.closeDate.isEmpty) return null;
    final parsed = DateTime.tryParse(sale.closeDate);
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
      customers: controller.customerOptions.toList(),
      farms: const [],
      paymentMethods: controller.paymentMethodOptions.toList(),
      showCustomer: true,
      initial: LedgerFilterValues(
        category: controller.selectedCategory.value,
        customer: controller.selectedCustomer.value,
        paymentMethod: controller.selectedPaymentMethod.value,
        fromDate: from,
        toDate: to,
        outstandingOnly: controller.outstandingOnly.value,
      ),
    );
    if (selected == null) return;
    controller.setFilters(
      category: selected.category,
      customer: selected.customer,
      paymentMethod: selected.paymentMethod,
      from: selected.fromDate,
      to: selected.toDate,
      onlyOutstanding: selected.outstandingOnly,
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

  Widget _buildSearchAndFilters(BuildContext context) => Row(
    children: [
      Expanded(
        flex: 4,
        child: Container(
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
              hintText: 'Search sales...',
              hintStyle: TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
              prefixIcon: Icon(
                Icons.search,
                color: Color(0xFF9CA3AF),
                size: 18,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ),
    ],
  );
  // One sale row — mirrors the columns of financials_sales.html:
  /// Close Date | Buyer/Customer (+payment method) | Farm Land |
  /// Crop/Variety badge | Status badge | Amount (+Paid/Due) | Actions.
  Widget _buildSaleCard(SalesTransaction tx, BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    decoration: AppStyle.decoration,
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => Get.toNamed(Routes.salesDetails, arguments: tx.id),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // // ── Close Date ────────────────────────────────────────────
            // Row(
            //   children: [
            //     const Icon(
            //       Icons.calendar_today_outlined,
            //       size: 13,
            //       color: AppColors.textSecondary,
            //     ),
            //     const SizedBox(width: 5),
            //     Text(
            //       date,
            //       style: const TextStyle(
            //         fontSize: 12,
            //         fontWeight: FontWeight.w600,
            //         color: Color(0xFF334155),
            //       ),
            //     ),
            //     const Spacer(),
            //     // ── Amount (+Paid/Due sub-lines) ──────────────────────
            //     Column(
            //       crossAxisAlignment: CrossAxisAlignment.end,
            //       children: [
            //         Text(
            //           '+${tx.formattedAmount}',
            //           style: const TextStyle(
            //             fontSize: 14,
            //             fontWeight: FontWeight.bold,
            //             color: Color(0xFF198754),
            //           ),
            //         ),
            //       ],
            //     ),
            //   ],
            // ),
            // const SizedBox(height: 4),

            // ── Buyer / Customer + payment method ─────────────────────
            Row(
              children: [
                Expanded(
                  child: Text(
                    tx.buyerLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ),
                Text(
                  '+${tx.formattedAmount}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF198754),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 3),
            // ── Farm Land ─────────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildPill(
                  tx.cropLabel,
                  const Color(0xFF198754),
                  Icons.account_balance_wallet_outlined,
                ),

                const SizedBox(width: 6),
                Expanded(
                  child: Row(
                    children: [
                      const Icon(
                        Icons.place_outlined,
                        size: 13,
                        color: Color(0xFF198754),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          tx.farmLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF334155),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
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
                      tx.paymentMethodLabel,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                if (tx.showPaidDue)
                  Text(
                    'Paid: ₹${tx.paidOrAmount.toStringAsFixed(2)}  •  Due: ₹${tx.dueAmount.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF64748B),
                    ),
                  )
                else if (tx.showDueOnly)
                  Text(
                    'Due: ₹${tx.dueAmount.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFDC2626),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  Widget _buildPill(String text, Color color, IconData? icon) => Row(
    children: [
      Icon(icon ?? Icons.tag_rounded, size: 12, color: color),
      const SizedBox(width: 4),
      Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 11, color: Color(0xFF334155)),
      ),
    ],
  );
}
