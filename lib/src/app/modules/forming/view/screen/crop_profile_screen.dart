import 'dart:math';

import 'package:argiot/src/app/modules/forming/model/consumption_model.dart';
import 'package:argiot/src/app/modules/forming/model/crew_task_model.dart';
import 'package:argiot/src/app/modules/forming/model/crop_split_model.dart';
import 'package:argiot/src/app/modules/forming/model/transaction_model.dart';
import 'package:argiot/src/app/modules/forming/model/customer_model.dart';
import 'package:argiot/src/core/quick_add_utils.dart';
import 'package:argiot/src/app/widgets/custom_app_bar.dart';
import 'package:argiot/src/app/widgets/searchable_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../../../../core/app_colors.dart';
import '../../../../../core/app_style.dart';
import '../../../../controller/module_enum.dart';
import '../../../../controller/module_management_controller.dart';
import '../../../../routes/app_routes.dart';
import '../../../../service/utils/utils.dart';
import '../../../../widgets/page_loading.dart';
import '../../../../widgets/safe_google_map.dart';
import '../../../task_management/model/task_model.dart';
import '../../../task_management/view/widgets/task_card.dart';
import '../../controller/crop_profile_controller.dart';

class CropProfileScreen extends GetView<CropProfileController> {
  const CropProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: const CustomAppBar(titleText: 'Crop Details', showBackButton: true),
    body: Obx(() {
      if (controller.isLoading.value) {
        return const PageLoading();
      }
      if (controller.error.value.isNotEmpty &&
          controller.cropSplit.value == null) {
        return _buildError();
      }
      return _buildBody();
    }),
  );

  // ═══════════════════════════════════════════════════════════════════
  // ERROR STATE
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildError() => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.danger.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.error_outline_rounded,
              size: 36,
              color: AppColors.danger,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Unable to load crop profile',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            controller.error.value,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => controller.loadData(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text(
              'Retry',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    ),
  );

  // ═══════════════════════════════════════════════════════════════════
  // BODY
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildBody() {
    final split = controller.cropSplit.value;
    if (split == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.eco_outlined,
              size: 56,
              color: AppColors.textSecondary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 12),
            const Text(
              'Crop segment not found',
              style: TextStyle(fontSize: 15, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: Get.back,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Go Back'),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        _buildHeader(split),
        _buildTabBar(),
        Expanded(child: _buildTabContent(split)),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // HEADER
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildHeader(CropSplitModel split) {
    final isReadOnly = split.stage.toLowerCase() == 'inactive';
    final farm = controller.farmData;
    final farmInactive =
        farm['is_inactive'] == true ||
        farm['health_indicator']?.toString().toLowerCase() == 'inactive';
    final farmName =
        farm['name'] as String? ?? 'Farm #${controller.farmId.value}';
    final location = farm['locations'] as String? ?? '';

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.highlight, AppColors.highlight],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row: back + title + actions
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // IconButton(
                  //   onPressed: Get.back,
                  //   icon: const Icon(
                  //     Icons.arrow_back_ios_new_rounded,
                  //     color: Colors.white,
                  //   ),
                  //   tooltip: 'Back',
                  //   splashRadius: 22,
                  // ),
                  Container(
                    height: 38,
                    width: 4,
                    margin: const EdgeInsets.only(right: 10, left: 10),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              capitalizeFirstLetter(split.cropName),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(width: 6),
                            if (split.cropVariety != null &&
                                split.cropVariety!.isNotEmpty) ...[
                              _buildPill(split.cropVariety!, AppColors.white),
                              const SizedBox(width: 6),
                            ] else if (split.cropCategory != null &&
                                split.cropCategory!.isNotEmpty) ...[
                              _buildPill(split.cropCategory!, AppColors.white),
                              const SizedBox(width: 6),
                            ],
                          ],
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            _buildPill(
                              '${split.acreage} Ac',
                              AppColors.primary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${split.growthDuration}d cycle',
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        InkWell(
                          // onTap: () {
                          //   if (lat != null && lng != null) {
                          //     controller.viewOnMap(lat, lng);
                          //   }
                          // },
                          child: Row(
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                size: 13,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  location.isNotEmpty
                                      ? '$farmName · $location'
                                      : farmName,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.white,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Obx(() {
                    final active =
                        split.stage.trim().toLowerCase() != 'inactive';
                    final locked = !active && !split.canReactivate;
                    final busy = controller.isTogglingStatus.value;
                    return InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: busy || (locked && !active)
                          ? null
                          : controller.toggleCropStatus,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color:
                              (active
                                      ? AppColors.success
                                      : AppColors.textSecondary)
                                  .withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color:
                                (active
                                        ? AppColors.success
                                        : AppColors.textSecondary)
                                    .withValues(alpha: 0.35),
                          ),
                        ),
                        child: busy
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    active
                                        ? Icons.toggle_on_outlined
                                        : Icons.toggle_off_outlined,
                                    size: 17,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    locked && !active
                                        ? 'Locked'
                                        : (active ? 'Active' : 'Inactive'),
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    );
                  }),
                  const SizedBox(width: 6),
                  if (!isReadOnly)
                    if ((split.canDelete || isReadOnly) && !farmInactive)
                      InkWell(
                        borderRadius: BorderRadius.circular(6),
                        onTap: () {
                          Get.toNamed(
                            Routes.createCropSplit,
                            arguments: {
                              'farmId': controller.farmId.value,
                              'cropSplitId': controller.cropSplitId.value,
                            },
                          )?.then((_) {});
                        },
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(
                            Icons.edit_outlined,
                            size: 15,
                            color: Color(0xFF475569),
                          ),
                        ),
                      ),

                  if (!isReadOnly) const SizedBox(width: 6),
                  // _buildStageBadge(split.stage), const SizedBox(width: 8),
                  if (!isReadOnly)
                    _buildHeaderAction(
                      Icons.delete_outline_rounded,
                      'Delete',
                      () => _showDeleteCropDialog(split),
                    ),
                ],
              ),

              // // Location & Quick Actions row
              // Padding(
              //   padding: const EdgeInsets.only(left: 8, top: 6),
              //   child: Row(
              //     children: [
              //       GestureDetector(
              //         onTap: () {
              //           if (lat != null && lng != null) {
              //             controller.viewOnMap(lat, lng);
              //           }
              //         },
              //         child: Row(
              //           children: [
              //             const Icon(
              //               Icons.location_on_outlined,
              //               size: 13,
              //               color: Colors.white54,
              //             ),
              //             const SizedBox(width: 4),
              //             Text(
              //               location.isNotEmpty
              //                   ? '$farmName · $location'
              //                   : farmName,
              //               style: const TextStyle(
              //                 fontSize: 11,
              //                 color: Colors.white54,
              //               ),
              //               overflow: TextOverflow.ellipsis,
              //             ),
              //           ],
              //         ),
              //       ),
              //       const Spacer(),
              //       // Quick actions
              //       // _buildHeaderAction(Icons.refresh_rounded, 'Refresh', controller.refreshData),
              //       // const SizedBox(width: 6),
              //       // _buildHeaderAction(Icons.tune_rounded, 'Change Stage', () =>_showStageSelectorDialog(split) ),
              //       // const SizedBox(width: 6),
              //       _buildHeaderAction(
              //         Icons.delete_outline_rounded,
              //         'Delete',
              //         () => _showDeleteCropDialog(split),
              //       ),
              //     ],
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPill(String text, Color clr) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(
      color: clr.withAlpha(50),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      text,
      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: clr),
    ),
  );

  Widget _buildHeaderAction(
    IconData icon,
    String tooltip,
    VoidCallback onTap, {
    Color color = AppColors.danger,
  }) => Material(
    color: color.withValues(alpha: 0.1),
    borderRadius: BorderRadius.circular(8),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Icon(icon, size: 16, color: color),
      ),
    ),
  );
  // ═══════════════════════════════════════════════════════════════════
  // TAB BAR
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildTabBar() => Container(
    color: AppColors.highlight,
    padding: const EdgeInsets.only(bottom: 2),
    child: Row(
      children: [
        InkWell(
          onTap: () => controller.scrollTabBar(false),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            constraints: const BoxConstraints(),

            child: const Icon(Icons.chevron_left, color: Colors.white70),
          ),
        ),

        Expanded(
          child: Obx(() {
            final tabs = [
              const _TabInfo(Icons.eco_outlined, 'Crop Details', 0),
              _TabInfo(
                Icons.checklist_rounded,
                'Tasks',
                controller.taskTotalCount,
              ),
              _TabInfo(
                Icons.inventory_2_outlined,
                'Consumption',
                controller.consumptions.value.results.length,
              ),
              _TabInfo(
                Icons.receipt_long_outlined,
                'Expenses',
                controller.transactions.value.results.length,
              ),
              _TabInfo(
                Icons.shopping_bag_outlined,
                'Sell & Crop Complete',
                controller.cropSplit.value?.harvestBatches.length ?? 0,
              ),
              _TabInfo(
                Icons.history_rounded,
                'History',
                controller.soldSplits.value.results.length,
              ),
            ];
            final visibleTabs = tabs.asMap().entries.where((entry) {
              final moduleController = Get.find<ModuleManagementController>();
              return moduleController.canAccess(_moduleForTab(entry.key)) &&
                  controller.isDrawerTabVisible(entry.key);
              // return true;
            });

            return SingleChildScrollView(
              controller: controller.tabScrollController,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Row(
                children: visibleTabs.map((entry) {
                  final isActive = controller.selectedTab.value == entry.key;
                  return _buildTabChip(entry.value, entry.key, isActive);
                }).toList(),
              ),
            );
          }),
        ),
        InkWell(
          onTap: () => controller.scrollTabBar(true),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            constraints: const BoxConstraints(),

            child: const Icon(Icons.chevron_right, color: Colors.white70),
          ),
        ),
        Obx(
          () => PopupMenuButton<String>(
            tooltip: 'Choose visible tabs',
            enabled: !controller.isSavingDrawerTabs.value,
            icon: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
              ),
              child: const Icon(
                Icons.widgets_outlined,
                color: Colors.white,
                size: 18,
              ),
            ),
            onSelected: controller.toggleDrawerTab,
            itemBuilder: (context) => [
              CheckedPopupMenuItem<String>(
                value: 'crop_tasks',
                checked: controller.visibleDrawerTabs.contains('crop_tasks'),
                child: const Text('Tasks'),
              ),
              CheckedPopupMenuItem<String>(
                value: 'crop_consumption',
                checked: controller.visibleDrawerTabs.contains(
                  'crop_consumption',
                ),
                child: const Text('Consumption'),
              ),
              CheckedPopupMenuItem<String>(
                value: 'crop_expenses',
                checked: controller.visibleDrawerTabs.contains('crop_expenses'),
                child: const Text('Expenses'),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  AppModule _moduleForTab(int index) => switch (index) {
    0 => AppModule.farms,
    1 => AppModule.task,
    2 => AppModule.inventory,
    3 => AppModule.expenses,
    4 => AppModule.sales,
    5 => AppModule.farms,
    _ => AppModule.farms,
  };

  Widget _buildTabChip(_TabInfo tab, int index, bool isActive) =>
      GestureDetector(
        onTap: () => controller.selectedTab.value = index,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.only(right: 6),
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 14),
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.primary
                : Colors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(10),
            border: isActive
                ? null
                : Border.all(color: Colors.white.withValues(alpha: 0.2)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                tab.icon,
                size: 15,
                color: isActive ? Colors.white : Colors.white,
              ),
              const SizedBox(width: 6),
              Text(
                tab.label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isActive ? Colors.white : Colors.white,
                ),
              ),
              // if (tab.count > 0) ...[
              //   const SizedBox(width: 5),
              //   Container(
              //     padding: const EdgeInsets.symmetric(
              //       horizontal: 5,
              //       vertical: 1,
              //     ),
              //     decoration: BoxDecoration(
              //       color: isActive
              //           ? Colors.white.withValues(alpha: 0.2)
              //           : Colors.white.withValues(alpha: 0.1),
              //       borderRadius: BorderRadius.circular(6),
              //     ),
              //     child: Text(
              //       '${tab.count}',
              //       style: TextStyle(
              //         fontSize: 9,
              //         fontWeight: FontWeight.bold,
              //         color: isActive ? Colors.white : Colors.white,
              //       ),
              //     ),
              //   ),
              // ],
            ],
          ),
        ),
      );

  // ═══════════════════════════════════════════════════════════════════
  // TAB ROUTER
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildTabContent(CropSplitModel split) => Obx(() {
    final moduleController = Get.find<ModuleManagementController>();
    if (!moduleController.canAccess(
      _moduleForTab(controller.selectedTab.value),
    )) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'You do not have access to this module.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );
    }

    switch (controller.selectedTab.value) {
      case 1:
        return _buildTasksTab(split);
      case 2:
        return _buildConsumptionTab(split);
      case 3:
        return _buildExpensesTab(split);
      case 4:
        return _buildSalesTab(split);
      case 5:
        return _buildHistoryTab(split);
      case 0:
      default:
        return _buildGrowthTab(split);
    }
  });

  // ═══════════════════════════════════════════════════════════════════
  // TAB 0 · GROWTH & HARVEST
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildGrowthTab(CropSplitModel split) {
    final isReadOnly = split.stage.toLowerCase() == 'inactive';
    final isYieldStage = split.stage.toLowerCase() == 'yield';
    final isMultipleHarvest =
        (split.harvestType?.toLowerCase() == 'multiple harvest' ||
        split.harvestType?.toLowerCase() == 'multiple');

    return RefreshIndicator(
      onRefresh: controller.refreshData,
      color: AppColors.primary,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Unified Growth Progression & Cultivation Details Card ──
          _buildGrowthAndCultivationCard(split),
          const SizedBox(height: 14),

          // ── Location map preview (crop boundary) ──
          _buildLocationPreviewCard(split),
          const SizedBox(height: 14),

          // ── Multi-Harvest Banner (If applicable) ──
          if (isMultipleHarvest) ...[
            Builder(
              builder: (context) {
                final batches = split.harvestBatches;
                final lastRecordedFlushNo = batches.isNotEmpty
                    ? batches
                          .map((b) => b.flushNo)
                          .reduce((a, b) => a > b ? a : b)
                    : 1;
                final stageLower = split.stage.toLowerCase();
                final inferredCurrentFlushNo =
                    isMultipleHarvest &&
                        stageLower == 'yield' &&
                        batches.isNotEmpty
                    ? lastRecordedFlushNo + 1
                    : lastRecordedFlushNo;
                final storedCurrentFlushNo = split.currentFlush ?? 1;
                final currentFlushNo =
                    storedCurrentFlushNo > inferredCurrentFlushNo
                    ? storedCurrentFlushNo
                    : inferredCurrentFlushNo;
                final isFinalized =
                    stageLower == 'harvested' ||
                    stageLower == 'sold' ||
                    stageLower == 'completed';
                final isCompleted =
                    stageLower == 'completed' ||
                    split.cropNotes?.contains('[ALL_FLUSHES_COMPLETED]') ==
                        true;
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? const Color(0xFFF3F4F6)
                        : const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isCompleted
                          ? AppColors.border
                          : AppColors.green.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isCompleted
                                  ? AppColors.textSecondary.withValues(
                                      alpha: 0.15,
                                    )
                                  : AppColors.green.withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isCompleted
                                  ? Icons.check_circle_outline
                                  : Icons.repeat_rounded,
                              size: 18,
                              color: isCompleted
                                  ? AppColors.textSecondary
                                  : AppColors.green,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: const Text(
                                        'Multiple Harvest',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),

                                    // Container(
                                    //   padding: const EdgeInsets.symmetric(
                                    //     horizontal: 8,
                                    //     vertical: 2,
                                    //   ),
                                    //   decoration: BoxDecoration(
                                    //     color: badgeColor.withValues(
                                    //       alpha: 0.1,
                                    //     ),
                                    //     borderRadius: BorderRadius.circular(6),
                                    //     border: Border.all(
                                    //       color: badgeColor.withValues(
                                    //         alpha: 0.3,
                                    //       ),
                                    //     ),
                                    //   ),
                                    //   child: Text(
                                    //     badgeText,
                                    //     style: TextStyle(
                                    //       fontSize: 10,
                                    //       fontWeight: FontWeight.bold,
                                    //       color: badgeColor,
                                    //     ),
                                    //   ),
                                    // ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  isCompleted
                                      ? 'Multiple harvest crop cycle completed.'
                                      : isFinalized
                                      ? 'Flush #$currentFlushNo finalized. Ready to start flush #${currentFlushNo + 1}.'
                                      : 'Current harvest flush: #$currentFlushNo. Record output batches for this flush.',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (isFinalized && !isCompleted && !isReadOnly) ...[
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: controller.isSelling.value
                                ? null
                                : () =>
                                      _showStartNextFlushDialog(context, split),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: AppColors.textSecondary
                                  .withValues(alpha: 0.15),
                              disabledForegroundColor: AppColors.textSecondary,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            icon: controller.isSelling.value
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.replay_rounded, size: 16),
                            label: Text(
                              controller.isSelling.value
                                  ? 'Starting...'
                                  : 'Start Next Flush (#${currentFlushNo + 1})',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 14),
          ],

          // ── Harvesting & Bulk Trade Terminal (Prominent in Yield Stage) ──
          if (isYieldStage && !isReadOnly) ...[
            _HarvestTerminalWidget(
              expectedYield: double.tryParse(split.expectedYield ?? '') ?? 0.0,
              unit: split.expectedYieldUnit ?? 'MT',
              pricePerMt: double.tryParse(split.pricePerMt ?? '') ?? 0.0,
              existingBatches: split.harvestBatches
                  .map(
                    (b) => {
                      'flush_no': b.flushNo,
                      'yield': b.yieldAmount,
                      'price': b.price,
                      'saleValue': b.saleValue,
                      'quality': b.quality,
                      'unit': b.unit,
                      'priceUnit': b.priceUnit,
                      'status': b.status,
                    },
                  )
                  .toList(),
              onFinalize: (yieldTons, price, quality, batches) {
                controller.finalizeHarvest(
                  yieldTons: yieldTons,
                  pricePerMt: price,
                  quality: quality,
                  batches: batches,
                );
              },
            ),
            const SizedBox(height: 16),
          ],

          // Notes if present
          if (split.cropNotes != null && split.cropNotes!.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'FIELD NOTES',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    split.cropNotes!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          const SizedBox(height: 60),
        ],
      ),
    );
  }

  // ── Small map preview of the crop location (mirrors the create-screen
  //    boundary preview) ──
  Widget _buildLocationPreviewCard(CropSplitModel split) {
    final cropPoints = _parseGeoPoints(split.geoMarks);
    final hasCenter = double.tryParse(split.cropLatitude ?? '') != null;
    final hasFarm = controller.farmBoundaryMarks.isNotEmpty;
    final hasLocation = cropPoints.isNotEmpty || hasCenter || hasFarm;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.map_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),

              Expanded(
                child: Text(
                  hasLocation
                      ? 'Crop location marked'
                      : 'No crop location marked',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),

              if (hasLocation)
                InkWell(
                  onTap: () {
                    if (!hasLocation) return;
                    // Dispose the preview map now so only one map platform
                    // view is alive when LandMapView creates its own map.
                    SafeGoogleMap.quiesceAll();
                    Get.toNamed(
                      Routes.landMapView,
                      arguments: {'landId': split.farm, 'cropId': split.id},
                    );
                  },
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      "View on Map",
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (hasLocation) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                height: 140,
                width: double.infinity,
                child: _buildLocationPreviewMap(split),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLocationPreviewMap(CropSplitModel split) {
    final cropPoints = _parseGeoPoints(split.geoMarks);
    final farmPoints = _parseGeoPoints(controller.farmBoundaryMarks.toList());
    final cameraPoints = farmPoints.isNotEmpty ? farmPoints : cropPoints;
    final cropLat = double.tryParse(split.cropLatitude ?? '');
    final cropLng = double.tryParse(split.cropLongitude ?? '');
    final center = (cropLat != null && cropLng != null)
        ? LatLng(cropLat, cropLng)
        : null;
    if (cameraPoints.isEmpty && center == null) {
      return Container(
        color: const Color(0xFFF1F5F9),
        alignment: Alignment.center,
        child: const Text(
          'No location marked for this crop',
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      );
    }
    final target = cameraPoints.isNotEmpty ? cameraPoints.first : center!;
    return SafeGoogleMap(
      mapBuilder: (context, mapKey) => GoogleMap(
        key: mapKey,
        mapType: MapType.satellite,
        initialCameraPosition: CameraPosition(target: target, zoom: 16),
        polygons: {
          if (farmPoints.length > 2)
            Polygon(
              polygonId: const PolygonId('farm_boundary'),
              points: farmPoints,
              fillColor: Colors.green.withValues(alpha: 0.10),
              strokeColor: Colors.green,
              strokeWidth: 2,
              geodesic: true,
            ),
          if (cropPoints.length > 2)
            Polygon(
              polygonId: const PolygonId('crop_boundary'),
              points: cropPoints,
              fillColor: AppColors.primary.withValues(alpha: 0.18),
              strokeColor: AppColors.primary,
              strokeWidth: 3,
              geodesic: true,
            ),
        },
        markers: {
          if (cropPoints.isNotEmpty)
            Marker(
              markerId: const MarkerId('crop_start'),
              position: cropPoints.first,
            )
          else if (center != null)
            Marker(markerId: const MarkerId('crop_center'), position: center),
        },
        onMapCreated: (mapController) {
          if (cameraPoints.length < 2) return;
          final lats = cameraPoints.map((p) => p.latitude).toList();
          final lngs = cameraPoints.map((p) => p.longitude).toList();
          final southwest = LatLng(lats.reduce(min), lngs.reduce(min));
          final northeast = LatLng(lats.reduce(max), lngs.reduce(max));
          mapController.animateCamera(
            CameraUpdate.newLatLngBounds(
              LatLngBounds(southwest: southwest, northeast: northeast),
              40,
            ),
          );
        },

        myLocationEnabled: false,
        myLocationButtonEnabled: false,
        zoomControlsEnabled: false,
        rotateGesturesEnabled: false,
        tiltGesturesEnabled: false,
        scrollGesturesEnabled: false,
      ),
    );
  }

  List<LatLng> _parseGeoPoints(dynamic raw) {
    if (raw is! List) return [];
    final points = <LatLng>[];
    for (final item in raw) {
      try {
        if (item is List && item.length >= 2) {
          points.add(
            LatLng((item[0] as num).toDouble(), (item[1] as num).toDouble()),
          );
        } else if (item is Map) {
          final lat = item['lat'] ?? item['latitude'];
          final lng = item['lng'] ?? item['longitude'];
          if (lat is num && lng is num) {
            points.add(LatLng(lat.toDouble(), lng.toDouble()));
          }
        }
      } catch (_) {}
    }
    return points;
  }

  Widget _buildGrowthAndCultivationCard(CropSplitModel split) {
    final isReadOnly = split.stage.toLowerCase() == 'inactive';
    final progress = _stageProgress(split.stage);
    final isYieldStage = split.stage.toLowerCase() == 'yield';
    final isMultipleHarvest =
        (split.harvestType?.toLowerCase() == 'multiple harvest' ||
        split.harvestType?.toLowerCase() == 'multiple');
    final currentStageColor = _stageColor(split.stage);

    final practice = split.cultivationMethod.isNotEmpty
        ? split.cultivationMethod
        : 'Standard';
    final startDate = split.startDate.isNotEmpty ? split.startDate : 'Not Set';
    final harvestType = split.harvestType?.isNotEmpty == true
        ? split.harvestType!
        : 'Single';
    final variety = split.cropVariety?.isNotEmpty == true
        ? split.cropVariety!
        : 'Default Variety';

    final stages = ['Sown', 'Vegetative', 'Flowering', 'Yield'];
    final currentStageIndex = () {
      final s = split.stage.toLowerCase();
      if (s == 'sown') return 0;
      if (s == 'vegetative') return 1;
      if (s == 'flowering') return 2;
      if (s == 'yield' || s == 'harvested' || s == 'sold' || s == 'completed') {
        return 3;
      }
      return 0;
    }();

    return Container(
      decoration: AppStyle.decoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Top Section: Growth Progression ──
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.trending_up_rounded,
                            size: 18,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'CROP GROWTH CYCLE',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textSecondary,
                                letterSpacing: 0.7,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Stage Progression',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    InkWell(
                      onTap:
                          (!isReadOnly &&
                              !isYieldStage &&
                              split.stage.toLowerCase() != 'harvested' &&
                              split.stage.toLowerCase() != 'sold')
                          ? () => _showStageSelectorDialog(split)
                          : () {},
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: currentStageColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: currentStageColor.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: currentStageColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              split.stage,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: currentStageColor,
                              ),
                            ),
                            const SizedBox(width: 3),
                            Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 14,
                              color: currentStageColor,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Linear Progress Bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: const Color(0xFFF1F5F9),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      currentStageColor,
                    ),
                    minHeight: 7,
                  ),
                ),
                const SizedBox(height: 10),

                // Stage Stepper Markers
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(stages.length, (i) {
                    final isCurrent = i == currentStageIndex;
                    final isPassed = i < currentStageIndex;
                    final color = isCurrent
                        ? currentStageColor
                        : (isPassed
                              ? AppColors.green
                              : AppColors.textSecondary.withValues(alpha: 0.5));

                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          stages[i] == 'Yield' ? 'Yield / Harvest' : stages[i],
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: isCurrent
                                ? FontWeight.bold
                                : FontWeight.w500,
                            color: isCurrent
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    );
                  }),
                ),

                // Advance stage CTA button (if applicable)
                if (!isReadOnly &&
                    !isYieldStage &&
                    split.stage.toLowerCase() != 'harvested' &&
                    split.stage.toLowerCase() != 'sold') ...[
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 40,
                    child: ElevatedButton.icon(
                      onPressed: controller.isSelling.value
                          ? null
                          : controller.nurtureCrop,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: controller.isSelling.value
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.arrow_forward_rounded, size: 16),
                      label: Text(
                        controller.isSelling.value
                            ? 'Advancing Stage...'
                            : 'Advance to Next Stage',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],

                // Re-sown button for single-harvest harvested crops
                if (split.stage.toLowerCase() == 'harvested' &&
                    isMultipleHarvest) ...[
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 40,
                    child: ElevatedButton.icon(
                      onPressed: controller.isSelling.value
                          ? null
                          : () => controller.updateStage('Sown'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7C3AED),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: controller.isSelling.value
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.replay_rounded, size: 16),
                      label: Text(
                        controller.isSelling.value
                            ? 'Re-sowing...'
                            : 'Re-sown — Start New Cycle',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // ── Divider with Section Sub-Header ──
          Divider(
            height: 1,
            thickness: 1,
            color: AppColors.border.withValues(alpha: 0.8),
          ),

          // ── Divider with Section Sub-Header (Expand / Minimize) ──
          Divider(
            height: 1,
            thickness: 1,
            color: AppColors.border.withValues(alpha: 0.8),
          ),

          InkWell(
            onTap: () => controller.isCultivationExpanded.toggle(),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(
                controller.isCultivationExpanded.value ? 0 : 12,
              ),
              bottomRight: Radius.circular(
                controller.isCultivationExpanded.value ? 0 : 12,
              ),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),

              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFC),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(
                    controller.isCultivationExpanded.value ? 0 : 12,
                  ),
                  bottomRight: Radius.circular(
                    controller.isCultivationExpanded.value ? 0 : 12,
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.tune_rounded,
                        size: 13,
                        color: AppColors.textSecondary.withValues(alpha: 0.8),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'CULTIVATION DETAILS',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ],
                  ),
                  Obx(() {
                    final isExpanded = controller.isCultivationExpanded.value;
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            isExpanded ? 'Minimize' : 'Expand',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            isExpanded
                                ? Icons.keyboard_arrow_up_rounded
                                : Icons.keyboard_arrow_down_rounded,
                            size: 14,
                            color: AppColors.textPrimary,
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),

          // ── Bottom Section: Cultivation Specifications Grid (Collapsible) ──
          Obx(() {
            if (!controller.isCultivationExpanded.value) {
              return const SizedBox.shrink();
            }
            return Column(
              children: [
                Divider(
                  height: 1,
                  thickness: 1,
                  color: AppColors.border.withValues(alpha: 0.8),
                ),
                // Row 1: Practice & Variety
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildSpecTile(
                          label: 'Practice',
                          value: practice,
                          icon: Icons.nature_outlined,
                          iconColor: const Color(0xFF059669),
                          iconBg: const Color(0xFFECFDF5),
                        ),
                      ),
                      Container(
                        height: 32,
                        width: 1,
                        color: AppColors.border.withValues(alpha: 0.8),
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      Expanded(
                        child: _buildSpecTile(
                          label: 'Variety',
                          value: variety,
                          icon: Icons.local_florist_outlined,
                          iconColor: const Color(0xFF0D9488),
                          iconBg: const Color(0xFFF0FDFA),
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(
                  height: 1,
                  thickness: 1,
                  color: AppColors.border.withValues(alpha: 0.8),
                ),
                // Row 2: Start Date & Expected Yield
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildSpecTile(
                          label: 'Start Date',
                          value: startDate,
                          icon: Icons.calendar_month_outlined,
                          iconColor: const Color(0xFF2563EB),
                          iconBg: const Color(0xFFEFF6FF),
                        ),
                      ),
                      Container(
                        height: 32,
                        width: 1,
                        color: AppColors.border.withValues(alpha: 0.8),
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      Expanded(
                        child: _buildSpecTile(
                          label: 'Harvest Type',
                          value: harvestType,
                          icon: Icons.spa_outlined,
                          iconColor: const Color(0xFF7C3AED),
                          iconBg: const Color(0xFFF5F3FF),
                        ),
                      ),
                      // Expanded(
                      //   child: _buildSpecTile(
                      //     label: 'Expected Yield',
                      //     value: expectedYield,
                      //     icon: Icons.scale_outlined,
                      //     iconColor: const Color(0xFFD97706),
                      //     iconBg: const Color(0xFFFFFBEB),
                      //   ),
                      // ),
                    ],
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSpecTile({
    required String label,
    required String value,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
  }) => Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: iconBg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: iconColor),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
                letterSpacing: 0.2,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    ],
  );

  // ═══════════════════════════════════════════════════════════════════
  // TAB 1 · TASKS
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildTasksTab(CropSplitModel split) => RefreshIndicator(
    onRefresh: controller.refreshData,
    color: AppColors.primary,
    child: Obx(() {
      final filtered = controller.filteredTasks;
      final currentFilter = controller.taskFilter.value;
      final isCalendar = controller.isCalendarView.value;

      final isReadOnly = _isReadOnlyStage(split.stage);

      return ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          if (isReadOnly) _buildReadOnlyNotice(split),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Crop Checklist',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              if (!isReadOnly)
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => Get.toNamed(
                      Routes.addCrewTask,
                      arguments: {'farmId': split.farm, 'cropId': split.id},
                    )?.then((_) => controller.refreshData()),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.3),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.add_rounded,
                            size: 17,
                            color: Colors.white,
                          ),
                          SizedBox(width: 5),
                          Text(
                            'Add Task',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          // Filter chips
          Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['All', 'Pending', 'In Progress', 'Completed']
                        .map((status) {
                          final isActive = currentFilter == status;
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: GestureDetector(
                              onTap: () => controller.taskFilter.value = status,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: isActive
                                      ? AppColors.primary
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: isActive
                                        ? AppColors.primary
                                        : AppColors.border,
                                  ),
                                ),
                                child: Text(
                                  status,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: isActive
                                        ? Colors.white
                                        : AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          );
                        })
                        .toList(),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              _buildTasksViewToggle(),
            ],
          ),
          const SizedBox(height: 8),

          if (isCalendar)
            _buildCalendarSection(split)
          else if (filtered.isEmpty)
            _buildEmptyState(
              icon: Icons.checklist_rounded,
              title: currentFilter == 'All'
                  ? 'No tasks for this crop'
                  : 'No $currentFilter tasks',
              subtitle:
                  'Assign tasks to schedule land preparation, irrigation, or fertilizer spray.',
              buttonLabel: isReadOnly ? null : '+ Add First Task',
              onPressed: isReadOnly
                  ? null
                  : () => Get.toNamed(
                      Routes.addCrewTask,
                      arguments: {'farmId': split.farm, 'cropId': split.id},
                    )?.then((_) => controller.refreshData()),
            )
          else
            ..._buildGroupedTaskList(
              filtered,
              (task) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _buildTaskCard(task, readOnly: isReadOnly),
              ),
            ),

          const SizedBox(height: 60),
        ],
      );
    }),
  );

  /// Groups tasks by date (newest first) and sorts each group by start time,
  /// matching TaskManagementView's grouped task list.
  List<Widget> _buildGroupedTaskList(
    List<CrewTask> tasks,
    Widget Function(CrewTask task) buildTask,
  ) {
    final groupedTasks = <DateTime, List<CrewTask>>{};
    final undatedTasks = <CrewTask>[];
    for (final task in tasks) {
      final date = _taskDate(task);
      if (date == null) {
        undatedTasks.add(task);
        continue;
      }
      groupedTasks.putIfAbsent(date, () => <CrewTask>[]).add(task);
    }
    final sortedDates = groupedTasks.keys.toList()
      ..sort((a, b) => b.compareTo(a));
    for (final tasksForDate in groupedTasks.values) {
      tasksForDate.sort(
        (a, b) => _taskStartMinutes(a).compareTo(_taskStartMinutes(b)),
      );
    }

    return [
      ...undatedTasks.map(buildTask),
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
        ...groupedTasks[date]!.map(buildTask),
      ],
    ];
  }

  DateTime? _taskDate(CrewTask task) {
    final raw = task.taskDate ?? task.startDate ?? task.createdAt;
    if (raw.isEmpty) return null;
    final parsed = DateTime.tryParse(raw);
    return parsed == null
        ? null
        : DateTime(parsed.year, parsed.month, parsed.day);
  }

  int _taskStartMinutes(CrewTask task) {
    final raw = task.startTime;
    if (raw == null || raw.isEmpty) return 24 * 60;
    final parts = raw.split(':');
    final hour = int.tryParse(parts.first);
    final minute = parts.length > 1 ? int.tryParse(parts[1]) : 0;
    if (hour == null || minute == null) return 24 * 60;
    return hour * 60 + minute;
  }

  Widget _buildTasksViewToggle() => Obx(() {
    final isCalendar = controller.isCalendarView.value;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE9EDF5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          _toggleButton(
            label: 'List',
            icon: Icons.view_list_rounded,
            selected: !isCalendar,
            onTap: () => controller.setTaskViewMode(calendar: false),
          ),
          _toggleButton(
            label: 'Calendar',
            icon: Icons.calendar_month_rounded,
            selected: isCalendar,
            onTap: () => controller.setTaskViewMode(calendar: true),
          ),
        ],
      ),
    );
  });

  Widget _toggleButton({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) => InkWell(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: selected ? Colors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(7),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 16,
            color: selected
                ? AppColors.primary
                : AppColors.textSecondary.withValues(alpha: 0.7),
          ),
          // const SizedBox(width: 6),
          // Text(
          //   label,
          //   style: TextStyle(
          //     fontSize: 12.5,
          //     fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          //     color: selected
          //         ? AppColors.primary
          //         : AppColors.textSecondary.withValues(alpha: 0.8),
          //   ),
          // ),
        ],
      ),
    ),
  );

  Widget _buildCalendarSection(CropSplitModel split) {
    final isReadOnly = _isReadOnlyStage(split.stage);
    final selectedTasks = controller.selectedDayTasks;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          padding: const EdgeInsets.fromLTRB(6, 8, 6, 4),
          child: Column(
            children: [
              if (controller.isLoadingCalendar.value)
                const LinearProgressIndicator(
                  color: AppColors.primary,
                  minHeight: 2,
                ),
              TableCalendar<CrewTask>(
                firstDay: DateTime(2023, 1, 1),
                lastDay: DateTime(2100, 12, 31),
                focusedDay: controller.focusedDay.value,
                calendarFormat: controller.calendarFormat.value,
                availableCalendarFormats: const {CalendarFormat.month: 'Month'},
                startingDayOfWeek: StartingDayOfWeek.monday,
                eventLoader: controller.eventsForDay,
                selectedDayPredicate: (day) =>
                    isSameDay(controller.selectedDay.value, day),
                onDaySelected: controller.onDaySelected,
                onPageChanged: controller.onCalendarPageChanged,
                onFormatChanged: (format) =>
                    controller.calendarFormat.value = format,
                headerStyle: const HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                  titleTextStyle: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                  leftChevronIcon: Icon(
                    Icons.chevron_left_rounded,
                    color: AppColors.textPrimary,
                    size: 26,
                  ),
                  rightChevronIcon: Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textPrimary,
                    size: 26,
                  ),
                  headerPadding: EdgeInsets.symmetric(vertical: 4),
                ),
                daysOfWeekStyle: const DaysOfWeekStyle(
                  weekdayStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                  weekendStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                calendarStyle: CalendarStyle(
                  cellMargin: const EdgeInsets.all(5),
                  outsideDaysVisible: false,
                  todayDecoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  todayTextStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                  selectedDecoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  selectedTextStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                  defaultTextStyle: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                  weekendTextStyle: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                  markersMaxCount: 4,
                ),
                calendarBuilders: CalendarBuilders<CrewTask>(
                  singleMarkerBuilder: (context, day, task) => Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.symmetric(horizontal: 0.75),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.taskStatusColor(task.status),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Text(
                'Tasks on ${DateFormat('d MMM yyyy').format(controller.selectedDay.value)}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFDF0E6),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFF69C55)),
              ),
              child: Text(
                '${selectedTasks.length} ${selectedTasks.length == 1 ? 'task' : 'tasks'}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFD97726),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (selectedTasks.isEmpty)
          _buildEmptyState(
            icon: Icons.event_available_rounded,
            title: controller.taskFilter.value == 'All'
                ? 'No tasks scheduled for this day'
                : 'No ${controller.taskFilter.value} tasks for this day',
            subtitle: 'Tap a day with tasks or change the filter',
            buttonLabel: isReadOnly ? null : '+ Add Task',
            onPressed: isReadOnly
                ? null
                : () => Get.toNamed(
                    Routes.addCrewTask,
                    arguments: {'farmId': split.farm, 'cropId': split.id},
                  )?.then((_) => controller.refreshData()),
          )
        else
          ...selectedTasks.map(
            (task) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _buildTaskCard(task, readOnly: isReadOnly),
            ),
          ),
      ],
    );
  }

  Widget _buildTaskCard(CrewTask task, {bool readOnly = false}) => Container(
    padding: const EdgeInsets.all(12),
    decoration: AppStyle.decoration,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                task.title,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Container(
              margin: const EdgeInsets.only(left: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.taskStatusColor(
                  task.status,
                ).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                task.status,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.taskStatusColor(task.status),
                ),
              ),
            ),
          ],
        ),
        if (task.description.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            task.description,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
        const SizedBox(height: 8),
        const Divider(height: 1, color: Color(0xFFF0F0F0)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInfoRow('Priority', task.priority),
                  const SizedBox(height: 4),
                  _buildInfoRow('Timeline', task.workTimeline),
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInfoRow(
                    'Worker',
                    task.assignedWorkersNames?.isNotEmpty == true
                        ? task.assignedWorkersNames!.join(', ')
                        : (task.assignedWorkerName?.isNotEmpty == true
                              ? task.assignedWorkerName!
                              : 'Unassigned'),
                  ),
                  const SizedBox(height: 4),
                  _buildInfoRow('Date', task.startDate ?? task.taskDate ?? '-'),
                ],
              ),
            ),
          ],
        ),
        if (task.status != "Completed" && !readOnly) ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (task.status == 'Pending') ...[
                TaskActionButton(
                  text: 'Start',
                  icon: Icons.play_arrow_rounded,
                  color: AppColors.textSecondary,
                  onTap: () async {
                    await controller.markTaskCompleted(task.id, 'In Progress');
                    Get.snackbar(
                      'Success',
                      'Task started',
                      backgroundColor: AppColors.primary,
                      colorText: Colors.white,
                      snackPosition: SnackPosition.BOTTOM,
                    );
                  },
                ),
              ],
              if (task.status == 'In Progress')
                TaskActionButton(
                  text: 'Complete',
                  icon: Icons.check_circle_outline,
                  color: AppColors.success,
                  onTap: () async {
                    await controller.markTaskCompleted(task.id, 'Completed');
                    Get.snackbar(
                      'Success',
                      'Task completed',
                      backgroundColor: AppColors.success,
                      colorText: Colors.white,
                      snackPosition: SnackPosition.BOTTOM,
                    );
                  },
                ),
              const SizedBox(width: 6),
              _buildTaskIconButton(
                Icons.edit_outlined,
                AppColors.info,
                () async {
                  await Get.toNamed(
                    Routes.addTask,
                    arguments: TaskModel.fromCrewTask(task),
                  );
                  controller.fetchTasks();
                },
              ),
              const SizedBox(width: 6),
              _buildTaskIconButton(
                Icons.delete_outline,
                AppColors.error,
                () => _confirmDeleteTask(task),
              ),
            ],
          ),
        ],
      ],
    ),
  );

  Widget _buildTaskIconButton(IconData icon, Color color, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 15, color: color),
        ),
      );

  void _confirmDeleteTask(CrewTask task) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Task'),
        content: Text(
          'Are you sure you want to delete "${task.title}"?\n\nThis action cannot be undone.',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.deleteTask(task.id, status: task.status);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) => RichText(
    text: TextSpan(
      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
      children: [
        TextSpan(text: '$label: '),
        TextSpan(
          text: value,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    ),
  );

  // ═══════════════════════════════════════════════════════════════════
  // TAB 2 · CONSUMPTION
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildConsumptionTab(CropSplitModel split) => RefreshIndicator(
    onRefresh: controller.refreshData,
    color: AppColors.primary,
    child: Obx(() {
      final items = controller.consumptions.value.results;

      final isReadOnly = _isReadOnlyStage(split.stage);
      return ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          if (isReadOnly) _buildReadOnlyNotice(split),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Crop Resource Log ',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              if (!isReadOnly)
                ElevatedButton.icon(
                  onPressed: () => Get.toNamed(
                    Routes.addConsumption,
                    arguments: {'farmId': split.farm, 'cropId': split.id},
                  )?.then((_) => controller.refreshData()),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                  ),
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text(
                    'Log Usage',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (items.isEmpty)
            _buildEmptyState(
              icon: Icons.inventory_2_outlined,
              title: 'No consumption logged',
              subtitle:
                  'Log seeds, fertilizers, or tractor hours used on this crop.',
              buttonLabel: isReadOnly ? null : '+ Log Usage',
              onPressed: isReadOnly
                  ? null
                  : () => Get.toNamed(
                      Routes.addConsumption,
                      arguments: {'farmId': split.farm, 'cropId': split.id},
                    )?.then((_) => controller.refreshData()),
            )
          else
            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _buildConsumptionCard(item),
              ),
            ),
          const SizedBox(height: 60),
        ],
      );
    }),
  );

  Widget _buildConsumptionCard(Consumption item) => Container(
    padding: const EdgeInsets.all(10),
    decoration: AppStyle.decoration,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                item.assetName,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              item.quantityMetric,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  _buildPill(
                    item.activityType,
                    item.activityType == 'Warehouse'
                        ? AppColors.warning
                        : AppColors.info,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _formatDate(item.createdAt),
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '₹ ${item.amount}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.danger,
              ),
            ),
          ],
        ),
        // const SizedBox(height: 8),
        // Row(
        //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
        //   children: [

        //     GestureDetector(
        //       onTap: () {
        //         Get.dialog(
        //           AlertDialog(
        //             shape: RoundedRectangleBorder(
        //               borderRadius: BorderRadius.circular(16),
        //             ),
        //             title: const Text(
        //               'Delete Consumption',
        //               style: TextStyle(fontWeight: FontWeight.bold),
        //             ),
        //             content: Text('Delete "${item.assetName}" record?'),
        //             actions: [
        //               TextButton(
        //                 onPressed: Get.back,
        //                 child: const Text('Cancel'),
        //               ),
        //               TextButton(
        //                 onPressed: () {
        //                   Get.back();
        //                   controller.deleteConsumption(item.id);
        //                 },
        //                 style: TextButton.styleFrom(
        //                   foregroundColor: AppColors.danger,
        //                 ),
        //                 child: const Text('Delete'),
        //               ),
        //             ],
        //           ),
        //         );
        //       },
        //       child: const Icon(
        //         Icons.delete_outline,
        //         size: 16,
        //         color: AppColors.danger,
        //       ),
        //     ),
        //   ],
        // ),
      ],
    ),
  );
  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd MMM yyyy').format(date);
    } catch (_) {
      return dateStr;
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // TAB 3 · EXPENSES
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildExpensesTab(CropSplitModel split) => RefreshIndicator(
    onRefresh: controller.refreshData,
    color: AppColors.primary,
    child: Obx(
      () => ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          if (_isReadOnlyStage(split.stage)) _buildReadOnlyNotice(split),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Crop Expenses',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              if (!_isReadOnlyStage(split.stage))
                ElevatedButton.icon(
                  onPressed: () => Get.toNamed(
                    Routes.managerAddExpense,
                    arguments: {'farmId': split.farm, 'cropId': split.id},
                  )?.then((_) => controller.refreshData()),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                  ),
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text(
                    'Add Expense',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          if (controller.transactions.value.results.isEmpty)
            _buildEmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No expenses logged',
              subtitle:
                  'Log direct input costs like hybrid seeds, chemicals, or field labor.',
              buttonLabel: _isReadOnlyStage(split.stage)
                  ? null
                  : '+ Add Expense',
              onPressed: _isReadOnlyStage(split.stage)
                  ? null
                  : () => Get.toNamed(
                      Routes.managerAddExpense,
                      arguments: {'farmId': split.farm, 'cropId': split.id},
                    )?.then((_) => controller.refreshData()),
            )
          else
            ...controller.transactions.value.results.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _buildExpenseCard(
                  item,
                  canEdit: !_isReadOnlyStage(split.stage) && item.isEditable,
                ),
              ),
            ),
          const SizedBox(height: 60),
        ],
      ),
    ),
  );

  bool _isReadOnlyStage(String stage) {
    final normalizedStage = stage.trim().toLowerCase();
    return normalizedStage == 'inactive' || normalizedStage == 'harvested';
  }

  Widget _buildReadOnlyNotice(CropSplitModel split) {
    final message = split.stage.trim().toLowerCase() == 'harvested'
        ? 'This crop is harvested. Records are view-only.'
        : 'This crop is permanently inactive and cannot be reactivated. '
              'Records are view-only.';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.textSecondary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.textSecondary.withValues(alpha: 0.18),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.visibility_outlined,
            size: 17,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseCard(Transaction item, {required bool canEdit}) =>
      Container(
        padding: const EdgeInsets.all(10),
        decoration: AppStyle.decoration,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    item.description,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      _buildPill(item.category, AppColors.textSecondary),
                      const SizedBox(width: 8),
                      Text(
                        item.closeDate,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  item.formattedAmount,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.danger,
                  ),
                ),
                IconButton(
                  tooltip: canEdit
                      ? 'Edit expense'
                      : 'Inactive crop or farm records are view-only',
                  onPressed: canEdit
                      ? () async {
                          final updated = await Get.toNamed(
                            Routes.addExpense,
                            arguments: item,
                          );
                          if (updated == true) {
                            await controller.refreshData();
                          }
                        }
                      : null,
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(),
                  icon: Icon(
                    canEdit ? Icons.edit_outlined : Icons.lock_outline,
                    size: 18,
                    color: canEdit
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      );

  // ═══════════════════════════════════════════════════════════════════
  // TAB 4 · SALES & SETTLE (Bulk Trade & Batches)
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildSalesTab(CropSplitModel split) {
    final isReadOnly = split.stage.toLowerCase() == 'inactive';
    final rawBatches = split.harvestBatches;
    final double splitYield = double.tryParse(split.yieldTons ?? '') ?? 0;
    final double splitPrice = double.tryParse(split.pricePerMt ?? '') ?? 0;
    final double splitTotal =
        double.tryParse(split.totalSaleValue ?? '') ??
        (splitYield * splitPrice);
    final fallbackUnit = split.expectedYieldUnit?.isNotEmpty == true
        ? split.expectedYieldUnit!
        : 'MT';

    // Auto-synthesize fallback batch if split has recorded yield but batches array was empty (matches web renderSellBatches)
    final batches = rawBatches.isNotEmpty
        ? rawBatches
        : (splitYield > 0
              ? [
                  HarvestBatch(
                    yieldAmount: splitYield,
                    price: splitPrice,
                    saleValue: splitTotal,
                    quality: 'Grade 1',
                    unit: fallbackUnit,
                    priceUnit: fallbackUnit,
                    status: 'Ready',
                    flushNo: 1,
                    batchNo: 1,
                  ),
                ]
              : <HarvestBatch>[]);

    final unsoldBatches = batches.where((b) => b.status != 'Sold').toList();
    final soldCount = batches.length - unsoldBatches.length;

    // Web renderSellBatches(): unsold batches first, newest first inside
    // each group. The raw index travels along because the sell API indexes
    // into the stored harvest_batches array.
    final displayIndexes = <int>[
      for (var i = batches.length - 1; i >= 0; i--)
        if (batches[i].status != 'Sold') i,
      for (var i = batches.length - 1; i >= 0; i--)
        if (batches[i].status == 'Sold') i,
    ];

    // Web counts distinct batch numbers: the sold fragment and the remainder
    // created by a partial sale share one batch number.
    String batchKey(int index) => '${batches[index].batchNo ?? index + 1}';
    final allBatchKeys = {for (var i = 0; i < batches.length; i++) batchKey(i)};
    final remainingBatchKeys = <String>{
      for (var i = 0; i < batches.length; i++)
        if (batches[i].status != 'Sold') batchKey(i),
    };

    final summaryText = batches.isEmpty
        ? 'No Batches Logged'
        : soldCount == batches.length
        ? 'All Batches Sold'
        : soldCount > 0
        ? '${allBatchKeys.length} Batches · '
              '${remainingBatchKeys.length} with Balance'
        : 'All ${allBatchKeys.length} Batches Ready';
    // Web: solid green when all sold, amber for a part-sold list, subtle green for all ready.
    final badgeColor = batches.isEmpty
        ? const Color(0xFFF1F5F9)
        : (soldCount == batches.length)
        ? const Color(0xFF10B981)
        : (soldCount > 0)
        ? const Color(0xFFFFF3CD)
        : const Color(0xFFECFDF5);
    final badgeTextColor = batches.isEmpty
        ? AppColors.textSecondary
        : (soldCount == batches.length)
        ? Colors.white
        : (soldCount > 0)
        ? const Color(0xFF664D03)
        : const Color(0xFF10B981);

    final isMulti =
        split.harvestType == 'Multiple Harvest' ||
        split.harvestType == 'multiple';
    final stageLower = split.stage.toLowerCase();
    final isCycleCompleted =
        split.cropNotes?.contains('[ALL_FLUSHES_COMPLETED]') == true;
    final currentFlushNo = batches.isNotEmpty
        ? batches.map((b) => b.flushNo).reduce((a, b) => a > b ? a : b)
        : 1;
    final nextFlushNo = currentFlushNo + 1;

    return RefreshIndicator(
      onRefresh: controller.refreshData,
      color: AppColors.primary,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          if (isReadOnly) _buildReadOnlyNotice(split),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.sell_outlined, size: 16, color: AppColors.warning),
                  SizedBox(width: 6),
                  Text(
                    'HARVEST BATCHES',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              Flexible(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: badgeColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${allBatchKeys.length}',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: badgeTextColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: badgeColor,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          summaryText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: badgeTextColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (batches.isEmpty)
            _buildEmptyState(
              icon: Icons.sell_outlined,
              title: 'No harvest batches logged yet',
              subtitle:
                  'Finalize output batches in Growth & Harvest tab to settle trade with buyers.',
              buttonLabel: 'Go to Harvest Terminal',
              onPressed: () => controller.selectedTab.value = 0,
            )
          else ...[
            ...displayIndexes.map((index) {
              final batch = batches[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _SellBatchExpansionCard(
                  batch: batch,
                  index: index,
                  isMultiHarvest: isMulti,
                  isSold: batch.status == 'Sold',
                  readOnly: isReadOnly,
                  onSaleRecorded: controller.refreshData,
                ),
              );
            }),

            // Web completion banners when all batches are sold (manage_farm.html:9777-9804)
            if (batches.isNotEmpty && soldCount == batches.length)
              if (isMulti &&
                  (stageLower == 'harvested' || stageLower == 'sold') &&
                  !isCycleCompleted)
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF93C5FD)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          color: Color(0xFF1D4ED8),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.refresh,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Multiple Harvest: Flush #$currentFlushNo Completed',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1D4ED8),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'All harvest batches for Flush #$currentFlushNo have been settled in History. Ready for Flush #$nextFlushNo?',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Builder(
                        builder: (ctx) => ElevatedButton.icon(
                          onPressed: isReadOnly
                              ? null
                              : () => _showStartNextFlushDialog(ctx, split),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1D4ED8),
                            foregroundColor: Colors.white,
                            elevation: 1,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(Icons.restart_alt, size: 18),
                          label: Text(
                            'Start Next Harvest Flush (Flush #$nextFlushNo)',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else if (!isMulti)
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF10B981)),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: Color(0xFF10B981),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_circle_outline,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Single Harvest Complete',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF065F46),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'All crop batches have been sold to customers and settled into the ledger history.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
          ],

          const SizedBox(height: 60),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // TAB 5 · HISTORY (Crop Activity & Lifecycle History)
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildHistoryTab(CropSplitModel split) => RefreshIndicator(
    onRefresh: () async {
      await controller.fetchCropHistory();
    },
    color: AppColors.primary,
    child: Obx(() {
      final history = controller.cropHistory;

      return ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.history_rounded,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'Crop Activity & Lifecycle History',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.3),
                  ),
                ),
                child: const Text(
                  'Latest First',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (controller.isLoadingCropHistory.value)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else if (history.isEmpty)
            _buildEmptyState(
              icon: Icons.history_rounded,
              title: 'No crop history recorded',
              subtitle:
                  'Stage updates, cultivation activities, tasks, harvests, and sales will appear here.',
            )
          else
            ...history.map(_buildCropHistoryCard),
          const SizedBox(height: 60),
        ],
      );
    }),
  );

  Widget _buildCropHistoryCard(CropHistoryEntry event) {
    final eventColor = switch (event.type) {
      'sale' => AppColors.green,
      'harvest' => AppColors.warning,
      'stage' => AppColors.primary,
      'sowing' => AppColors.green,
      'task' => const Color(0xFF0284C7),
      _ => AppColors.textSecondary,
    };
    final eventIcon = switch (event.type) {
      'sale' => Icons.shopping_cart_outlined,
      'harvest' => Icons.agriculture_outlined,
      'stage' => Icons.sync_alt_rounded,
      'sowing' => Icons.grass_rounded,
      'task' => Icons.task_alt_rounded,
      _ => Icons.handyman_outlined,
    };
    final eventLabel = switch (event.type) {
      'sale' => 'Customer Sale',
      'harvest' => 'Harvest Output',
      'stage' => 'Stage Update',
      'sowing' => 'Initial Sowing',
      'task' => 'Task',
      _ => event.eventLabel.isNotEmpty ? event.eventLabel : 'Activity',
    };
    final statusLabel = switch (event.type) {
      'sale' =>
        event.pending != null && event.pending! > 0
            ? 'Partially Paid'
            : 'Fully Paid',
      'harvest' => 'Ready for Customer Sale',
      _ => event.status.isNotEmpty ? event.status : eventLabel,
    };
    final rate =
        event.quantity != null && event.quantity! > 0 && event.amount != null
        ? event.amount! / event.quantity!
        : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: AppStyle.decoration,
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(eventIcon, size: 18, color: eventColor),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      event.dateLabel,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: eventColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: eventColor.withValues(alpha: 0.3)),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: eventColor,
                  ),
                ),
              ),
            ],
          ),
          if (event.description.isNotEmpty &&
              event.description != event.title) ...[
            const SizedBox(height: 3),
            Text(
              event.description,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ],
          // if (event.operatorName.isNotEmpty) ...[
          //   const SizedBox(height: 6),
          //   Text(
          //     'Recorded by ${event.operatorName}',
          //     style: const TextStyle(
          //       fontSize: 10,
          //       color: AppColors.textSecondary,
          //     ),
          //   ),
          // ],
          if (event.quantity != null || event.amount != null) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Divider(height: 1, color: Color(0xFFE8ECF2)),
            ),
            Row(
              children: [
                if (event.quantity != null)
                  Expanded(
                    child: _buildHistoryDetail(
                      event.type == 'sale' ? 'Quantity Sold' : 'Quantity',
                      '${event.quantity!.toStringAsFixed(1)} ${event.unit}',
                    ),
                  ),
                if (rate != null)
                  Expanded(
                    child: _buildHistoryDetail(
                      'Rate',
                      '₹${rate.toStringAsFixed(2)} / ${event.unit}',
                    ),
                  ),
                if (event.amount != null && event.quantity == null)
                  Expanded(
                    child: _buildHistoryDetail(
                      'Amount',
                      '₹${event.amount!.toStringAsFixed(0)}',
                    ),
                  ),
              ],
            ),
            if (event.amount != null &&
                (event.type == 'sale' || event.type == 'harvest')) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildHistoryDetail(
                      event.pending != null && event.pending! > 0
                          ? 'Paid'
                          : 'Payment Method',
                      event.pending != null && event.pending! > 0
                          ? '₹${(event.paid ?? 0).toStringAsFixed(0)}'
                          : event.paymentMethod,
                    ),
                  ),
                  Expanded(
                    child: _buildHistoryDetail(
                      event.pending != null && event.pending! > 0
                          ? 'Pending'
                          : 'Total Amount',
                      event.pending != null && event.pending! > 0
                          ? '₹${event.pending!.toStringAsFixed(0)}'
                          : '₹${event.amount!.toStringAsFixed(0)}',
                    ),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildHistoryDetail(String label, String value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
      ),
      const SizedBox(height: 2),
      Text(
        value,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
    ],
  );

  // ═══════════════════════════════════════════════════════════════════
  // SHARED HELPERS
  // ═══════════════════════════════════════════════════════════════════

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    String? buttonLabel,
    VoidCallback? onPressed,
  }) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
    decoration: AppStyle.decoration,
    child: Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: const Color(0xFFF5F7FA),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, size: 28, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 14),
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          textAlign: TextAlign.center,
        ),
        // if (buttonLabel != null && onPressed != null) ...[
        //   const SizedBox(height: 16),
        //   ElevatedButton(
        //     onPressed: onPressed,
        //     style: ElevatedButton.styleFrom(
        //       backgroundColor: AppColors.primary,
        //       foregroundColor: Colors.white,
        //       elevation: 0,
        //       shape: RoundedRectangleBorder(
        //         borderRadius: BorderRadius.circular(8),
        //       ),
        //       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        //     ),
        //     child: Text(
        //       buttonLabel,
        //       style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        //     ),
        //   ),
        // ],
      ],
    ),
  );

  void _showStageSelectorDialog(CropSplitModel split) {
    final stages = [
      'Sown',
      'Vegetative',
      'Flowering',
      'Yield',
      // 'Harvested',
      // 'Sold',
    ];
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Update Crop Stage',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: stages.map((stg) {
            final isCurrent = stg.toLowerCase() == split.stage.toLowerCase();
            return ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              leading: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _stageColor(stg),
                ),
              ),
              title: Text(
                stg,
                style: TextStyle(
                  fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              trailing: isCurrent
                  ? const Icon(Icons.check, color: AppColors.primary, size: 18)
                  : null,
              onTap: () {
                Get.back();
                controller.updateStage(stg);
              },
            );
          }).toList(),
        ),
        actions: [TextButton(onPressed: Get.back, child: const Text('Cancel'))],
      ),
    );
  }

  void _showDeleteCropDialog(CropSplitModel split) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete Crop Segment',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Are you sure you want to delete "${split.cropName}"? This action cannot be undone.',
        ),
        actions: [
          TextButton(onPressed: Get.back, child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Get.back();
              controller.deleteCropSplit();
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showStartNextFlushDialog(BuildContext context, CropSplitModel split) {
    final cropName = split.cropName.isEmpty ? 'Crop' : split.cropName;
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.replay_rounded,
                size: 20,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Start Next Harvest Flush',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Start next harvest cycle for $cropName?',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.2),
                ),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, size: 16, color: AppColors.primary),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'This will set the stage back to Yield and allow recording new harvest batches for the next flush. All previous settled trade receipts are safely preserved in History.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: Get.back, child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.startNextFlush();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Yes, Start Next Flush',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Color _stageColor(String stage) {
    switch (stage.toLowerCase()) {
      case 'sown':
        return AppColors.info;
      case 'vegetative':
        return AppColors.green;
      case 'flowering':
        return AppColors.warning;
      case 'yield':
        return AppColors.danger;
      case 'harvested':
        return const Color(0xFF8B5CF6);
      case 'sold':
        return const Color(0xFF6B7280);
      default:
        return const Color(0xFF6B7280);
    }
  }

  double _stageProgress(String stage) {
    switch (stage.toLowerCase()) {
      case 'sown':
        return 0.25;
      case 'vegetative':
        return 0.50;
      case 'flowering':
        return 0.75;
      case 'yield':
      case 'harvested':
      case 'sold':
      case 'completed':
        return 1.0;
      default:
        return 0.0;
    }
  }
}

// ═══════════════════════════════════════════════════════════════════
// HARVEST TERMINAL WIDGET (Yield Registration & Batches)
// ═══════════════════════════════════════════════════════════════════
class _HarvestTerminalWidget extends StatefulWidget {
  final double expectedYield;
  final String unit;
  final double pricePerMt;
  final List<Map<String, dynamic>> existingBatches;
  final Function(
    double yieldTons,
    double price,
    String quality,
    List<Map<String, dynamic>> batches,
  )
  onFinalize;

  const _HarvestTerminalWidget({
    required this.expectedYield,
    required this.unit,
    required this.pricePerMt,
    this.existingBatches = const [],
    required this.onFinalize,
  });

  @override
  State<_HarvestTerminalWidget> createState() => _HarvestTerminalWidgetState();
}

class _HarvestTerminalWidgetState extends State<_HarvestTerminalWidget> {
  final _yieldController = TextEditingController();
  final _priceController = TextEditingController();
  String _quality = 'Grade 1';
  String _yieldUnit = 'Ton';
  String _priceUnit = 'Ton';
  final List<Map<String, dynamic>> _batches = [];
  int _batchCounter = 0;

  static const _baseUnits = ['Ton', 'Kg', 'Quintal', 'Crate', 'Bag'];

  double get _totalYield =>
      _batches.fold(0.0, (sum, b) => sum + (b['yield'] as double));
  double get _totalValue =>
      _batches.fold(0.0, (sum, b) => sum + (b['saleValue'] as double));

  /// Unit weight multipliers in kilograms (base unit) — mirrors web
  /// `getUnitWeightMultiplier`.
  double? _weightMultiplier(String unit) {
    final u = unit.toLowerCase().trim();
    if (u == 'ton' ||
        u == 'tons' ||
        u == 'tonne' ||
        u == 'metric ton' ||
        u == 'mt') {
      return 1000;
    }
    if (u == 'quintal' || u == 'qtl') return 100;
    if (u == 'kg' || u == 'kilogram' || u == 'kgs') return 1;
    if (u == 'gram' || u == 'g' || u == 'gm' || u == 'gms') return 0.001;
    return null;
  }

  /// How many `priceUnit`s are in one `yieldUnit` — web
  /// `getUnitConversionFactor`.
  double _conversionFactor(String yieldUnit, String priceUnit) {
    if (yieldUnit.isEmpty || priceUnit.isEmpty) return 1;
    if (yieldUnit.toLowerCase().trim() == priceUnit.toLowerCase().trim()) {
      return 1;
    }
    final y = _weightMultiplier(yieldUnit);
    final p = _weightMultiplier(priceUnit);
    if (y != null && p != null && p > 0) return y / p;
    return 1;
  }

  List<String> _optionsFor(String current) {
    final opts = List<String>.from(_baseUnits);
    if (current.isNotEmpty &&
        !opts.any((u) => u.toLowerCase() == current.toLowerCase())) {
      opts.insert(0, current);
    }
    return opts;
  }

  /// Web `onHarvestUnitChanged` — switches the yield unit; labels and the
  /// estimated sale value recompute from the new unit.
  void onHarvestUnitChanged(String unit) {
    setState(() => _yieldUnit = unit);
  }

  /// Web `onHarvestPriceUnitChanged` — switches the rate unit and
  /// auto-converts the entered rate when both units have known weights.
  void onHarvestPriceUnitChanged(String newUnit) {
    final oldUnit = _priceUnit;
    if (oldUnit != newUnit) {
      final currentRate = double.tryParse(_priceController.text) ?? 0;
      if (currentRate > 0) {
        final oldWeight = _weightMultiplier(oldUnit);
        final newWeight = _weightMultiplier(newUnit);
        if (oldWeight != null && newWeight != null && oldWeight > 0) {
          final converted = currentRate * (newWeight / oldWeight);
          _priceController.text = converted == converted.roundToDouble()
              ? converted.toStringAsFixed(0)
              : converted.toStringAsFixed(2);
        }
      }
    }
    setState(() => _priceUnit = newUnit);
  }

  @override
  void initState() {
    super.initState();
    _yieldUnit = widget.unit.isNotEmpty ? widget.unit : 'Ton';
    _priceUnit = _yieldUnit;
    if (widget.expectedYield > 0) {
      _yieldController.text = widget.expectedYield.toStringAsFixed(1);
    }
    if (widget.pricePerMt > 0) {
      _priceController.text = widget.pricePerMt.toStringAsFixed(0);
    }
  }

  @override
  void dispose() {
    _yieldController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _addBatch() {
    var y = double.tryParse(_yieldController.text) ?? 0;
    final p = double.tryParse(_priceController.text) ?? 0;
    if (y <= 0 || p <= 0) {
      Get.snackbar(
        'Required',
        y <= 0
            ? 'Enter a positive harvest quantity.'
            : 'Enter a positive rate.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    // Web autoCalc: cannot exceed remaining expected yield (same unit only).
    if (widget.expectedYield > 0 &&
        _yieldUnit.toLowerCase() == widget.unit.toLowerCase()) {
      final remaining = widget.expectedYield - _totalYield;
      if (y > remaining) {
        y = remaining > 0 ? remaining : 0;
        Get.snackbar(
          'Limit',
          'Cannot exceed remaining ${remaining > 0 ? remaining.toStringAsFixed(2) : '0'} '
              '$_yieldUnit (Total: ${widget.expectedYield} $_yieldUnit)',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 3),
        );
        if (y <= 0) return;
      }
    }

    final factor = _conversionFactor(_yieldUnit, _priceUnit);
    final saleValue = (y * factor * p).roundToDouble();
    final maxFlush = widget.existingBatches.isNotEmpty
        ? widget.existingBatches
              .map((b) => (b['flush_no'] as num?)?.toInt() ?? 1)
              .reduce((a, b) => a > b ? a : b)
        : 0;
    final nextFlush = maxFlush + 1;
    setState(() {
      _batchCounter++;
      _batches.add({
        'id': _batchCounter,
        'yield': y,
        'price': p,
        'saleValue': saleValue,
        'quality': _quality,
        'unit': _yieldUnit,
        'priceUnit': _priceUnit,
        'status': 'Ready',
        'flush_no': nextFlush,
      });
      _yieldController.clear();
      _priceController.clear();
    });
  }

  void _removeBatch(int index) {
    setState(() => _batches.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    final yVal = double.tryParse(_yieldController.text) ?? 0;
    final pVal = double.tryParse(_priceController.text) ?? 0;
    final factor = _conversionFactor(_yieldUnit, _priceUnit);
    final liveSaleValue = (yVal * factor * pVal).roundToDouble();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFFBEB), Color(0xFFFEF3C7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFD97706).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.agriculture_rounded,
                  size: 20,
                  color: Color(0xFFD97706),
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'HARVEST & BULK TRADE TERMINAL',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFB45309),
                        letterSpacing: 0.5,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Log harvest batches and register trade settlements',
                      style: TextStyle(fontSize: 10, color: Color(0xFF78716C)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          _buildInputColumn(
            label: 'YIELD (${_yieldUnit.toUpperCase()})',
            controller: _yieldController,
            hint: 'e.g. 4.5',
            onChanged: (_) => setState(() {}),
            unit: _yieldUnit,
            unitOptions: _optionsFor(_yieldUnit),
            onUnitChanged: onHarvestUnitChanged,
            subtitle: 'Unit: $_yieldUnit',
          ),
          const SizedBox(height: 10),
          _buildInputColumn(
            label: 'RATE (₹/$_priceUnit)',
            controller: _priceController,
            hint: 'e.g. 0000',
            onChanged: (_) => setState(() {}),
            unit: _priceUnit,
            unitOptions: _optionsFor(_priceUnit),
            onUnitChanged: onHarvestPriceUnitChanged,
          ),
          const SizedBox(height: 10),

          // Inputs row 2: Sale value + Quality dropdown
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFieldLabel('EST. VALUE (₹)'),
                    const SizedBox(height: 5),
                    Container(
                      height: 40,
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.centerLeft,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Text(
                        liveSaleValue > 0
                            ? '₹ ${liveSaleValue.toStringAsFixed(0)}'
                            : 'Auto Calc',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: liveSaleValue > 0
                              ? const Color(0xFF1E293B)
                              : const Color(0xFF94A3B8),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFieldLabel('GRADE QUALITY'),
                    const SizedBox(height: 5),
                    SearchableDropdown<String>(
                      value: _quality,
                      displayItem: (v) => v,
                      items: const [
                        DropdownMenuItem(
                          value: 'Grade 1',
                          child: Text(
                            'Grade 1',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'Grade 2',
                          child: Text(
                            'Grade 2',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'Premium',
                          child: Text(
                            'Premium',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'Export',
                          child: Text(
                            'Export',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _quality = v);
                      },
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: Color(0xFFE2E8F0),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: Color(0xFFE2E8F0),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: Color(0xFFE2E8F0),
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Add Batch Button
          SizedBox(
            width: double.infinity,
            height: 38,
            child: ElevatedButton.icon(
              onPressed: _addBatch,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD97706),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: const Icon(Icons.add, size: 16),
              label: const Text(
                'Add Output Batch',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ),

          // Batches summary list
          if (_batches.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(color: Color(0xFFFDE68A)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'LOGGED BATCHES',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF78716C),
                  ),
                ),
                Text(
                  '${_totalYield.toStringAsFixed(1)} $_yieldUnit · ₹ ${_totalValue.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFB45309),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...List.generate(_batches.length, (i) {
              final b = _batches[i];
              return Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    Text(
                      'Batch #${b['id']}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFB45309),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${b['yield']} ${b['unit']} · ${b['quality']} · ₹${b['price']}/${(b['priceUnit'] as String?)?.isNotEmpty == true ? b['priceUnit'] : b['unit']}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF1E293B),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '₹ ${b['saleValue']}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () => _removeBatch(i),
                      child: const Icon(
                        Icons.close,
                        size: 14,
                        color: Color(0xFFEF4444),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 10),

            // Finalize Harvest CTA
            SizedBox(
              width: double.infinity,
              height: 42,
              child: ElevatedButton.icon(
                onPressed: () => widget.onFinalize(
                  _totalYield,
                  _batches.first['price'],
                  _batches.first['quality'],
                  _batches,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.green,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: const Icon(Icons.check_circle, size: 16),
                label: const Text(
                  'FINALIZE HARVEST & REGISTER BATCHES',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String label) => Text(
    label,
    style: const TextStyle(
      fontSize: 9.5,
      fontWeight: FontWeight.w700,
      color: Color(0xFF78716C),
      letterSpacing: 0.3,
    ),
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
  );

  Widget _buildInputColumn({
    required String label,
    required TextEditingController controller,
    required String hint,
    required ValueChanged<String> onChanged,
    String? unit,
    List<String>? unitOptions,
    ValueChanged<String>? onUnitChanged,
    String? subtitle,
  }) {
    final field = SizedBox(
      height: 40,
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onChanged: onChanged,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Color(0xFF1E293B),
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            fontSize: 12,
            color: Color(0xFF94A3B8),
            fontWeight: FontWeight.normal,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
          fillColor: Colors.white,
          filled: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFFD97706), width: 1.5),
          ),
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel(label),
        const SizedBox(height: 5),
        if (unit != null && unitOptions != null)
          Row(
            children: [
              Expanded(child: field),
              const SizedBox(width: 6),
              SizedBox(
                width: 92,
                child: _buildUnitDropdown(unit, unitOptions, onUnitChanged),
              ),
            ],
          )
        else
          field,
        // if (subtitle != null) ...[
        //   const SizedBox(height: 3),
        //   Text(
        //     subtitle,
        //     style: const TextStyle(
        //       fontSize: 9.5,
        //       color: Color(0xFF94A3B8),
        //       fontWeight: FontWeight.w500,
        //     ),
        //   ),
        // ],
      ],
    );
  }

  Widget _buildUnitDropdown(
    String value,
    List<String> options,
    ValueChanged<String>? onUnitChanged,
  ) {
    final normalized =
        options.any((o) => o.toLowerCase() == value.toLowerCase())
        ? options.firstWhere((o) => o.toLowerCase() == value.toLowerCase())
        : value;
    final items = options.any((o) => o.toLowerCase() == value.toLowerCase())
        ? options
        : [value, ...options];
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: normalized,
          isExpanded: true,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E293B),
          ),
          items: items
              .map(
                (u) => DropdownMenuItem(
                  value: u,
                  child: Text(u, overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(),
          onChanged: (v) {
            if (v != null) onUnitChanged?.call(v);
          },
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// SELL BATCH EXPANSION CARD (Trade Settlement)
// ═══════════════════════════════════════════════════════════════════
class _SellBatchExpansionCard extends StatefulWidget {
  final HarvestBatch batch;
  final int index;
  final bool isMultiHarvest;
  final bool isSold;
  final bool readOnly;
  final VoidCallback onSaleRecorded;

  const _SellBatchExpansionCard({
    required this.batch,
    required this.index,
    required this.isMultiHarvest,
    required this.isSold,
    required this.readOnly,
    required this.onSaleRecorded,
  });

  @override
  State<_SellBatchExpansionCard> createState() =>
      _SellBatchExpansionCardState();
}

class _SellBatchExpansionCardState extends State<_SellBatchExpansionCard> {
  String _selectedCustomer = 'Direct Customer';
  final _directNameController = TextEditingController();
  final _directPhoneController = TextEditingController();
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();
  final _totalController = TextEditingController();
  final _amountPaidController = TextEditingController();
  String _paymentMethod = 'Cash';
  // Web values: 'Received' (full) | 'Partial' | 'Pending'.
  String _paymentStatus = 'Received';
  bool _isSubmitting = false;

  late final CropProfileController _controller;

  /// Web `batchNum`: `batch_no || batch_num || (idx + 1)`.
  int get _batchNum => widget.batch.batchNo ?? widget.index + 1;

  /// Web `flushLabel`: only shown for multiple-harvest splits.
  String get _flushLabel => widget.isMultiHarvest && widget.batch.flushNo > 0
      ? ' · Flush #${widget.batch.flushNo}'
      : '';

  /// Web keeps only one inline sale terminal open.
  bool get _expanded =>
      _controller.expandedSellBatchIndex.value == widget.index;

  @override
  void initState() {
    super.initState();
    _controller = Get.find<CropProfileController>();
    final batch = widget.batch;
    // Same defaults as the web form: full quantity at the effective unit
    // price, total sale read-only, everything paid up front.
    _quantityController.text = batch.yieldAmount.toStringAsFixed(2);
    _priceController.text = _qtyLabel(batch.effectiveUnitPrice);
    _totalController.text = _money(batch.totalSale);
    _amountPaidController.text = _money(batch.totalSale);
    _quantityController.addListener(_onQuantityOrPriceChanged);
    _priceController.addListener(_onQuantityOrPriceChanged);
    _amountPaidController.addListener(_onAmountPaidChanged);
    // Pre-fetch customers for dropdown
    _controller.fetchCustomers();
  }

  /// Two-decimal money, matching the web's `Number(x.toFixed(2))`.
  String _money(double value) =>
      ((value * 100).roundToDouble() / 100).toStringAsFixed(2);

  /// `Math.round(qty * price * 100) / 100` from calcInlineBatchSale().
  double get _currentTotal {
    final qty = double.tryParse(_quantityController.text) ?? 0;
    final price = double.tryParse(_priceController.text) ?? 0;
    return (qty * price * 100).roundToDouble() / 100;
  }

  double get _currentTotalValue {
    final total = double.tryParse(_totalController.text) ?? 0;
    return total;
  }

  double get _currentPaid => double.tryParse(_amountPaidController.text) ?? 0;

  // ── calcInlineBatchSale ──
  void _onQuantityOrPriceChanged() {
    final total = _currentTotal;
    _totalController.text = total > 0 ? _money(total) : '';
    if (_paymentStatus == 'Received') {
      _amountPaidController.text = total > 0 ? _money(total) : '0';
    }
    if (mounted) setState(() {});
  }

  // ── onInlineBatchPaidInput ──
  void _onAmountPaidChanged() {
    final total = _currentTotalValue;
    final paid = _currentPaid;
    String nextStatus = _paymentStatus;
    if (total > 0 && paid >= total) {
      nextStatus = 'Received';
    } else if (paid > 0 && paid < total) {
      nextStatus = 'Partial';
    } else if (paid == 0 && total > 0) {
      nextStatus = 'Pending';
    }
    if (!mounted) return;
    setState(() => _paymentStatus = nextStatus);
  }

  // ── toggleInlineBatchPaid ──
  void _onPaymentStatusChanged(String status) {
    final total = _currentTotalValue;
    setState(() => _paymentStatus = status);
    if (status == 'Received') {
      _amountPaidController.text = total > 0 ? _money(total) : '0';
    } else if (status == 'Pending') {
      _amountPaidController.text = '0';
    } else if (status == 'Partial') {
      final paid = _currentPaid;
      if (paid <= 0 || paid >= total) {
        // Web: Math.round(total / 2)
        _amountPaidController.text = total > 0 ? '${(total / 2).round()}' : '0';
      }
    }
  }

  // ── updateInlineBatchPendingHint ──
  double get _currentPending {
    final pending = _currentTotalValue - _currentPaid;
    return pending > 0 ? pending : 0;
  }

  void _setExpanded(bool open) {
    _controller.expandedSellBatchIndex.value = open ? widget.index : -1;
  }

  void _showQuickAddCustomerDialog() {
    final nameController = TextEditingController();
    final companyController = TextEditingController();
    final mobileController = TextEditingController();
    final profileController = Get.find<CropProfileController>();
    var saving = false;
    Customer? duplicateCustomer;
    Customer? findDuplicateCustomer(String name, String phone) {
      final normalizedPhone = normalizeQuickAddPhone(phone);
      if (normalizedPhone.isEmpty) return null;
      return profileController.customers.firstWhereOrNull(
        (customer) =>
            normalizeQuickAddName(customer.name) ==
                normalizeQuickAddName(name) &&
            normalizeQuickAddPhone(customer.contactNumber) == normalizedPhone,
      );
    }

    Get.bottomSheet(
      StatefulBuilder(
        builder: (context, setSheetState) => Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Quick Add Customer',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Add a customer while recording the sale',
                  style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: nameController,
                  autofocus: true,
                  onChanged: (value) => setSheetState(
                    () => duplicateCustomer = findDuplicateCustomer(
                      value,
                      mobileController.text,
                    ),
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Customer Name *',
                  ),
                ),
                TextField(
                  controller: companyController,
                  decoration: const InputDecoration(labelText: 'Company'),
                ),
                TextField(
                  controller: mobileController,
                  keyboardType: TextInputType.phone,
                  onChanged: (value) => setSheetState(
                    () => duplicateCustomer = findDuplicateCustomer(
                      nameController.text,
                      value,
                    ),
                  ),
                  decoration: const InputDecoration(labelText: 'Mobile'),
                ),
                if (duplicateCustomer != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Already available: "${duplicateCustomer!.name}" — it will be selected',
                    style: const TextStyle(
                      color: Colors.green,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: saving ? null : Get.back,
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF64748B),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: saving
                            ? null
                            : () async {
                                final name = nameController.text.trim();
                                if (name.isEmpty) {
                                  Get.snackbar(
                                    'Required',
                                    'Enter customer name',
                                  );
                                  return;
                                }
                                final phone = mobileController.text.trim();
                                // Web submitQuickCustomer(): 10 to 13 digits.
                                if (phone.isNotEmpty &&
                                    !RegExp(
                                      r'^[0-9]{10,13}$',
                                    ).hasMatch(phone)) {
                                  Get.snackbar(
                                    'Invalid mobile number',
                                    'Mobile number must contain 10 to 13 digits.',
                                    snackPosition: SnackPosition.BOTTOM,
                                  );
                                  return;
                                }
                                final existing = findDuplicateCustomer(
                                  name,
                                  phone,
                                );
                                if (existing != null) {
                                  _selectedCustomer = existing.name;
                                  Get.back();
                                  if (mounted) setState(() {});
                                  Get.snackbar(
                                    'Success',
                                    'Customer "${existing.name}" already available. Selected it.',
                                  );
                                  return;
                                }
                                setSheetState(() => saving = true);
                                final customer = await profileController
                                    .quickAddCustomer(
                                      name: name,
                                      companyName: companyController.text
                                          .trim(),
                                      contactNumber: phone,
                                    );
                                if (customer != null) {
                                  _selectedCustomer = customer.name;
                                  Get.back();
                                  if (mounted) setState(() {});
                                } else {
                                  setSheetState(() => saving = false);
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: saving
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Add Customer',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      isScrollControlled: true,
    ).then((_) {
      // GetX completes the bottom-sheet future before its route has finished
      // the closing animation. Dispose after that transition is complete.
      Future<void>.delayed(const Duration(milliseconds: 500), () {
        nameController.dispose();
        companyController.dispose();
        mobileController.dispose();
      });
    });
  }

  @override
  void dispose() {
    _quantityController.removeListener(_onQuantityOrPriceChanged);
    _priceController.removeListener(_onQuantityOrPriceChanged);
    _amountPaidController.removeListener(_onAmountPaidChanged);
    _directNameController.dispose();
    _directPhoneController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    _totalController.dispose();
    _amountPaidController.dispose();
    super.dispose();
  }

  /// JS stringifies numbers without trailing zeros ("5", "5.5").
  String _qtyLabel(double value) => value.truncateToDouble() == value
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(2);

  void _snack(String message) {
    Get.snackbar(
      'Check sale details',
      message,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  Future<void> _recordSale() async {
    final quantity = double.tryParse(_quantityController.text) ?? 0;
    final price = double.tryParse(_priceController.text) ?? 0;
    final total = double.tryParse(_totalController.text) ?? 0;
    final amountPaid = double.tryParse(_amountPaidController.text) ?? 0;
    final directName = _directNameController.text.trim();
    final directPhone = _directPhoneController.text.trim();
    final isDirect = _selectedCustomer == 'Direct Customer';
    final unit = widget.batch.unit;
    final maxYield = widget.batch.yieldAmount;

    // Same guard rails as the web submitInlineBatchSale().
    if (isDirect) {
      if (directName.isEmpty) {
        _snack('Please enter the direct customer name.');
        return;
      }
      if (!RegExp(r'^[0-9]{10,13}$').hasMatch(directPhone)) {
        _snack('Enter a mobile number containing 10 to 13 digits.');
        return;
      }
    }
    if (quantity <= 0) {
      _snack('Please enter a valid quantity to sell.');
      return;
    }
    if (maxYield > 0 && quantity > maxYield) {
      _snack(
        'Quantity sold (${_qtyLabel(quantity)} $unit) cannot exceed '
        'available batch quantity of ${_qtyLabel(maxYield)} $unit.',
      );
      return;
    }
    if (total <= 0) {
      _snack('Please enter a valid sale price.');
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final saved = await _controller.recordBatchSale(
        batchIndex: widget.index,
        soldTo: _selectedCustomer.isNotEmpty
            ? _selectedCustomer
            : 'Direct Customer',
        quantitySold: quantity,
        soldAtPrice: price,
        soldTotal: total,
        paymentMethod: _paymentMethod,
        paymentStatus: _paymentStatus,
        amountPaid: amountPaid,
        directCustomerName: isDirect ? directName : '',
        directCustomerPhone: isDirect ? directPhone : '',
      );
      if (!saved) return; // rejected: the controller already showed why
      widget.onSaleRecorded();
      if (mounted) _setExpanded(false);
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to record sale: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  /// `Number(x.toLocaleString())` style grouping for rupee amounts.
  String _inr(num value) => NumberFormat.decimalPattern().format(value.round());

  /// Format price with up to 2 decimal places, matching web `toLocaleString(undefined, {maximumFractionDigits: 2})`.
  String _formatPrice(num value) => NumberFormat('#,##0.##').format(value);

  /// Web `statusBadgeHtml`: Fully Paid / Partially Paid / Payment Pending.
  Widget _paymentStatusBadge(double pending, double paid) {
    if (pending > 0) {
      final isPartial = paid > 0;
      return _badge(
        label: isPartial ? 'Partially Paid' : 'Payment Pending',
        background: isPartial
            ? const Color(0xFFFFF3CD)
            : const Color(0xFFDC3545),
        foreground: isPartial ? const Color(0xFF664D03) : Colors.white,
        border: isPartial ? const Color(0xFFFFC107) : const Color(0xFFDC3545),
        icon: isPartial ? Icons.access_time : Icons.error_outline,
      );
    }
    return _badge(
      label: 'Fully Paid',
      background: const Color(0xFFECFDF5),
      foreground: const Color(0xFF10B981),
      border: const Color(0xFF10B981),
      icon: Icons.done_all,
    );
  }

  Widget _badge({
    required String label,
    required Color background,
    required Color foreground,
    required Color border,
    required IconData icon,
  }) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: border),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 11, color: foreground),
        const SizedBox(width: 3),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: foreground,
            ),
          ),
        ),
      ],
    ),
  );

  /// Web `batch-cust-total`: read-only running total of the sale.
  Widget _totalSaleField() => Column(
    mainAxisAlignment: MainAxisAlignment.start,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Total Sale (₹)',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: Color(0xFF64748B),
        ),
      ),
      const SizedBox(height: 4),
      TextField(
        controller: _totalController,
        readOnly: true,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Color(0xFF10B981),
        ),
        decoration: InputDecoration(
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 8,
          ),
          fillColor: Colors.white,
          filled: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(color: Color(0xFF10B981)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(color: Color(0xFF10B981)),
          ),
        ),
      ),
    ],
  );

  /// Web `batch-cust-rem-hint`: what is left of this batch.
  Widget _quantityHint() {
    final batch = widget.batch;
    final qty = double.tryParse(_quantityController.text) ?? 0;
    final maxYield = batch.yieldAmount;
    if (qty > 0 && qty < maxYield) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.alt_route, size: 11, color: Color(0xFF1D4ED8)),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              'Remaining ${_qtyLabel(maxYield - qty)} ${batch.unit} will stay '
              'available in Batch #$_batchNum',
              style: const TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1D4ED8),
              ),
            ),
          ),
        ],
      );
    }
    if (maxYield > 0 && qty >= maxYield) {
      return Text(
        'Max Available: ${_qtyLabel(maxYield)} ${batch.unit} (Entire batch)',
        style: const TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w600,
          color: Color(0xFF64748B),
        ),
      );
    }
    return Text(
      'Max Available: ${_qtyLabel(maxYield)} ${batch.unit}',
      style: const TextStyle(
        fontSize: 9.5,
        fontWeight: FontWeight.w600,
        color: Color(0xFF64748B),
      ),
    );
  }

  /// Web `batch-cust-pending-hint`: live "Customer Pending Due" badge.
  Widget _pendingHint() {
    final pending = _currentPending;
    if (pending <= 0) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3CD),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFFFC107)),
      ),
      child: Row(
        children: [
          const Text('⚠️ ', style: TextStyle(fontSize: 10)),
          Expanded(
            child: Text(
              'Customer Pending Due: ₹ ${_inr(pending)}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Color(0xFF664D03),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Labeled input used by the direct-customer name/phone fields.
  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    String hint = '',
    bool isPhone = false,
  }) => Column(
    mainAxisAlignment: MainAxisAlignment.start,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: Color(0xFF64748B),
        ),
      ),
      const SizedBox(height: 4),
      TextField(
        controller: controller,
        keyboardType: isPhone
            ? TextInputType.phone
            : const TextInputType.numberWithOptions(decimal: true),
        maxLength: isPhone ? 13 : null,
        inputFormatters: isPhone
            ? [FilteringTextInputFormatter.digitsOnly]
            : null,
        style: const TextStyle(fontSize: 12),
        decoration: InputDecoration(
          isDense: true,
          counterText: '',
          hintText: hint,
          hintStyle: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 8,
          ),
          fillColor: Colors.white,
          filled: true,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final batch = widget.batch;
    final isSold = widget.isSold;
    final batchNum = _batchNum;
    final flushLabel = _flushLabel;
    final quality = batch.qualityLabel;
    final yieldAmount = batch.yieldAmount;
    final unit = batch.unit;
    final priceUnit = batch.priceUnit.isNotEmpty ? batch.priceUnit : unit;
    final totalSale = batch.totalSale;
    final paid = batch.paidAmount;
    final pending = batch.pendingAmount;
    // Web: `Number(b.sold_at_price) || (bYield > 0 ? bVal / bYield : 0)`
    final soldPrice = (batch.soldAtPrice != null && batch.soldAtPrice! > 0)
        ? batch.soldAtPrice!
        : (yieldAmount > 0 ? totalSale / yieldAmount : 0);

    // Web: 4px left border — green settled, amber partial, red unpaid.
    final accent = !isSold
        ? null
        : pending > 0
        ? (paid > 0 ? const Color(0xFFF59E0B) : const Color(0xFFEF4444))
        : const Color(0xFF10B981);

    return Obx(() {
      final isOpen = _expanded;
      return Container(
        decoration: accent == null
            ? AppStyle.decoration
            : BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border(
                  left: BorderSide(color: accent, width: 4),
                  top: const BorderSide(color: AppColors.border),
                  right: const BorderSide(color: AppColors.border),
                  bottom: const BorderSide(color: AppColors.border),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 6,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isSold)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF198754),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Batch #$batchNum$flushLabel - $quality',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8F9FA),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: const Color(0xFFDEE2E6),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.person_outline,
                                        size: 11,
                                        color: Color(0xFF212529),
                                      ),
                                      const SizedBox(width: 3),
                                      Flexible(
                                        child: Text(
                                          (batch.soldTo != null &&
                                                  batch.soldTo!.isNotEmpty)
                                              ? batch.soldTo!
                                              : 'Customer',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF212529),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              _paymentStatusBadge(pending, paid),
                            ],
                          ),
                        ),
                      ],
                    )
                  else
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFC107),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Batch #$batchNum$flushLabel - $quality',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF212529),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFECFDF5),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFF10B981)),
                          ),
                          child: const Text(
                            'Ready to Sell',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF10B981),
                            ),
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 8),
                  if (isSold) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${yieldAmount.toStringAsFixed(2)} $unit',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF5A6B7C),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Yield price: ₹${_formatPrice(batch.price)} / $priceUnit'
                                ' · Sale price: ₹${_formatPrice(soldPrice)} / $unit',
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFF7B8D99),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Total: ₹ ${_inr(totalSale)}',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A1A2E),
                              ),
                            ),
                            if (pending > 0)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Paid: ₹${_inr(paid)}',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF10B981),
                                      ),
                                    ),
                                    const Text(
                                      '  |  ',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFF7B8D99),
                                      ),
                                    ),
                                    Flexible(
                                      child: Text(
                                        'Pending: ₹${_inr(pending)}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFFDC3545),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                    if (pending > 0) ...[
                      const SizedBox(height: 8),
                      // Web: red "Customer Pending Due" strip.
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFDC3545)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.error,
                                    size: 14,
                                    color: Color(0xFFDC3545),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      'Customer Pending Due '
                                      '(${batch.soldTo ?? 'Customer'}):',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFFDC3545),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '₹ ${_inr(pending)}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFDC3545),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (batch.soldDate != null &&
                        batch.soldDate!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 12,
                            color: Color(0xFF7B8D99),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              'Settled on ${batch.soldDate} '
                              '(${batch.paymentMethod ?? 'Cash'})',
                              style: const TextStyle(
                                fontSize: 10.5,
                                color: Color(0xFF7B8D99),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ] else
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${yieldAmount.toStringAsFixed(2)} $unit'
                            ' @ ₹${_formatPrice(batch.price)} / $priceUnit',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF5A6B7C),
                            ),
                          ),
                        ),
                        Text(
                          '₹ ${_inr(totalSale)}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0D6EFD),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),

            if (!isSold && !widget.readOnly) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _setExpanded(!isOpen),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isOpen
                          ? const Color(0xFF198754)
                          : Colors.white,
                      foregroundColor: isOpen
                          ? Colors.white
                          : const Color(0xFF198754),
                      side: isOpen
                          ? null
                          : const BorderSide(color: Color(0xFF198754)),
                      elevation: 0,
                      minimumSize: const Size.fromHeight(38),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: Icon(
                      isOpen
                          ? Icons.keyboard_arrow_up
                          : Icons.shopping_cart_outlined,
                      size: 16,
                    ),
                    label: Text(
                      'Sell Batch #$batchNum$flushLabel '
                      '(${yieldAmount.toStringAsFixed(2)} $unit · $quality)',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],

            if (isOpen && !isSold && !widget.readOnly) ...[
              Container(
                margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF10B981)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.shopping_cart,
                          size: 14,
                          color: Color(0xFF10B981),
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            'Customer Sale: Batch #$batchNum$flushLabel ($quality)',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF10B981),
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () => _setExpanded(false),
                          child: const Padding(
                            padding: EdgeInsets.all(2),
                            child: Icon(
                              Icons.close,
                              size: 16,
                              color: Color(0xFF10B981),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Customer',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => _showQuickAddCustomerDialog(),
                          icon: const Icon(Icons.add, size: 15),
                          label: const Text('Quick Add'),
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF1D4ED8),
                            padding: EdgeInsets.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            textStyle: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Obx(() {
                      final ctrl = Get.find<CropProfileController>();
                      // Web getFarmerCustomerOptionsHtml(): "Name (contact)".
                      final labels = <String, String>{
                        'Direct Customer': 'Direct Customer (Walk-in)',
                        for (final c in ctrl.customers)
                          c.name: c.contactNumber.isNotEmpty
                              ? '${c.name} (${c.contactNumber})'
                              : c.name,
                      };
                      final customerNames = <String>[
                        'Direct Customer',
                        ...{for (final c in ctrl.customers) c.name},
                      ];
                      // Ensure current selection is in the list
                      if (!customerNames.contains(_selectedCustomer)) {
                        _selectedCustomer = 'Direct Customer';
                      }
                      return SearchableDropdown<String>(
                        value: _selectedCustomer,
                        displayItem: (v) => labels[v] ?? v,
                        items: customerNames
                            .map(
                              (name) => DropdownMenuItem(
                                value: name,
                                child: Text(
                                  labels[name] ?? name,
                                  style: const TextStyle(fontSize: 12),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            setState(() => _selectedCustomer = v);
                          }
                        },
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: const BorderSide(
                              color: Color(0xFFCBD5E1),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: const BorderSide(
                              color: Color(0xFFCBD5E1),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: const BorderSide(
                              color: Color(0xFFCBD5E1),
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                      );
                    }),
                    // Web toggleDirectCustomerFields(): only walk-ins need to
                    // identify themselves.
                    if (_selectedCustomer == 'Direct Customer') ...[
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _buildTextField(
                              label: 'Customer Name *',
                              controller: _directNameController,
                              hint: 'Customer name',
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildTextField(
                              label: 'Mobile Number *',
                              controller: _directPhoneController,
                              hint: '10 to 13 digits',
                              isPhone: true,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 8),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Quantity Sold (${batch.unit})',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 4),
                              TextField(
                                controller: _quantityController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                                decoration: InputDecoration(
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  fillColor: Colors.white,
                                  filled: true,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 2),
                              _quantityHint(),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Sale Price per $unit (₹)',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 4),
                              TextField(
                                controller: _priceController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                style: const TextStyle(fontSize: 12),
                                decoration: InputDecoration(
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  fillColor: Colors.white,
                                  filled: true,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _totalSaleField()),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Payment Method',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 4),
                              SearchableDropdown<String>(
                                value: _paymentMethod,
                                displayItem: (v) =>
                                    v == 'UPI' ? 'UPI / Digital' : v,
                                items: const [
                                  DropdownMenuItem(
                                    value: 'Cash',
                                    child: Text(
                                      'Cash',
                                      style: TextStyle(fontSize: 11),
                                    ),
                                  ),
                                  DropdownMenuItem(
                                    value: 'UPI',
                                    child: Text(
                                      'UPI / Digital',
                                      style: TextStyle(fontSize: 11),
                                    ),
                                  ),
                                  DropdownMenuItem(
                                    value: 'Bank Transfer',
                                    child: Text(
                                      'Bank Transfer',
                                      style: TextStyle(fontSize: 11),
                                    ),
                                  ),
                                  DropdownMenuItem(
                                    value: 'Cheque',
                                    child: Text(
                                      'Cheque',
                                      style: TextStyle(fontSize: 11),
                                    ),
                                  ),
                                ],
                                onChanged: (v) {
                                  if (v != null) {
                                    setState(() => _paymentMethod = v);
                                  }
                                },
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(6),
                                    borderSide: const BorderSide(
                                      color: Color(0xFFCBD5E1),
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(6),
                                    borderSide: const BorderSide(
                                      color: Color(0xFFCBD5E1),
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(6),
                                    borderSide: const BorderSide(
                                      color: Color(0xFFCBD5E1),
                                    ),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Payment Status',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 4),
                              SearchableDropdown<String>(
                                value: _paymentStatus,
                                displayItem: (v) => switch (v) {
                                  'Received' => 'Received (Full)',
                                  'Partial' => 'Partially Paid',
                                  _ => 'Pending / Credit',
                                },
                                items: const [
                                  DropdownMenuItem(
                                    value: 'Received',
                                    child: Text(
                                      'Payment Received (Full)',
                                      style: TextStyle(fontSize: 11),
                                    ),
                                  ),
                                  DropdownMenuItem(
                                    value: 'Partial',
                                    child: Text(
                                      'Partially Paid',
                                      style: TextStyle(fontSize: 11),
                                    ),
                                  ),
                                  DropdownMenuItem(
                                    value: 'Pending',
                                    child: Text(
                                      'Pending / Credit',
                                      style: TextStyle(fontSize: 11),
                                    ),
                                  ),
                                ],
                                onChanged: (v) {
                                  if (v != null) _onPaymentStatusChanged(v);
                                },
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(6),
                                    borderSide: const BorderSide(
                                      color: Color(0xFFCBD5E1),
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(6),
                                    borderSide: const BorderSide(
                                      color: Color(0xFFCBD5E1),
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(6),
                                    borderSide: const BorderSide(
                                      color: Color(0xFFCBD5E1),
                                    ),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Amount Paid (₹)',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 4),
                              TextField(
                                controller: _amountPaidController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                style: const TextStyle(fontSize: 12),
                                decoration: InputDecoration(
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  fillColor: Colors.white,
                                  filled: true,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 3),
                              _pendingHint(),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isSubmitting ? null : _recordSale,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF198754),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          minimumSize: const Size.fromHeight(38),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        icon: _isSubmitting
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.done_all, size: 16),
                        label: Text(
                          _isSubmitting
                              ? 'Processing Trade...'
                              : 'Record Sale for Batch #$batchNum & Settle',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    });
  }
}

// ── Private Helper Classes ──
class _TabInfo {
  final IconData icon;
  final String label;
  final int count;
  const _TabInfo(this.icon, this.label, this.count);
}
