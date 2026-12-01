import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/app_colors.dart';
import '../../../../../core/app_style.dart';
import '../../../../routes/app_routes.dart';
import '../../../../widgets/empty_state_card.dart';
import '../../../../widgets/page_loading.dart';
import '../../controller/inventory_controller.dart';
import '../../model/harvest_stock_model.dart';
import 'harvest_loss_sheets.dart';

/// Website #harvest_stock tab parity: stats cards, farm/status filters
/// and harvest batch cards with Sale / Loss actions.
class HarvestStockTab extends GetView<InventoryController> {
  const HarvestStockTab({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [_buildHarvestList(context)],
  );
  // ── Harvest batch cards (website table rows) ─────────────────────
  Widget _buildHarvestList(BuildContext context) => Obx(() {
    if (controller.isLoading.value && !controller.hvLoaded.value) {
      return const PageLoading();
    }
    final items = controller.harvestItems;
    if (items.isEmpty) {
      final filtered =
          controller.searchQuery.value.isNotEmpty ||
          controller.harvestFarmId.value != null ||
          controller.harvestStatus.value != null;
      return EmptyStateCard(
        icon: filtered
            ? Icons.filter_alt_off_outlined
            : Icons.agriculture_rounded,
        screenName: filtered
            ? 'No harvest stock matches your search'
            : 'No harvest stock yet',
        desctiption: filtered
            ? 'Try adjusting or clearing your search and filters.'
            : 'No harvest stock recorded yet. Harvested crop yields will appear here.',
        actionName: filtered ? 'Clear Filters' : 'Go to Crops',
        onPressed: filtered
            ? controller.clearHarvestFilters
            : () => Get.toNamed(Routes.cropOverview),
      );
    }
    return Column(
      children: [
        ...items.map((item) => _buildHarvestCard(context, item)),
        if (controller.hvLoadingMore.value)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 4),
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
      ],
    );
  });

  Widget _buildHarvestCard(BuildContext context, HarvestStockItem item) {
    final hasStock = item.availableQty > 0.001;
    final batches = item.sellableBatches;
    final (statusColor, statusBg) = switch (item.statusBadge) {
      'success' => (AppColors.success, AppColors.success),
      'warning' => (AppColors.warning, AppColors.warning),
      'danger' => (AppColors.danger, AppColors.danger),
      _ => (AppColors.slate, AppColors.slate),
    };
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: AppStyle.decoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: crop + status
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.eco_rounded,
                  color: AppColors.success,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.cropName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        'Batch #${item.id}',
                        if (item.cropVariety.isNotEmpty) item.cropVariety,
                        if (item.updatedAt != null)
                          _formatUpdatedAt(item.updatedAt!),
                      ].join(' • '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusBg.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: statusColor.withValues(alpha: 0.4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, size: 6, color: statusColor),
                    const SizedBox(width: 4),
                    Text(
                      item.status,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Farm land
          Row(
            children: [
              const Icon(
                Icons.location_on_rounded,
                size: 13,
                color: AppColors.danger,
              ),
              const SizedBox(width: 3),
              Expanded(
                child: Text(
                  item.farmName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Yield breakdown
          Row(
            children: [
              _yieldChip(
                'Harvested',
                item.initialYield,
                item.unit,
                AppColors.slate,
              ),
              _yieldChip('Sold', item.soldQty, item.unit, AppColors.info),
              _yieldChip(
                'Loss',
                item.lossQty,
                item.unit,
                AppColors.danger,
                onTap: item.lossQty > 0.001
                    ? () => showLossHistorySheet(context, item)
                    : null,
              ),
              _yieldChip(
                'Available',
                item.availableQty,
                item.unit,
                hasStock ? AppColors.success : AppColors.disable,
              ),
            ],
          ),
          if (batches.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Available batches',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                if (item.gradeSplits.length > 1)
                  TextButton.icon(
                    onPressed: () => _showGradeBreakdown(context, item),
                    icon: const Icon(Icons.bar_chart_rounded, size: 14),
                    label: const Text('Grades', style: TextStyle(fontSize: 10)),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      minimumSize: const Size(0, 30),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                if (item.availableQty > 0.001) _buildSaleAction(item),
              ],
            ),
            const SizedBox(height: 6),
            ...batches.map((batch) => _buildBatchRow(context, item, batch)),
          ],
          const SizedBox(height: 6),
          // Value + actions
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '₹${item.estValue.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    // if (item.pricePerMt > 0)
                    //   Text(
                    //     '@ ₹${item.pricePerMt}/${item.unit}',
                    //     style: const TextStyle(
                    //       fontSize: 9,
                    //       color: AppColors.textSecondary,
                    //     ),
                    //   ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              _actionButton(
                label: 'Loss',
                icon: Icons.delete_outline_rounded,
                color: AppColors.danger,
                enabled: hasStock,
                onPressed: () => showRecordLossSheet(context, item),
              ),
              if (item.lossQty > 0.001) ...[
                const SizedBox(width: 6),
                _actionButton(
                  label: 'History',
                  icon: Icons.history_rounded,
                  color: AppColors.slate,
                  enabled: true,
                  onPressed: () => showLossHistorySheet(context, item),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBatchRow(
    BuildContext context,
    HarvestStockItem item,
    HarvestStockBatch batch,
  ) => Container(
    margin: const EdgeInsets.only(bottom: 6),
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
    decoration: BoxDecoration(
      color: const Color(0xFFF8FAFC),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: AppColors.border),
    ),
    child: Row(
      children: [
        const Icon(
          Icons.inventory_2_outlined,
          size: 15,
          color: AppColors.primary,
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Batch #${batch.batchNo}'
                '${batch.flushNo > 0 ? ' · Flush #${batch.flushNo}' : ''}'
                ' · ${batch.quality}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${batch.availableQty.toStringAsFixed(2)} ${batch.unit}'
                '${batch.price > 0 ? ' · ₹${batch.price.toStringAsFixed(2)}/${batch.unit}' : ''}',
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _buildSaleAction(HarvestStockItem item) {
    final grades = item.gradeSplits;
    final button = TextButton.icon(
      onPressed: grades.length > 1
          ? null
          : () => _openSale(item, grade: grades.isEmpty ? null : grades.first),
      icon: const Icon(Icons.shopping_cart_outlined, size: 14),
      label: const Text('Add Sale', style: TextStyle(fontSize: 10,
                fontWeight: FontWeight.w600,)),
      style: TextButton.styleFrom(
        foregroundColor: AppColors.success,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        minimumSize: const Size(0, 30),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
    if (grades.length <= 1) return button;

    return PopupMenuButton<HarvestStockGrade>(
      onSelected: (grade) => _openSale(item, grade: grade),
      itemBuilder: (_) => grades
          .map(
            (grade) => PopupMenuItem<HarvestStockGrade>(
              value: grade,
              child: Text(
                '${grade.grade} · ${grade.quantity.toStringAsFixed(2)} '
                '${grade.unit} · ₹${grade.price.toStringAsFixed(2)}/${grade.unit}',
                style: const TextStyle(fontSize: 12),
              ),
            ),
          )
          .toList(),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.shopping_cart_outlined,
              size: 14,
              color: AppColors.success,
            ),
            SizedBox(width: 4),
            Text(
              'Sale',
              style: TextStyle(
                fontSize: 10,
                color: AppColors.success,
                fontWeight: FontWeight.w600,
              ),
            ),
            Icon(Icons.arrow_drop_down, size: 16, color: AppColors.success),
          ],
        ),
      ),
    );
  }

  Future<void> _openSale(
    HarvestStockItem item, {
    HarvestStockGrade? grade,
  }) async {
    final saved = await Get.toNamed(
      Routes.newSales,
      arguments: {
        'farmId': item.farmId,
        'cropId': item.cropId,
        'cropName': item.cropName,
        'grade': grade?.grade,
        'unit': grade?.unit ?? item.unit,
      },
    );
    if (saved == true) {
      await Future.wait([
        controller.fetchHarvest(force: true),
        controller.fetchStats(),
      ]);
    }
  }

  Widget _yieldChip(
    String label,
    double qty,
    String unit,
    Color color, {
    VoidCallback? onTap,
  }) => Expanded(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Column(
          children: [
            Text(
              qty.toStringAsFixed(1),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            Text(
              '$label ($unit)',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 8,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  String _formatUpdatedAt(String value) {
    final date = DateTime.tryParse(value);
    if (date == null) return '';
    return '${date.day.toString().padLeft(2, '0')} '
        '${_monthName(date.month)} ${date.year}';
  }

  String _monthName(int month) => const [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ][month - 1];

  Future<void> _showGradeBreakdown(
    BuildContext context,
    HarvestStockItem item,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${item.cropName}${item.cropVariety.isEmpty ? '' : ' (${item.cropVariety})'}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${item.farmName} · ${item.availableQty.toStringAsFixed(2)} ${item.unit} available · ₹${item.estValue.toStringAsFixed(2)} estimated value',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: item.gradeSplits.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final grade = item.gradeSplits[index];
                    return Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.verified_rounded,
                            color: AppColors.primary,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  grade.grade,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${grade.quantity.toStringAsFixed(2)} ${grade.unit} · ₹${grade.price.toStringAsFixed(2)} / ${grade.unit}',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '₹${grade.amount.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.success,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionButton({
    required String label,
    required IconData icon,
    required Color color,
    required bool enabled,
    required VoidCallback onPressed,
  }) => InkWell(
    onTap: enabled ? onPressed : null,
    borderRadius: BorderRadius.circular(8),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: enabled ? color.withValues(alpha: 0.08) : AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: enabled ? color.withValues(alpha: 0.4) : AppColors.border,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, size: 14, color: enabled ? color : AppColors.disable),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w700,
              color: enabled ? color : AppColors.disable,
            ),
          ),
        ],
      ),
    ),
  );
}
