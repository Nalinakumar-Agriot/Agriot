import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/app_colors.dart';
import '../../../../widgets/custom_app_bar.dart';
import '../../../../routes/app_routes.dart';
import '../../controller/inventory_controller.dart';
import '../widgets/inventory_tab_bar.dart';
import '../widgets/warehouse_stock_tab.dart';
import '../widgets/vehicles_tools_tab.dart';
import '../widgets/harvest_stock_tab.dart';
import '../widgets/inventory_bottom_sheets.dart';

class InventoryView extends GetView<InventoryController> {
  const InventoryView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: const CustomAppBar(titleText: 'Inventory', showBackButton: true),
    body: Column(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 0),
          child: InventoryTabBar(),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _buildSearchField(),
        ),
        const SizedBox(height: 6),
        Expanded(child: _buildListArea()),
      ],
    ),
    floatingActionButton: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Obx(
          () => controller.errorMessage.value.isNotEmpty
              ? FloatingActionButton.extended(
                  heroTag: 'add-stock-log',
                  onPressed: () => showAddLogSheet(context, controller),
                  backgroundColor: const Color(0xff16a34a),
                  foregroundColor: Colors.white,
                  icon: const Icon(Icons.playlist_add_check_rounded),
                  label: const Text(
                    'Add Stock Log',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        const SizedBox(height: 10),
        FloatingActionButton(
          heroTag: 'add-stock-record',
          onPressed: () {
            Get.toNamed(Routes.addStockRecord);
          },
          backgroundColor: AppColors.primary,
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ],
    ),
  );

  Widget _buildListArea() => RefreshIndicator(
    color: AppColors.primary,
    onRefresh: controller.refreshInventory,
    child: NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        // Lazy loading: fetch the next page near the bottom.
        if (notification.metrics.axis == Axis.vertical) {
          final metrics = notification.metrics;
          if (metrics.pixels >= metrics.maxScrollExtent - 400) {
            controller.loadMoreSelected();
          }
        }
        return false;
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Obx(
          () => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (controller.selectedTab.value == 0) ...[
                const WarehouseStockTab(),
              ] else if (controller.selectedTab.value == 1) ...[
                const VehiclesToolsTab(),
              ] else ...[
                const HarvestStockTab(),
              ],
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    ),
  );

  // ── Search (website collapsible search, always visible here) ─────
  Widget _buildSearchField() => Obx(
    () => Container(
      height: 46,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
      ),
      child: TextField(
        controller: controller.searchController,
        onChanged: controller.onSearchChanged,
        decoration: InputDecoration(
          hintText: switch (controller.selectedTab.value) {
            0 => 'Search Stock item name, silo description...',
            1 => 'Search registered vehicles, license plate or tools...',
            _ => 'Search crop, farm land...',
          },
          hintStyle: const TextStyle(color: Color(0xFFA0AAB4), fontSize: 11),
          prefixIcon: const Icon(
            Icons.search,
            color: Color(0xFFA0AAB4),
            size: 16,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 14,
          ),
        ),
        style: const TextStyle(fontSize: 11),
      ),
    ),
  );
}
