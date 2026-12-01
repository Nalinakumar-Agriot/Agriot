import 'package:argiot/src/app/modules/forming/model/consumption_model.dart';
import 'package:argiot/src/app/modules/forming/model/crew_task_model.dart';
import 'package:argiot/src/app/modules/forming/model/crop_split_model.dart';
import 'package:argiot/src/app/modules/forming/model/land.dart';
import 'package:argiot/src/app/modules/forming/model/transaction_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:table_calendar/table_calendar.dart';
import 'dart:math' show min, max;
import '../../../../../core/app_colors.dart';
import '../../../../../core/app_style.dart';
import '../../../../controller/module_enum.dart';
import '../../../../controller/module_management_controller.dart';
import '../../../../routes/app_routes.dart';
import '../../../../service/utils/utils.dart';
import '../../../../widgets/page_loading.dart';
import '../../../../widgets/safe_google_map.dart';
import '../../../../widgets/custom_app_bar.dart';
import '../../../task_management/model/task_model.dart';
import '../../../task_management/view/widgets/task_card.dart';
import '../../controller/land_detail_controller.dart';
import '../widgets/crop_status_toggle.dart';

class FarmProfileScreen extends GetView<LandDetailController> {
  const FarmProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: const CustomAppBar(titleText: 'Farm Details', showBackButton: true),
    body: Obx(() {
      if (controller.isLoading.value) {
        return const PageLoading();
      }
      if (controller.error.value.isNotEmpty) {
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
            'Something went wrong',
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
            onPressed: () => controller.fetchLandDetails(),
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
    final Land land = controller.landDetails.value;
    if (land.id == 0 && land.name.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.landscape_outlined,
              size: 56,
              color: AppColors.primary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 12),
            const Text(
              'No farm data available',
              style: TextStyle(fontSize: 15, color: AppColors.textSecondary),
            ),
          ],
        ),
      );
    }
    return Column(
      children: [
        _buildHeader(land),
        _buildTabBar(land),
        Expanded(child: _buildTabContent(land)),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // HEADER
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildHeader(Land land) => Container(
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
        padding: const EdgeInsets.fromLTRB(4, 4, 12, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row: back + title + actions
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  height: 36,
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
                      Text(
                        capitalizeFirstLetter(land.name),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          // _buildPill(
                          //   'fld-${land.id}',
                          //   Colors.white.withValues(alpha: 0.15),
                          //   Colors.white,
                          // ),
                          // const SizedBox(width: 6),
                          if (land.measurementValue > 0)
                            _buildPill(
                              '${land.measurementValue.toStringAsFixed(1)} ${land.measurementUnit}',
                              AppColors.primary.withValues(alpha: 0.25),
                              Colors.white,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _buildStatusBadge(land),
              ],
            ),
            // Location row
            Padding(
              padding: const EdgeInsets.only(left: 6, top: 6),
              child: GestureDetector(
                onTap: () {
                  if (land.latitude != null && land.longitude != null) {
                    controller.viewOnMap(land.latitude!, land.longitude!);
                  }
                },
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
                        land.locations.isNotEmpty
                            ? land.locations
                            : '${land.latitude ?? ""}, ${land.longitude ?? ""}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.white,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),

                    _buildHeaderAction(
                      Icons.map_outlined,
                      'View farm on map',
                      () {
                        SafeGoogleMap.quiesceAll();
                        Get.toNamed(
                          Routes.landMapView,
                          arguments: {'landId': land.id},
                        );
                      },
                      color: Colors.white,
                    ),
                    const SizedBox(width: 6),
                    _buildHeaderAction(
                      land.isInactive
                          ? Icons.lock_outline_rounded
                          : Icons.pause_circle_outline,
                      land.isInactive
                          ? 'Permanently inactive'
                          : 'Mark inactive',
                      land.isInactive
                          ? () {}
                          : () => controller.toggleLandStatus(
                        land.id,
                              activate: false,
                      ),
                      color: land.isInactive
                          ? AppColors.textSecondary
                          : Colors.white,
                      enabled: !land.isInactive,
                    ),
                    const SizedBox(width: 6),
                    if (land.canDelete)
                      _buildHeaderAction(
                        Icons.delete_outline_rounded,
                        'Delete',
                        () {
                          Get.dialog(
                            AlertDialog(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              title: const Text(
                                'Delete Farm',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              content: Text(
                                'Are you sure you want to delete "${land.name}"? This action cannot be undone.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: Get.back,
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Get.back();
                                    controller.deleteLandDetails(land.id);
                                  },
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.danger,
                                  ),
                                  child: const Text('Delete'),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _buildPill(String text, Color bg, Color fg) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      text,
      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: fg),
    ),
  );

  Widget _buildHeaderAction(
    IconData icon,
    String tooltip,
    VoidCallback onTap, {
    Color color = AppColors.danger,
    bool enabled = true,
  }) => Material(
    color: color.withValues(alpha: enabled ? 0.2 : 0.1),
    borderRadius: BorderRadius.circular(8),
    child: InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(icon, size: 16, color: color),
      ),
    ),
  );

  Widget _buildStatusBadge(Land land) {
    Color bgColor;
    String label;
    Color dotColor;
    if (land.lStatus == 2) {
      bgColor = const Color(0xFFFEE2E2);
      label = 'ATTENTION';
      dotColor = AppColors.danger;
    } else if (land.lStatus == 1) {
      bgColor = const Color(0xFFDCFCE7);
      label = 'EXCELLENT';
      dotColor = AppColors.primary;
    } else {
      bgColor = const Color(0xFFDBEAFE);
      label = 'GOOD';
      dotColor = AppColors.info;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: dotColor,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // TAB BAR
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildTabBar(Land land) {
    final tabs = [
      _TabInfo(
        Icons.eco_outlined,
        'Crops',
        controller.cropSplits.value.results.length,
      ),
      _TabInfo(Icons.checklist_rounded, 'Tasks', controller.tasks.value.count),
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
    ];
    return Container(
      color: AppColors.highlight,
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        children: [
          InkWell(
            onTap: () => controller.scrollTabBar(false),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 1),
              constraints: const BoxConstraints(),
              child: const Icon(Icons.chevron_left, color: Colors.white70),
            ),
          ),
          Expanded(
            child: Obx(() {
              // final moduleController = Get.find<ModuleManagementController>();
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
              padding: const EdgeInsets.symmetric(horizontal: 1),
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
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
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
                  value: 'tasks',
                  checked: controller.visibleDrawerTabs.contains('tasks'),
                  child: const Text('Tasks'),
                ),
                CheckedPopupMenuItem<String>(
                  value: 'consumption',
                  checked: controller.visibleDrawerTabs.contains('consumption'),
                  child: const Text('Consumption'),
                ),
                CheckedPopupMenuItem<String>(
                  value: 'expenses',
                  checked: controller.visibleDrawerTabs.contains('expenses'),
                  child: const Text('Expenses'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  AppModule _moduleForTab(int index) => switch (index) {
    0 => AppModule.farms,
    1 => AppModule.task,
    2 => AppModule.inventory,
    3 => AppModule.expenses,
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
                : Colors.white.withValues(alpha: 0.09),
            borderRadius: BorderRadius.circular(10),
            border: isActive
                ? null
                : Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                    width: 1.5,
                  ),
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
              //           : Colors.white.withValues(alpha: 0.2),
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
  Widget _buildTabContent(Land land) => Obx(() {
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
        return _buildTasksTab(land);
      case 2:
        return _buildConsumptionTab(land);
      case 3:
        return _buildExpensesTab(land);
      case 0:
      default:
        return _buildCropsTab(land);
    }
  });

  // ═══════════════════════════════════════════════════════════════════
  // TAB 0 · CROPS (Decoupled – no inline creation form)
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildCropsTab(Land land) => RefreshIndicator(
    onRefresh: controller.refreshData,
    color: AppColors.primary,
    child: Obx(() {
      final splits = controller.cropSplits.value.results;
      final activeCropCount = splits.where((split) {
        final stage = split.stage.toLowerCase();
        return stage != 'inactive' && stage != 'harvested' && stage != 'sold';
      }).length;

      final totalAcreage = splits.fold<double>(
        0,
        (sum, s) => sum + (s.stage.trim().toLowerCase() == 'inactive'
            ? 0
            : (double.tryParse(s.acreage) ?? 0)),
      );
      final farmArea = land.measurementValue;
      final unallocated = (farmArea - totalAcreage).clamp(
        0.0,
        farmArea.toDouble(),
      );
      final utilPercent = farmArea > 0
          ? (totalAcreage / farmArea).clamp(0.0, 1.0)
          : 0.0;

      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (land.isInactive) ...[
            _buildFarmReadOnlyNotice(),
            const SizedBox(height: 8),
          ],
          // ── Acreage Utilization Card ──
          Container(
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
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.pie_chart_rounded,
                        size: 12,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'ACREAGE UTILIZATION',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _buildAcreageStat(
                      'Total Area',
                      '${farmArea.toStringAsFixed(1)} Ac',
                      AppColors.textPrimary,
                    ),
                    const SizedBox(width: 16),
                    _buildAcreageStat(
                      'Allocated',
                      '${totalAcreage.toStringAsFixed(1)} Ac',
                      AppColors.info,
                    ),
                    const SizedBox(width: 16),
                    _buildAcreageStat(
                      'Available',
                      '${unallocated.toStringAsFixed(1)} Ac',
                      AppColors.green,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Segmented progress bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Stack(
                    children: [
                      Container(
                        height: 6,
                        width: double.infinity,
                        color: const Color(0xFFF0F0F0),
                      ),
                      FractionallySizedBox(
                        widthFactor: utilPercent,
                        child: Container(
                          height: 6,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [AppColors.primary, Color(0xFF34D399)],
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '${(utilPercent * 100).toStringAsFixed(0)}% utilized',
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // ── Farm Location Preview ──
          _buildLocationPreviewCard(land),
          const SizedBox(height: 8),

          // ── Section Title + Add Crop CTA ──
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Text(
                    'Planted Crops',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.success.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      '$activeCropCount Active',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppColors.success,
                      ),
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: land.isInactive
                    ? null
                    : () {
                        Get.toNamed(
                          Routes.createCropSplit,
                          arguments: {
                            'farmId': land.id,
                            'unallocated': unallocated,
                            'totalArea': farmArea,
                            'allocated': totalAcreage,
                          },
                        )?.then((_) {
                          controller.fetchCropSplits();
                          controller.fetchLandDetails(showLoading: false);
                        });
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: land.isInactive
                      ? AppColors.textSecondary.withValues(alpha: 0.35)
                      : AppColors.primary,
                  disabledBackgroundColor: AppColors.textSecondary.withValues(
                    alpha: 0.35,
                  ),
                  disabledForegroundColor: Colors.white,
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
                  'Add Crop',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // ── Crop Split Cards or Empty State ──
          if (splits.isEmpty)
            _buildEmptyState(
              icon: Icons.eco_outlined,
              title: land.isInactive
                  ? 'This farm is inactive'
                  : 'No crops planted yet',
              subtitle: land.isInactive
                  ? "Activate the farm first before creating a crop."
                  : 'Start by adding your first crop to this farm',
              buttonLabel: land.isInactive ? null : '+ Plant First Crop',
              onPressed: land.isInactive
                  ? null
                  : () {
                      Get.toNamed(
                        Routes.createCropSplit,
                        arguments: {
                          'farmId': land.id,
                          'unallocated': unallocated,
                          'totalArea': farmArea,
                          'allocated': totalAcreage,
                        },
                      )?.then((_) {
                        controller.fetchCropSplits();
                        controller.fetchLandDetails(showLoading: false);
                      });
                    },
            )
          else
            ...splits.map(
              (split) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _buildCropSplitCard(split, land.id),
              ),
            ),
          const SizedBox(height: 60),
        ],
      );
    }),
  );

  // ── Small map preview of the farm location (mirrors the crop
  //    profile location preview) ──
  Widget _buildLocationPreviewCard(Land land) {
    final farmPoints = _parseGeoPoints(land.geoMarks);
    final lat = double.tryParse(land.latitude ?? '');
    final lng = double.tryParse(land.longitude ?? '');
    final hasCenter = lat != null && lng != null;
    final hasLocation = farmPoints.isNotEmpty || hasCenter;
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
                      ? 'Farm location marked'
                      : 'No farm location marked',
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
                    // Dispose the preview map now so only one map platform
                    // view is alive when LandMapView creates its own map.
                    SafeGoogleMap.quiesceAll();
                    Get.toNamed(
                      Routes.landMapView,
                      arguments: {'landId': land.id},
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
                child: _buildLocationPreviewMap(land),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLocationPreviewMap(Land land) {
    final farmPoints = _parseGeoPoints(land.geoMarks);
    final lat = double.tryParse(land.latitude ?? '');
    final lng = double.tryParse(land.longitude ?? '');
    final center = (lat != null && lng != null) ? LatLng(lat, lng) : null;
    if (farmPoints.isEmpty && center == null) {
      return Container(
        color: const Color(0xFFF1F5F9),
        alignment: Alignment.center,
        child: const Text(
          'No location marked for this farm',
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      );
    }
    final target = farmPoints.isNotEmpty ? farmPoints.first : center!;
    return SafeGoogleMap(
      mapBuilder: (context, mapKey) => GoogleMap(
        key: mapKey,
        initialCameraPosition: CameraPosition(target: target, zoom: 16),
        mapType: MapType.satellite,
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
        },
        markers: {
          if (farmPoints.isNotEmpty)
            Marker(
              markerId: const MarkerId('farm_start'),
              position: farmPoints.first,
            )
          else if (center != null)
            Marker(markerId: const MarkerId('farm_center'), position: center),
        },
        onMapCreated: (mapController) {
          if (farmPoints.length < 2) return;
          final lats = farmPoints.map((p) => p.latitude).toList();
          final lngs = farmPoints.map((p) => p.longitude).toList();
          final southwest = LatLng(lats.reduce(min), lngs.reduce(min));
          final northeast = LatLng(lats.reduce(max), lngs.reduce(max));
          mapController.animateCamera(
            CameraUpdate.newLatLngBounds(
              LatLngBounds(southwest: southwest, northeast: northeast),
              40,
            ),
          );
        },
        myLocationEnabled: true,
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

  Widget _buildAcreageStat(String label, String value, Color color) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    ),
  );

  Widget _buildCropSplitCard(CropSplitModel split, int landId) {
    final progress = _stageProgress(split.stage);
    final isActive = split.stage.toLowerCase() != 'inactive';
    return GestureDetector(
      onTap: () {
        Get.toNamed(
          Routes.cropProfile,
          arguments: {
            'farmId': landId,
            'cropSplitId': split.id,
            'stage': split.stage,
          },
        )?.then((_) {
          controller.fetchCropSplits();
          controller.fetchLandDetails(showLoading: false);
        });
      },
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: isActive
            ? AppStyle.decoration
            : AppStyle.decoration.copyWith(color: const Color(0xFFF8FAFC)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: _stageColor(split.stage).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.eco,
                    size: 18,
                    color: _stageColor(split.stage),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        split.cropName,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          _buildPill(
                            '${split.acreage} Ac',
                            const Color(0xFFE2F4E9),
                            AppColors.primary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Start: ${split.startDate}',
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _stageColor(split.stage),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    split.stage,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Progress bar
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: const Color(0xFFF0F0F0),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _stageColor(split.stage),
                      ),
                      minHeight: 4,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${split.growthDuration} days',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 15,
              width: double.infinity,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.open_in_new_rounded,
                        size: 12,
                        color: AppColors.textSecondary,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'View details',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CropStatusToggle(
                        splitId: split.id,
                        isActive: isActive,
                        isLocked: !isActive && !split.canReactivate,
                        actionReasons: split.actionReasons,
                        controller: controller,
                      ),
                      const SizedBox(width: 4),
                      if (split.canDelete)
                        GestureDetector(
                          onTap: () => _confirmDeleteCropSplit(split),
                          child: const Icon(
                            Icons.delete_outline,
                            size: 16,
                            color: AppColors.danger,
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
    );
  }

  void _confirmDeleteCropSplit(CropSplitModel split) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete Crop Split',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text('Delete "${split.cropName}"? This cannot be undone.'),
        actions: [
          TextButton(onPressed: Get.back, child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Get.back();
              controller.deleteCropSplit(split.id);
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // TAB 1 · TASKS
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildTasksTab(Land land) => RefreshIndicator(
    onRefresh: controller.refreshData,
    color: AppColors.primary,
    child: Obx(() {
      final filtered = controller.filteredTasks;
      final currentFilter = controller.taskFilter.value;
      final isCalendar = controller.isCalendarView.value;

      return ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        children: [
          if (land.isInactive) ...[
            _buildFarmReadOnlyNotice(),
            const SizedBox(height: 8),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Farm Tasks ',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              ElevatedButton.icon(
                onPressed: land.isInactive
                    ? null
                    : () => Get.toNamed(
                        Routes.addCrewTask,
                        arguments: {'farmId': land.id},
                      )?.then((_) => controller.fetchTasks()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: land.isInactive
                      ? AppColors.textSecondary.withValues(alpha: 0.35)
                      : AppColors.primary,
                  disabledBackgroundColor: AppColors.textSecondary.withValues(
                    alpha: 0.35,
                  ),
                  disabledForegroundColor: Colors.white,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 4,
                  ),
                ),
                icon: const Icon(Icons.add, size: 16),
                label: const Text(
                  'Add Task',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // _buildTasksViewToggle(),
          // const SizedBox(height: 6),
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
          const SizedBox(height: 6),

          if (isCalendar)
            _buildCalendarSection(land)
          else if (filtered.isEmpty)
            _buildEmptyState(
              icon: Icons.checklist_rounded,
              title: currentFilter == 'All'
                  ? 'No tasks yet'
                  : 'No $currentFilter tasks',
              subtitle: 'Create tasks to organize farm operations',
            )
          else
            ..._buildGroupedTaskList(
              filtered,
              (task) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _buildTaskCard(task, land.id),
              ),
            ),

          if (!isCalendar && controller.tasks.value.hasMore)
            _buildLoadMoreButton(
              isLoading: controller.isLoadingMoreTasks.value,
              onPressed: controller.loadMoreTasks,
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

  Widget _buildCalendarSection(Land land) {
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
          )
        else
          ...selectedTasks.map(
            (task) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _buildTaskCard(task, land.id),
            ),
          ),
      ],
    );
  }

  bool _isInactiveCropTask(CrewTask task) {
    final splitId = task.associatedSplit;
    if (splitId == null) return false;
    return controller.cropSplits.value.results.any(
      (split) =>
          split.id == splitId && split.stage.trim().toLowerCase() == 'inactive',
    );
  }

  Widget _buildTaskCard(CrewTask task, int landId) {
    final cropInactive = _isInactiveCropTask(task);
    final readOnly = controller.landDetails.value.isInactive || cropInactive;
    return Container(
      padding: const EdgeInsets.all(10),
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.taskStatusColor(task.status)
                      .withValues(alpha: 0.12),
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
              maxLines: 2,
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
                    if (task.cropName != null)
                      _buildInfoRow('Crop', '${task.cropName}'),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInfoRow('Timeline', task.workTimeline),
                    const SizedBox(height: 4),
                    _buildInfoRow(
                      'Worker',
                      task.assignedWorkersNames?.isNotEmpty == true
                          ? task.assignedWorkersNames!.join(', ')
                          : (task.assignedWorkerName?.isNotEmpty == true
                                ? task.assignedWorkerName!
                                : 'Unassigned'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (cropInactive && !controller.landDetails.value.isInactive) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.textSecondary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(7),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.visibility_outlined,
                    size: 14,
                    color: AppColors.textSecondary,
                  ),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Linked crop is permanently inactive. This task is view-only.',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (!readOnly && task.status != "Completed") ...[
            const SizedBox(height: 10),
            Row(
              children: [
                if (task.status == 'Pending') ...[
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
                  TaskActionButton(
                    text: 'Start',
                    icon: Icons.play_arrow_rounded,
                    color: AppColors.info,
                    onTap: () async {
                      await controller.markTaskCompleted(
                        task.id,
                        'In Progress',
                      );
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
                const Spacer(),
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
  }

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
  Widget _buildConsumptionTab(Land land) => RefreshIndicator(
    onRefresh: controller.refreshData,
    color: AppColors.primary,
    child: Obx(() {
      final items = controller.consumptions.value.results;

      return ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        children: [
          if (land.isInactive) ...[
            _buildFarmReadOnlyNotice(),
            const SizedBox(height: 8),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Consumption Entries',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              ElevatedButton.icon(
                onPressed: land.isInactive
                    ? null
                    : () => Get.toNamed(
                        Routes.addConsumption,
                        arguments: land.id,
                      )?.then((_) => controller.fetchConsumption()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: land.isInactive
                      ? AppColors.textSecondary.withValues(alpha: 0.35)
                      : AppColors.primary,
                  disabledBackgroundColor: AppColors.textSecondary.withValues(
                    alpha: 0.35,
                  ),
                  disabledForegroundColor: Colors.white,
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
          const SizedBox(height: 12),
          if (items.isEmpty)
            _buildEmptyState(
              icon: Icons.inventory_2_outlined,
              title: 'No consumption logged',
              subtitle: 'Track resource usage by logging entries',
            )
          else
            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _buildConsumptionCard(item, land.id),
              ),
            ),
          if (controller.consumptions.value.hasMore)
            _buildLoadMoreButton(
              isLoading: controller.isLoadingMoreConsumptions.value,
              onPressed: controller.loadMoreConsumptions,
            ),
          const SizedBox(height: 60),
        ],
      );
    }),
  );

  Widget _buildConsumptionCard(Consumption item, int landId) => Container(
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
              '₹ ${item.amount}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.danger,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            _buildPill(
              item.activityType,
              const Color(0xFFF0F4FF),
              AppColors.info,
            ),
            const SizedBox(width: 6),
            Text(
              item.quantityMetric,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              item.createdAt,
              style: TextStyle(
                fontSize: 10,
                color: AppColors.textSecondary.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
      ],
    ),
  );

  // ═══════════════════════════════════════════════════════════════════
  // TAB 3 · EXPENSES
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildExpensesTab(Land land) => RefreshIndicator(
    onRefresh: controller.refreshData,
    color: AppColors.primary,
    child: Obx(() {
      final items = controller.transactions.value.results;

      return ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        children: [
          if (land.isInactive) ...[
            _buildFarmReadOnlyNotice(),
            const SizedBox(height: 8),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Expense Entries ',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              ElevatedButton.icon(
                onPressed: land.isInactive
                    ? null
                    : () => Get.toNamed(
                        Routes.managerAddExpense,
                        arguments: {'farmId': land.id},
                      )?.then((_) => controller.fetchTransactions()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: land.isInactive
                      ? AppColors.textSecondary.withValues(alpha: 0.35)
                      : AppColors.primary,
                  disabledBackgroundColor: AppColors.textSecondary.withValues(
                    alpha: 0.35,
                  ),
                  disabledForegroundColor: Colors.white,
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
          const SizedBox(height: 8),
          if (items.isEmpty)
            _buildEmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No expenses logged',
              subtitle: 'Track operational costs by adding expenses',
            )
          else
            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _buildExpenseCard(
                  item,
                  canEdit: !land.isInactive && item.isEditable,
                ),
              ),
            ),
          if (controller.transactions.value.hasMore)
            _buildLoadMoreButton(
              isLoading: controller.isLoadingMoreTransactions.value,
              onPressed: controller.loadMoreTransactions,
            ),
          const SizedBox(height: 60),
        ],
      );
    }),
  );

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
                  : 'Inactive farm or crop records are view-only',
              onPressed: canEdit
                  ? () async {
                      final updated = await Get.toNamed(
                        Routes.addExpense,
                        arguments: item,
                      );
                      if (updated == true) {
                        await controller.fetchTransactions();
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
        const SizedBox(height: 6),
        Row(
          children: [
            _buildPill(item.category, const Color(0xFFF0F4FF), AppColors.info),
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
      ],
    ),
  );

  Widget _buildFarmReadOnlyNotice() => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: AppColors.textSecondary.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(
        color: AppColors.textSecondary.withValues(alpha: 0.18),
      ),
    ),
    child: const Row(
      children: [
        Icon(
          Icons.visibility_outlined,
          size: 16,
          color: AppColors.textSecondary,
        ),
        SizedBox(width: 8),
        Expanded(
          child: Text(
            'This farm is permanently inactive and cannot be reactivated. '
            'Records are view-only.',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    ),
  );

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
        if (buttonLabel != null && onPressed != null) ...[
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            child: Text(
              buttonLabel,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
        ],
      ],
    ),
  );

  Widget _buildLoadMoreButton({
    required bool isLoading,
    required VoidCallback onPressed,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Center(
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.primary),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        ),
        child: isLoading
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              )
            : const Text(
                'Load More',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
      ),
    ),
  );

  // ── Stage Helpers ──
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
      case 'completed':
        return 1.0;
      default:
        return 0.0;
    }
  }
}

// ── Private Data Classes ──
class _TabInfo {
  final IconData icon;
  final String label;
  final int count;
  const _TabInfo(this.icon, this.label, this.count);
}
