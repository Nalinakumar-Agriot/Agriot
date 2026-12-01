import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/app_colors.dart';
import '../../../../../core/app_style.dart';
import '../../../../routes/app_routes.dart';
import '../../../../widgets/empty_state_card.dart';
import '../../../../widgets/page_loading.dart';
import '../../controller/inventory_controller.dart';
import '../../model/inventory_model.dart';
import 'inventory_bottom_sheets.dart';

class WarehouseStockTab extends GetView<InventoryController> {
  const WarehouseStockTab({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [_buildInventoryList(context)],
  );

  Widget _buildInventoryList(BuildContext context) => Obx(() {
    if (controller.isLoading.value) {
      return const PageLoading();
    }

    if (controller.errorMessage.value.isNotEmpty) {
      return Center(
        child: Column(
          children: [
            Text(
              controller.errorMessage.value,
              style: const TextStyle(color: AppColors.error),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => controller.refreshInventory(),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    final items = controller.warehouseItems;
    if (items.isEmpty) {
      final filtered = controller.searchQuery.value.isNotEmpty;
      return EmptyStateCard(
        icon: filtered
            ? Icons.filter_alt_off_outlined
            : Icons.warehouse_rounded,
        screenName: filtered
            ? 'No warehouse stock matches your search'
            : 'No warehouse inventory yet',
        desctiption: filtered
            ? 'Try adjusting or clearing your search.'
            : 'No warehouse inventory registered yet. Add your first stock record to start tracking quantities.',
        actionName: filtered ? 'Clear Search' : 'Add Stock',
        onPressed: filtered
            ? controller.clearSearch
            : () => Get.toNamed(Routes.addStockRecord),
      );
    }

    return Column(
      children: [
        ...items.map((item) => _buildWarehouseCard(context, item)),
        if (controller.whLoadingMore.value)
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
      ],
    );
  });

  // ── Warehouse row card — website table row parity ────────────────
  Widget _buildWarehouseCard(BuildContext context, InventoryItemModel item) {
    final status = item.stockStatus;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: AppStyle.decoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header: icon + name / ID Reference + status badge ──
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.info.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.inventory_2_outlined,
                  color: AppColors.info,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.itemName,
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
                      'ID Reference: inv-${item.id}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ),
              _buildStatusBadge(status),
            ],
          ),

          const SizedBox(height: 10),

          // ── Website columns: Category / Depot Qty / Unit Price / Total / Safety / Location ──
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _cell('Category', item.category, isPill: true),
              _cell('Depot Qty Balance', '${item.quantity} ${item.unit}'),
              _cell(
                'Unit Price',
                item.unitPriceDisplay,
                color: (double.tryParse(item.unitPrice) ?? 0) > 0
                    ? const Color(0xFF16A34A)
                    : null,
                placeholder: '—',
              ),
              _cell(
                'Total Price',
                item.totalPriceDisplay,
                color: const Color(0xFF6366F1),
                placeholder: '—',
              ),
              _cell('Safety Stock Limit', '${item.safetyStock} ${item.unit}'),
              _cell('Shed Location', '📍 ${item.location}'),
            ],
          ),

          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Divider(
              color: AppColors.disable.withValues(alpha: 0.2),
              height: 1,
            ),
          ),

          // ── Actions: view / edit / delete / stock log (website) ──
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // _actionButton(
              //   icon: Icons.visibility_outlined,
              //   color: AppColors.info,
              //   tooltip: 'View Details',
              //   onTap: () => showItemDetailsSheet(context, controller, item),
              // ),
              // const SizedBox(width: 6),
              _actionButton(
                icon: Icons.edit_outlined,
                color: AppColors.textSecondary,
                tooltip: 'Edit Item',
                onTap: () => Get.toNamed(
                  Routes.addStockRecord,
                  arguments: {'editItem': item},
                ),
              ),
              const SizedBox(width: 6),
              _actionButton(
                icon: Icons.delete_outline,
                color: AppColors.error,
                tooltip: 'Delete Item',
                onTap: () => showDeleteItemDialog(context, controller, item),
              ),
              const SizedBox(width: 6),
              _actionButton(
                icon: Icons.history_rounded,
                color: AppColors.info,
                tooltip: 'View Stock Log',
                onTap: () => showStockLogSheet(
                  context,
                  controller,
                  item.id,
                  item.itemName,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _cell(
    String label,
    String value, {
    Color? color,
    bool isPill = false,
    String placeholder = '',
  }) {
    final isEmpty = value.isEmpty || (value == '₹0.00' && placeholder == '—');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFBFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 8,
              letterSpacing: 0.4,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          if (isPill)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.info.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.info.withValues(alpha: 0.3),
                ),
              ),
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.info,
                ),
              ),
            )
          else
            Text(
              isEmpty && placeholder.isNotEmpty ? placeholder : value,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color ?? AppColors.textPrimary,
              ),
            ),
        ],
      ),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required Color color,
    required String tooltip,
    required VoidCallback onTap,
  }) => Tooltip(
    message: tooltip,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Icon(icon, size: 15, color: color),
      ),
    ),
  );

  Widget _buildStatusBadge(String status) {
    Color bg;
    Color text;
    switch (status) {
      case 'In Stock':
        bg = const Color(0xFFDCFCE7);
        text = const Color(0xFF16A34A);
        break;
      case 'Low Stock':
        bg = const Color(0xFFFEF3C7);
        text = const Color(0xFFF59E0B);
        break;
      default:
        bg = const Color(0xFFFEE2E2);
        text = const Color(0xFFDC2626);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: text.withValues(alpha: 0.3)),
      ),
      child: Text(
        status,
        style: TextStyle(color: text, fontSize: 9, fontWeight: FontWeight.w600),
      ),
    );
  }
}
