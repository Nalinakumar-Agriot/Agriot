import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/app_colors.dart';
import '../../../../../core/app_style.dart';
import '../../../../routes/app_routes.dart';
import '../../../../widgets/empty_state_card.dart';
import '../../controller/inventory_controller.dart';
import '../../model/inventory_model.dart';
import 'inventory_bottom_sheets.dart';

class VehiclesToolsTab extends GetView<InventoryController> {
  const VehiclesToolsTab({super.key});

  static const _statusChoices = ['Available', 'Booked', 'Maintenance'];
  static const _rentalUnits = [
    'Per Day',
    'Per Hour',
    'Per Week',
    'Per Month',
    'Per Acre',
  ];

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [_buildVehiclesList(context)],
  );

  Future<Map<String, String>?> _showRentalConfigSheet(
    BuildContext context,
    InventoryItemModel item,
  ) {
    final formKey = GlobalKey<FormState>();
    var rentalPrice = item.rentalPrice ?? '';
    var selectedUnit = _rentalUnits.contains(item.rentalUnit)
        ? item.rentalUnit!
        : _rentalUnits.first;

    return showModalBottomSheet<Map<String, String>>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: SafeArea(
              top: false,
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.handshake_outlined,
                            color: Color(0xFF16A34A),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'List ${item.itemName} for Rental',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1F2937),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Enter a rental rate and billing frequency to turn rental on.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        initialValue: rentalPrice,
                        autofocus: true,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Rental Rate (₹)',
                          prefixText: '₹ ',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        validator: (value) {
                          final price = double.tryParse(value?.trim() ?? '');
                          if (price == null || price <= 0) {
                            return 'Enter a rental rate greater than 0';
                          }
                          return null;
                        },
                        onSaved: (value) => rentalPrice = value?.trim() ?? '',
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        initialValue: selectedUnit,
                        decoration: InputDecoration(
                          labelText: 'Rental Billing Basis / Frequency',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        items: _rentalUnits
                            .map(
                              (unit) => DropdownMenuItem(
                                value: unit,
                                child: Text(unit),
                              ),
                            )
                            .toList(),
                        onChanged: (unit) {
                          if (unit != null) {
                            setSheetState(() => selectedUnit = unit);
                          }
                        },
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(sheetContext),
                              child: const Text('Cancel'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                if (!formKey.currentState!.validate()) return;
                                formKey.currentState!.save();
                                Navigator.pop(sheetContext, {
                                  'price': rentalPrice,
                                  'unit': selectedUnit,
                                });
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF16A34A),
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Turn Rental On'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVehiclesList(BuildContext context) => Obx(() {
    if (controller.isLoading.value) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: CircularProgressIndicator(),
        ),
      );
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

    final items = controller.vehicleItems;
    if (items.isEmpty) {
      final filtered = controller.searchQuery.value.isNotEmpty;
      return EmptyStateCard(
        icon: filtered
            ? Icons.filter_alt_off_outlined
            : Icons.precision_manufacturing_rounded,
        screenName: filtered
            ? 'No vehicles or tools match your search'
            : 'No fleet or vehicles yet',
        desctiption: filtered
            ? 'Try adjusting or clearing your search.'
            : 'No fleet or vehicles registered yet. Add your first machinery, vehicle or tool record.',
        actionName: filtered ? 'Clear Search' : 'Add Record',
        onPressed: filtered
            ? controller.clearSearch
            : () => Get.toNamed(Routes.addStockRecord),
      );
    }

    return Column(
      children: [
        ...items.map((item) => _buildVehicleCard(context, item)),
        if (controller.vhLoadingMore.value)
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

  // ── Machinery / Tools row card — website table row parity ────────
  Widget _buildVehicleCard(
    BuildContext context,
    InventoryItemModel item,
  ) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(10),
    decoration: AppStyle.decoration,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: item.category.toLowerCase().contains('tool')
                    ? const Color(0xFFF59E0B)
                    : const Color(0xFF3B82F6).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                item.category.toLowerCase().contains('tool')
                    ? Icons.handyman_outlined
                    : Icons.local_shipping_outlined,
                color: item.category.toLowerCase().contains('tool')
                    ? const Color(0xFFF59E0B)
                    : const Color(0xFF3B82F6),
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
                    'Storage Bay: ${item.location}',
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
            const SizedBox(width: 6),
            _buildStatusButton(context, item),
          ],
        ),

        // ── Category + License plate ──
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(50),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.primary.withAlpha(150)),
              ),
              child: Text(
                item.category,
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Row(
                children: [
                  const SizedBox(width: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: item.rentalAvailable
                          ? const Color(0xFFDCFCE7)
                          : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: item.rentalAvailable
                            ? const Color(0xFFA7F3D0)
                            : const Color(0xFFE2E8F0),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          item.rentalAvailable
                              ? Icons.check_circle_rounded
                              : Icons.cancel_rounded,
                          size: 11,
                          color: item.rentalAvailable
                              ? const Color(0xFF059669)
                              : const Color(0xFF64748B),
                        ),
                        const SizedBox(width: 3),
                        Text(
                          item.rentalAvailable ? 'Rental ON' : 'Rental OFF',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            color: item.rentalAvailable
                                ? const Color(0xFF059669)
                                : const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 4),
                  Transform.scale(
                    scale: 0.75,
                    child: Switch.adaptive(
                      padding: EdgeInsets.zero,
                      value: item.rentalAvailable,
                      activeThumbColor: const Color(0xFF10B981),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      onChanged: (value) async {
                        Map<String, String>? rentalConfig;
                        if (value) {
                          rentalConfig = await _showRentalConfigSheet(
                            context,
                            item,
                          );
                          if (rentalConfig == null || !context.mounted) return;
                        }

                        final message = await controller.toggleRental(
                          item.id,
                          value,
                          rentalPrice: rentalConfig?['price'],
                          rentalUnit: rentalConfig?['unit'],
                        );

                        if (context.mounted) {
                          _toast(context, message ?? '');
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 3),

        // ── Last inspected service + Qty ──
        Row(
          children: [
            const Icon(
              Icons.calendar_today_outlined,
              size: 11,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                (item.lastServiceDate ?? '').isEmpty
                    ? 'No schedules logged'
                    : item.lastServiceDate!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'Qty: ',
              style: TextStyle(fontSize: 10, color: AppColors.textSecondary),
            ),
            Text(
              '${item.quantity}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),

        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Divider(
            color: AppColors.disable.withValues(alpha: 0.2),
            height: 1,
          ),
        ),

        // ── Actions: view / edit / delete / stock log ──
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

  // ── Operational status pill (tap → Available / Booked / Maintenance) ──
  Widget _buildStatusButton(BuildContext context, InventoryItemModel item) {
    final status = (item.status.isEmpty) ? 'Available' : item.status;
    late final Color bg;
    late final Color fg;
    switch (status) {
      case 'Available':
      case 'Operational':
        bg = const Color(0xFFECFDF5);
        fg = const Color(0xFF059669);
        break;
      case 'Booked':
      case 'Rented':
        bg = const Color(0xFFFFFBEA);
        fg = const Color(0xFFD97706);
        break;
      case 'Maintenance':
      case 'Needs Repair':
        bg = const Color(0xFFFEF2F2);
        fg = const Color(0xFFDC2626);
        break;
      default:
        bg = const Color(0xFFF8FAFC);
        fg = const Color(0xFF475569);
    }

    return InkWell(
      onTap: () => _showStatusSheet(context, item),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: bg,
          border: Border.all(color: fg.withValues(alpha: 0.35)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
            Text(
              status,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
            const SizedBox(width: 2),
            Icon(Icons.arrow_drop_down, size: 16, color: fg),
          ],
        ),
      ),
    );
  }

  void _showStatusSheet(BuildContext context, InventoryItemModel item) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(
                'Operational Status',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ),
            ..._statusChoices.map((choice) {
              final selected = choice == item.status;
              return ListTile(
                dense: true,
                leading: Icon(
                  choice == 'Available'
                      ? Icons.check_circle_rounded
                      : choice == 'Booked'
                      ? Icons.event_busy_rounded
                      : Icons.build_circle_rounded,
                  size: 18,
                  color: choice == 'Available'
                      ? const Color(0xFF059669)
                      : choice == 'Booked'
                      ? const Color(0xFFD97706)
                      : const Color(0xFFDC2626),
                ),
                title: Text(
                  choice,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                trailing: selected
                    ? const Icon(
                        Icons.check_rounded,
                        size: 18,
                        color: AppColors.primary,
                      )
                    : null,
                onTap: () async {
                  Navigator.pop(ctx);
                  final message = await controller.updateToolStatus(
                    item.id,
                    choice,
                  );
                  if (context.mounted) _toast(context, message ?? '');
                },
              );
            }),
            const SizedBox(height: 8),
          ],
        ),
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

  void _toast(BuildContext context, String message) {
    if (message.isEmpty) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontSize: 12)),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
