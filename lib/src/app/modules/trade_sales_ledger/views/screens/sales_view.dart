import 'package:argiot/src/app/widgets/ledger_filter_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../../core/app_colors.dart';
import '../../../../routes/app_routes.dart';
import '../../../../widgets/page_loading.dart';
import '../../../../widgets/custom_app_bar.dart';
import '../../controller/trade_sales_list_controller.dart';
import '../../model/trade_sales_transaction_model.dart';

class SalesView extends GetView<TradeSalesListController> {
  const SalesView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const CustomAppBar(titleText: 'Sales'),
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

  Widget _buildContent(BuildContext context) => SingleChildScrollView(
    physics: const AlwaysScrollableScrollPhysics(),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // const SizedBox(height: 8),
          // _buildStatsCards(),
          // const SizedBox(height: 16),
          _buildSearchAndFilters(context),
          const SizedBox(height: 12),
          Obx(() {
            if (!controller.hasActiveFilters) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  if (controller.selectedFarm.value != null)
                    _buildFilterChip(
                      label: controller.selectedFarm.value!,
                      onRemove: () => controller.setFarmFilter(null),
                    ),
                  if (controller.selectedCategory.value != null)
                    _buildFilterChip(
                      label: controller.selectedCategory.value!,
                      onRemove: () => controller.setCategoryFilter(null),
                    ),
                  if (controller.selectedDateFilter.value != null)
                    _buildFilterChip(
                      label: controller.selectedDateFilter.value!
                          .replaceAll('_', ' ')
                          .toUpperCase(),
                      onRemove: () => controller.setDateFilter(null),
                    ),
                  if (controller.selectedCustomer.value != null)
                    Chip(
                      label: Text(
                        'Customer: ${controller.selectedCustomer.value}',
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                  if (controller.selectedPaymentMethod.value != null)
                    Chip(
                      label: Text(
                        'Payment: ${controller.selectedPaymentMethod.value}',
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                  if (controller.dateFrom.value != null &&
                      controller.dateTo.value != null)
                    Chip(
                      label: Text(
                        '${DateFormat('dd MMM').format(controller.dateFrom.value!)} – ${DateFormat('dd MMM').format(controller.dateTo.value!)}',
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                  if (controller.outstandingOnly.value)
                    const Chip(
                      label: Text(
                        'Outstanding only',
                        style: TextStyle(fontSize: 11),
                      ),
                    ),
                  ActionChip(
                    label: const Text(
                      'Clear All',
                      style: TextStyle(fontSize: 11, color: Color(0xFFEF4444)),
                    ),
                    onPressed: controller.clearFilters,
                    backgroundColor: const Color(0xFFFEF2F2),
                  ),
                ],
              ),
            );
          }),
          // const Row(
          //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //   children: [ Text(
          //         'Sales',
          //         style: TextStyle(
          //           fontSize: 13,
          //           fontWeight: FontWeight.bold,
          //           color: Color(0xFF374151),
          //         ),
          //       )

          //   ],
          // ),
          // const SizedBox(height: 8),
          Obx(() {
            if (controller.transactions.isEmpty) {
              return _buildEmptyState();
            }
            final groupedSales = <DateTime, List<TradeSalesTransaction>>{};
            for (final sale in controller.transactions) {
              final date = _saleDate(sale);
              if (date == null) continue;
              groupedSales
                  .putIfAbsent(date, () => <TradeSalesTransaction>[])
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
  );

  DateTime? _saleDate(TradeSalesTransaction sale) {
    if (sale.closeDate.isEmpty) return null;
    final parsed = DateTime.tryParse(sale.closeDate);
    return parsed == null
        ? null
        : DateTime(parsed.year, parsed.month, parsed.day);
  }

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
      const SizedBox(width: 8),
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
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 1,
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$activeCount',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      }),
    ],
  );

  Future<void> _showFilters(BuildContext context) async {
    final from = controller.dateFrom.value;
    final to = controller.dateTo.value;
    final selected = await LedgerFilterBottomSheet.show(
      context: context,
      categories: controller.categories,
      customers: controller.customerOptions.toList(),
      farms: controller.uniqueFarms,
      paymentMethods: controller.paymentMethodOptions.toList(),
      showCustomer: true,
      showFarm: true,
      initial: LedgerFilterValues(
        category: controller.selectedCategory.value,
        customer: controller.selectedCustomer.value,
        farm: controller.selectedFarm.value,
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
      farm: selected.farm,
      paymentMethod: selected.paymentMethod,
      from: selected.fromDate,
      to: selected.toDate,
      onlyOutstanding: selected.outstandingOnly,
    );
  }

  Widget _buildFilterChip({
    required String label,
    required VoidCallback onRemove,
  }) => Chip(
    label: Text(
      label,
      style: const TextStyle(fontSize: 11, color: Color(0xFF374151)),
    ),
    deleteIcon: const Icon(Icons.close, size: 14),
    onDeleted: onRemove,
    backgroundColor: const Color(0xFFF1F5F9),
    side: const BorderSide(color: Color(0xFFE2E8F0)),
    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    visualDensity: VisualDensity.compact,
  );

  /// One sale row — mirrors the columns of financials_sales.html:
  /// Close Date | Buyer/Customer (+payment method) | Farm Land |
  /// Crop/Variety badge | Status badge | Amount (+Paid/Due) | Actions.
  Widget _buildSaleCard(
    TradeSalesTransaction tx,
    BuildContext context,
  ) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFFE8ECF2)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.03),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => Get.toNamed(Routes.salesDetails, arguments: tx.id),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // // ── Close Date ────────────────────────────────────────────
            // Row(
            //   children: [
            //     const Icon(
            //       Icons.calendar_today_outlined,
            //       size: 13,
            //       color: Color(0xFF94A3B8),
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

            // ── Buyer / Customer + payment method ─────────────────────
            Row(
              children: [
                Expanded(
                  child: Text(
                    tx.buyerLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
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
              children: [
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
                _buildPill(tx.cropLabel, const Color(0xFF198754)),
                const SizedBox(width: 6),
                _buildPill(
                  tx.statusLabel,
                  tx.isReceived
                      ? const Color(0xFF198754)
                      : const Color(0xFFD97706),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.credit_card_rounded,
                      size: 12,
                      color: Color(0xFF94A3B8),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      tx.paymentMethodLabel,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Color(0xFF94A3B8),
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

            // const SizedBox(height: 8),

            // ── Crop / Variety + Status + Actions ─────────────────────
            // Row(
            //   children: [
            //     Flexible(
            //       child: _buildPill(tx.cropLabel, const Color(0xFF198754)),
            //     ),
            //     const SizedBox(width: 6),
            //     Flexible(
            //       child: _buildPill(
            //         tx.statusLabel,
            //         tx.isReceived
            //             ? const Color(0xFF198754)
            //             : const Color(0xFFD97706),
            //       ),
            //     ),
            //     const Spacer(),
            //     _rowAction(
            //       icon: Icons.visibility_outlined,
            //       color: const Color(0xFF0EA5E9),
            //       tooltip: 'View Sale Details',
            //       onTap: () =>
            //           Get.toNamed(Routes.salesDetails, arguments: tx.id),
            //     ),
            //     const SizedBox(width: 4),
            //     _rowAction(
            //       icon: Icons.delete_outline_rounded,
            //       color: const Color(0xFFEF4444),
            //       tooltip: 'Delete Sale',
            //       onTap: () => _confirmDelete(context, tx),
            //     ),
            //   ],
            // ),
          ],
        ),
      ),
    ),
  );

  Widget _buildPill(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: color.withValues(alpha: 0.35)),
    ),
    child: Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontSize: 8, fontWeight: FontWeight.w600, color: color),
    ),
  );

  Widget _buildEmptyState() => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFFE8ECF2)),
    ),
    child: Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Color(0xFFF5F7FA),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.sell_rounded,
            size: 36,
            color: Color(0xFF94A3B8),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'No sales found',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'No sales records found. Add one to get started.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
        ),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: () => Get.toNamed(Routes.newSales),
          icon: const Icon(Icons.add, color: Colors.white, size: 18),
          label: const Text(
            'Add Sale',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ],
    ),
  );
}
