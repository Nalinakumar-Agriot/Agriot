import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:argiot/src/app/widgets/searchable_dropdown.dart';
import '../../../../../core/app_colors.dart';
import '../../controller/inventory_controller.dart';
import '../../model/inventory_model.dart';

// ═══════════════════════════════════════════════════════════════════
// Stats card — mirrors website card-stats (label / value / sublabel)
// ═══════════════════════════════════════════════════════════════════
class InventoryStatsCard extends StatelessWidget {
  final String label;
  final String value;
  final String subLabel;
  final IconData icon;
  final Color color;

  const InventoryStatsCard({
    super.key,
    required this.label,
    required this.value,
    required this.subLabel,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 22, color: color),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 9,
                      letterSpacing: 0.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  Text(
                    subLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 9,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}

// ═══════════════════════════════════════════════════════════════════
// Filter dropdown — compact select like the website filter bars
// ═══════════════════════════════════════════════════════════════════
class InventoryFilterDropdown extends StatelessWidget {
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  const InventoryFilterDropdown({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDefault = value == options.first;
    return InkWell(
      onTap: () => _showOptions(context),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: isDefault ? Colors.white : AppColors.primary.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isDefault ? AppColors.border : AppColors.primary,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isDefault ? FontWeight.w500 : FontWeight.w700,
                  color: isDefault ? AppColors.textSecondary : AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 14,
              color: isDefault ? AppColors.textSecondary : AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }

  void _showOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: ListView.separated(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: options.length,
          separatorBuilder: (_, __) =>
              const Divider(height: 1, color: Color(0xFFF1F5F9)),
          itemBuilder: (_, index) {
            final option = options[index];
            final selected = option == value;
            return ListTile(
              dense: true,
              title: Text(
                option,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? AppColors.primary : AppColors.textPrimary,
                ),
              ),
              trailing: selected
                  ? const Icon(Icons.check_rounded,
                      size: 18, color: AppColors.primary)
                  : null,
              onTap: () {
                Navigator.pop(ctx);
                onChanged(option);
              },
            );
          },
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// Add Stock Log sheet — website add_stock_log_modal parity
// ═══════════════════════════════════════════════════════════════════
Future<void> showAddLogSheet(
    BuildContext context, InventoryController controller) async {
  await controller.fetchAllItemsForLog();
  if (!context.mounted) return;

  int? selectedId;
  final qtyCtrl = TextEditingController();
  final notesCtrl = TextEditingController();
  DateTime selectedDate = DateTime.now();

  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheetState) {
        final items = controller.allItems;
        final selected = selectedId == null
            ? null
            : items.firstWhereOrNull((i) => i.id == selectedId);
        final qty = double.tryParse(qtyCtrl.text) ?? 0;
        final exceedsStock = selected != null && qty > selected.quantity;

        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.playlist_add_check_circle_outlined,
                        color: Color(0xFF16A34A)),
                    SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Add Stock Log',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold)),
                          Text('Record inventory usage or return',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text('Inventory Item *',
                    style: TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                SearchableDropdown<int>(
                  value: selectedId,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                  hint: const Text('-- Select Item --',
                      style: TextStyle(fontSize: 12)),
                  items: items
                      .map((i) => DropdownMenuItem(
                            value: i.id,
                            child: Text(
                              '${i.itemName}  (${i.quantity} ${i.unit})',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ))
                      .toList(),
                  displayItem: (v) {
                    final i = items.firstWhereOrNull((e) => e.id == v);
                    return i == null
                        ? ''
                        : '${i.itemName}  (${i.quantity} ${i.unit})';
                  },
                  onChanged: (v) => setSheetState(() => selectedId = v),
                ),
                if (selected != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Current stock: ${selected.quantity} ${selected.unit}',
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textSecondary),
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Qty *',
                              style: TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 6),
                          TextField(
                            controller: qtyCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            onChanged: (_) => setSheetState(() {}),
                            decoration: InputDecoration(
                              hintText: 'e.g. 5',
                              suffixText: selected?.unit ?? 'Units',
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 12),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                    color: AppColors.border),
                              ),
                            ),
                            style: const TextStyle(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Date *',
                              style: TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 6),
                          InkWell(
                            onTap: () async {
                              final picked = await showDatePicker(
                                context: ctx,
                                initialDate: selectedDate,
                                firstDate: DateTime(2020),
                                lastDate: DateTime(2100),
                              );
                              if (picked != null) {
                                setSheetState(() => selectedDate = picked);
                              }
                            },
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 13),
                              decoration: BoxDecoration(
                                border: Border.all(color: AppColors.border),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.calendar_today_outlined,
                                      size: 14,
                                      color: AppColors.textSecondary),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${selectedDate.year.toString().padLeft(4, '0')}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (exceedsStock) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3CD),
                      border: Border.all(color: const Color(0xFFFFC107)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Quantity exceeds current stock!',
                      style: TextStyle(fontSize: 12, color: Color(0xFF856404)),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                const Text('Notes',
                    style: TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                TextField(
                  controller: notesCtrl,
                  decoration: InputDecoration(
                    hintText:
                        'e.g. Used for field work, returned unused batch...',
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _LogActionButton(
                        label: 'Out',
                        subLabel: 'Usage / Deduction',
                        icon: Icons.arrow_upward_rounded,
                        color: const Color(0xFFDC2626),
                        bg: const Color(0xFFFEE2E2),
                        border: const Color(0xFFFCA5A5),
                        onTap: () => _submitLog(
                          ctx,
                          controller,
                          selectedId: selectedId,
                          action: 'remove',
                          qty: qty,
                          date: selectedDate,
                          notes: notesCtrl.text,
                          item: selected,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _LogActionButton(
                        label: 'In',
                        subLabel: 'Return / Restock',
                        icon: Icons.arrow_downward_rounded,
                        color: const Color(0xFF16A34A),
                        bg: const Color(0xFFDCFCE7),
                        border: const Color(0xFF86EFAC),
                        onTap: () => _submitLog(
                          ctx,
                          controller,
                          selectedId: selectedId,
                          action: 'add',
                          qty: qty,
                          date: selectedDate,
                          notes: notesCtrl.text,
                          item: selected,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    ),
  );
}

Future<void> _submitLog(
  BuildContext ctx,
  InventoryController controller, {
  required int? selectedId,
  required String action,
  required double qty,
  required DateTime date,
  required String notes,
  required InventoryItemModel? item,
}) async {
  if (selectedId == null) {
    _toast('Please select an inventory item.');
    return;
  }
  if (qty <= 0) {
    _toast('Please enter a valid quantity.');
    return;
  }
  if (action == 'remove' && item != null && qty > item.quantity) {
    _toast('Quantity exceeds current stock.');
    return;
  }
  final dateStr =
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  final error = await controller.addStockLog(
    itemId: selectedId,
    action: action,
    quantity: qty,
    logDate: dateStr,
    notes: notes.trim(),
  );
  if (ctx.mounted) Navigator.pop(ctx);
  if (error != null) {
    _toast(error);
  } else {
    _toast(action == 'add'
        ? 'Stock added successfully.'
        : 'Stock deducted successfully.');
  }
}

class _LogActionButton extends StatelessWidget {
  final String label;
  final String subLabel;
  final IconData icon;
  final Color color;
  final Color bg;
  final Color border;
  final VoidCallback onTap;

  const _LogActionButton({
    required this.label,
    required this.subLabel,
    required this.icon,
    required this.color,
    required this.bg,
    required this.border,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: bg,
            border: Border.all(color: border, width: 1.5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Icon(icon, size: 22, color: color),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.bold, color: color),
              ),
              Text(
                subLabel,
                style: TextStyle(
                    fontSize: 10, color: color.withValues(alpha: 0.8)),
              ),
            ],
          ),
        ),
      );
}

// ═══════════════════════════════════════════════════════════════════
// Stock log history sheet — website stock log offcanvas parity
// ═══════════════════════════════════════════════════════════════════
Future<void> showStockLogSheet(BuildContext context,
    InventoryController controller, int itemId, String itemName) async {
  controller.fetchStockLogs(itemId);
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (ctx, scrollCtrl) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Obx(() {
          if (controller.isLoadingStockLogs.value) {
            return const Center(child: CircularProgressIndicator());
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.history_rounded,
                      color: AppColors.primary, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      controller.stockLogItemName.value.isEmpty
                          ? itemName
                          : controller.stockLogItemName.value,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFF),
                  border: Border.all(color: const Color(0xFFE5E9F5)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.inventory_2_outlined,
                        color: Color(0xFF16A34A), size: 18),
                    const SizedBox(width: 8),
                    const Text('Current Stock: ',
                        style: TextStyle(
                            fontSize: 12, color: AppColors.textSecondary)),
                    Text(
                      '${controller.stockLogCurrentQty.value} ${controller.stockLogUnit.value}',
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF16A34A)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: controller.stockLogs.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.inbox_rounded,
                                size: 48, color: AppColors.disable),
                            SizedBox(height: 8),
                            Text('No log entries yet.',
                                style: TextStyle(
                                    color: AppColors.textSecondary)),
                            Text(
                              'Use "Add Log" to record stock movements.',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        controller: scrollCtrl,
                        itemCount: controller.stockLogs.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 8),
                        itemBuilder: (_, index) {
                          final log = controller.stockLogs[index];
                          return _StockLogCard(log: log);
                        },
                      ),
              ),
            ],
          );
        }),
      ),
    ),
  );
}

class _StockLogCard extends StatelessWidget {
  final Map<String, dynamic> log;

  const _StockLogCard({required this.log});

  @override
  Widget build(BuildContext context) {
    final isAdd = log['action'] == 'add';
    final color = isAdd ? const Color(0xFF16A34A) : const Color(0xFFDC2626);
    final bg = isAdd ? const Color(0xFFF0FDF4) : const Color(0xFFFFF5F5);
    final border = isAdd ? const Color(0xFF86EFAC) : const Color(0xFFFCA5A5);
    final qty = log['quantity'];
    final unit = log['unit'] ?? '';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isAdd
                ? Icons.arrow_circle_down_outlined
                : Icons.arrow_circle_up_outlined,
            color: color,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        isAdd ? 'IN' : 'OUT',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                    Text(
                      '${log['log_date'] ?? ''}',
                      style: const TextStyle(
                          fontSize: 10, color: AppColors.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${isAdd ? '+' : '−'}$qty $unit',
                  style: TextStyle(
                      fontSize: 15, fontWeight: FontWeight.bold, color: color),
                ),
                const SizedBox(height: 2),
                Text(
                  '${log['qty_before']} → ${log['qty_after']} $unit',
                  style: const TextStyle(
                      fontSize: 11, color: AppColors.textSecondary),
                ),
                if ((log['notes'] ?? '').toString().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    '📝 ${log['notes']}',
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textSecondary),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// Item details sheet — website view_inventory_modal parity
// ═══════════════════════════════════════════════════════════════════
Future<void> showItemDetailsSheet(BuildContext context,
    InventoryController controller, InventoryItemModel item) async {
  final isWarehouse = item.isWarehouse;
  final statusLabel =
      isWarehouse ? item.stockStatus : (item.status.isEmpty ? 'Available' : item.status);

  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (ctx, scrollCtrl) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: ListView(
          controller: scrollCtrl,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: (isWarehouse ? const Color(0xFF3B82F6) : AppColors.primary)
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isWarehouse
                        ? Icons.inventory_2_outlined
                        : (item.isTools
                            ? Icons.handyman_outlined
                            : Icons.local_shipping_outlined),
                    color: isWarehouse ? const Color(0xFF3B82F6) : AppColors.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.itemName,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                      Text(item.category,
                          style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _statusColor(statusLabel).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: _statusColor(statusLabel).withValues(alpha: 0.4)),
                  ),
                  child: Text(
                    statusLabel,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _statusColor(statusLabel)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '📍 ${item.location}',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                if (isWarehouse) ...[
                  _infoCard('Depot Qty Balance', '${item.quantity} ${item.unit}'),
                  _infoCard(
                      'Safety Stock Limit', '${item.safetyStock} ${item.unit}'),
                  if ((double.tryParse(item.unitPrice) ?? 0) > 0)
                    _infoCard('Unit Price', item.unitPriceDisplay),
                  if (item.totalPrice > 0)
                    _infoCard('Total Stock Value',
                        item.totalPriceDisplay,
                        valueColor: const Color(0xFF6366F1)),
                ] else ...[
                  if (!item.isTools && (item.licensePlate ?? '').isNotEmpty)
                    _infoCard('Number Plate', item.licensePlate!),
                  if (item.fuelType != null && item.fuelType!.isNotEmpty)
                    _infoCard('Fuel Type', item.fuelType!),
                  if (item.purchaseDate != null &&
                      item.purchaseDate!.isNotEmpty)
                    _infoCard('Date of Purchase', item.purchaseDate!),
                  if (item.lastServiceDate != null &&
                      item.lastServiceDate!.isNotEmpty)
                    _infoCard('Last Service Date', item.lastServiceDate!),
                  if (item.nextServiceDate != null &&
                      item.nextServiceDate!.isNotEmpty)
                    _infoCard('Next Service Date', item.nextServiceDate!),
                  if ((double.tryParse(item.unitPrice) ?? 0) > 0)
                    _infoCard(
                        item.isTools
                            ? 'Tool Price'
                            : (item.isMachinery ? 'Machine Price' : 'Unit Price'),
                        item.unitPriceDisplay),
                  if (item.insuranceExpiry != null &&
                      item.insuranceExpiry!.isNotEmpty)
                    _infoCard('Insurance Expiry', item.insuranceExpiry!),
                  if (item.rcExpiry != null && item.rcExpiry!.isNotEmpty)
                    _infoCard('RC Expiry', item.rcExpiry!),
                  if (item.pollutionExpiry != null &&
                      item.pollutionExpiry!.isNotEmpty)
                    _infoCard('Pollution Expiry', item.pollutionExpiry!),
                  if (item.rentalAvailable)
                    _infoCard(
                        'Rental',
                        'ON — ₹${item.rentalPrice ?? '0'} (${item.rentalUnit ?? 'Per Day'})'),
                  if (item.description != null &&
                      item.description!.isNotEmpty)
                    _infoCard('Description', item.description!),
                ],
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    ),
  );
}

Color _statusColor(String status) {
  switch (status) {
    case 'In Stock':
    case 'Operational':
    case 'Available':
      return const Color(0xFF10B981);
    case 'Low Stock':
    case 'Booked':
    case 'Rented':
      return const Color(0xFFF59E0B);
    case 'Out of Stock':
    case 'Maintenance':
    case 'Needs Repair':
      return const Color(0xFFDC2626);
    default:
      return AppColors.textSecondary;
  }
}

Widget _infoCard(String label, String value, {Color? valueColor}) {
  final display =
      (value.isEmpty || value == '0' || value == 'None') ? '—' : value;
  return Container(
    width: 160,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFFFAFAFA),
      border: Border.all(color: AppColors.border),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
              fontSize: 9,
              letterSpacing: 0.4,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary),
        ),
        const SizedBox(height: 4),
        Text(
          display,
          style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: valueColor ?? AppColors.textPrimary),
        ),
      ],
    ),
  );
}

// ═══════════════════════════════════════════════════════════════════
// Delete confirmation — website delete-inventory confirm parity
// ═══════════════════════════════════════════════════════════════════
Future<void> showDeleteItemDialog(BuildContext context,
    InventoryController controller, InventoryItemModel item) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Row(
        children: [
          Icon(Icons.delete_outline, color: AppColors.error),
          SizedBox(width: 8),
          Text('Confirm Delete', style: TextStyle(fontSize: 16)),
        ],
      ),
      content: Text(
        "Delete '${item.itemName}'? This action cannot be undone.",
        style: const TextStyle(fontSize: 13),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Delete', style: TextStyle(color: Colors.white)),
        ),
      ],
    ),
  );
  if (confirmed != true) return;
  final error = await controller.deleteInventoryItem(item.id);
  _toast(error ?? 'Item deleted successfully!');
}

void _toast(String message) {
  Get.snackbar(
    '',
    '',
    snackPosition: SnackPosition.BOTTOM,
    messageText: Text(
      message,
      style: const TextStyle(color: Colors.white, fontSize: 12),
    ),
    backgroundColor: AppColors.textPrimary,
    duration: const Duration(seconds: 2),
    margin: const EdgeInsets.all(12),
  );
}
