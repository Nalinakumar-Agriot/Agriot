import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/app_colors.dart';
import '../../../../../core/app_style.dart';
import '../../../../routes/app_routes.dart';
import '../../../../service/utils/utils.dart';
import '../../../../widgets/empty_state_card.dart';
import '../../../../widgets/page_loading.dart';
import '../../../../widgets/safe_google_map.dart';
import '../../controller/forming_controller.dart';
import '../../model/crop_card_model.dart';
import '../../model/land.dart';

class FormingView extends GetView<FormingController> {
  const FormingView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    body: Obx(() {
      if (controller.isLoading.value && controller.lands.isEmpty) {
        return const PageLoading();
      }
      if (controller.error.isNotEmpty && controller.lands.isEmpty) {
        return _buildErrorState();
      }

      final displayLands = controller.lands;

      return RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: Colors.white,
        onRefresh: () => controller.fetchLands(isRefresh: true),
        child: Column(
          children: [
            SafeArea(bottom: false, child: _buildHeader()),
            if (controller.isSearchOpen.value) _buildSearchBar(),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: _buildQuickFilters()),
                const SizedBox(width: 8),
                Material(
                  color: AppColors.primary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    onTap: () {
                      SafeGoogleMap.quiesceAll();
                      Get.toNamed(Routes.landMapView);
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      child: Icon(
                        Icons.map_outlined,
                        size: 16,
                        color: AppColors.primary.withValues(alpha: 0.9),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
              ],
            ),
            Expanded(
              child: NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  // Lazy loading: fetch the next page near the bottom.
                  if (notification.metrics.axis == Axis.vertical) {
                    final metrics = notification.metrics;
                    if (metrics.pixels >= metrics.maxScrollExtent - 400) {
                      controller.loadMoreLands();
                    }
                  }
                  return false;
                },
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    if (displayLands.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child:
                            (controller.hasActiveFilters ||
                                controller.searchQuery.value.isNotEmpty)
                            ? _buildFilterEmptyState()
                            : _buildNoFarmsEmptyState(),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              if (index == displayLands.length) {
                                return const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 16),
                                  child: PageLoading(),
                                );
                              }
                              return _buildFarmCard(displayLands[index]);
                            },
                            childCount:
                                displayLands.length +
                                (controller.isLoadingMore.value ? 1 : 0),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }),

    floatingActionButton: FloatingActionButton(
      onPressed: () => Get.toNamed(
        Routes.addLand,
      )?.then((_) => controller.fetchLands(isRefresh: true)),
      backgroundColor: AppColors.primary,
      child: const Icon(Icons.add, color: Colors.white),
    ),
  );

  Widget _buildHeader() => Padding(
    padding: const EdgeInsets.only(right: 16, left: 16, bottom: 8),
    child: Row(
      children: [
        const Text(
          'Farm Overview',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const Spacer(),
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
  );

  Widget _buildSearchBar() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
    child: Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(15, 23, 42, 0.04),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: controller.searchController,
        autofocus: true,
        style: const TextStyle(
          fontSize: 14,
          color: Color(0xFF0F172A),
          fontWeight: FontWeight.w500,
        ),
        onChanged: controller.applyFilters,
        decoration: InputDecoration(
          hintText: 'Search by farm, crop, location...',
          hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
          prefixIcon: const Icon(
            Icons.search,
            color: Color(0xFF94A3B8),
            size: 20,
          ),
          suffixIcon: controller.searchQuery.value.isNotEmpty
              ? IconButton(
                  icon: const Icon(
                    Icons.close,
                    size: 18,
                    color: Color(0xFF94A3B8),
                  ),
                  onPressed: () {
                    controller.searchController.clear();
                    controller.applyFilters('');
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
        ),
      ),
    ),
  );

  Widget _buildQuickFilters() {
    final statuses = [null, 'Excellent', 'Good', 'Needs Attention'];
    return SizedBox(
      height: 35,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: statuses.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final status = statuses[index];
          final label = status ?? 'All Statuses';

          return Obx(() {
            final active = controller.selectedStatus.value == status;
            return InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => controller.setQuickStatus(status),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: active
                      ? AppColors.primary.withValues(alpha: 0.12)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: active ? AppColors.primary : const Color(0xFFE2E8F0),
                    width: active ? 1.4 : 1.0,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (status != null) ...[
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _getStatusDotColor(status),
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                        color: active
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          });
        },
      ),
    );
  }

  Color _getStatusDotColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'excellent':
        return const Color(0xFF16A34A);
      case 'good':
        return const Color(0xFF0284C7);
      case 'needs attention':
        return const Color(0xFFDC2626);
      default:
        return const Color(0xFF94A3B8);
    }
  }

  Widget _buildFarmCard(Land land) => Obx(() {
    final isExpanded = controller.isLandExpanded(land.id);

    final acreage = land.measurementValue;
    final usedAcreage = land.allocatedAcres;
    final remaining = (acreage - usedAcreage).clamp(0.0, acreage);
    final usedRatio = acreage > 0
        ? (usedAcreage / acreage).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: AppStyle.decoration,
      child: Column(
        children: [
          InkWell(
            onTap: () {
              Get.toNamed(Routes.farmProfile, arguments: land.id);
            },
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header Row (Avatar, ID, Status, Actions)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      // Container(
                                      //   padding: const EdgeInsets.symmetric(
                                      //     horizontal: 6,
                                      //     vertical: 2,
                                      //   ),
                                      //   decoration: BoxDecoration(
                                      //     color: const Color(0xFFF1F5F9),
                                      //     borderRadius: BorderRadius.circular(
                                      //       4,
                                      //     ),
                                      //   ),
                                      //   child: Text(
                                      //     'fld-${land.id.toString().padLeft(3, '0')}',
                                      //     style: const TextStyle(
                                      //       fontSize: 9.5,
                                      //       fontWeight: FontWeight.w700,
                                      //       color: Color(0xFF475569),
                                      //       letterSpacing: 0.3,
                                      //     ),
                                      //   ),
                                      // ),
                                      // const SizedBox(width: 6),
                                      _buildHealthBadge(land.healthIndicator),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          capitalizeFirstLetter(land.name),
                                          style: const TextStyle(
                                            fontSize: 15.5,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF0F172A),
                                            letterSpacing: -0.2,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 2),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.location_on_outlined,
                                        size: 13,
                                        color: AppColors.textSecondary,
                                      ),
                                      const SizedBox(width: 3),
                                      Expanded(
                                        child: Text(
                                          land.address.isNotEmpty
                                              ? land.address
                                              : (land.latitude != null &&
                                                    land.longitude != null)
                                              ? '${land.latitude}° N, ${land.longitude}° E'
                                              : 'Location not specified',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: AppColors.textSecondary,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            // Edit Button
                            InkWell(
                              borderRadius: BorderRadius.circular(6),
                              onTap: () =>
                                  Get.toNamed(
                                    Routes.addLand,
                                    arguments: {'landId': land.id},
                                  )?.then((r) {
                                    if (r == true) {
                                      controller.fetchLands(isRefresh: true);
                                    }
                                  }),
                              child: Container(
                                padding: const EdgeInsets.all(8),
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
                            const SizedBox(width: 6),
                            InkWell(
                              borderRadius: BorderRadius.circular(6),
                              onTap: () => controller.toggleLand(
                                land.id,
                                activate: land.isInactive,
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: land.isInactive
                                      ? AppColors.success.withValues(alpha: 0.1)
                                      : AppColors.textSecondary.withValues(
                                          alpha: 0.1,
                                        ),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Icon(
                                  land.isInactive
                                      ? Icons.play_circle_outline
                                      : Icons.pause_circle_outline,
                                  size: 15,
                                  color: land.isInactive
                                      ? AppColors.success
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            // Delete Button
                            if (land.canDelete)
                              InkWell(
                                borderRadius: BorderRadius.circular(6),
                                onTap: () => _showDeleteConfirmation(land),
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppColors.danger.withValues(
                                      alpha: 0.1,
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Icon(
                                    Icons.delete_outline,
                                    size: 15,
                                    color: AppColors.danger,
                                  ),
                                ),
                              ),
                          ],
                        ),

                        const SizedBox(height: 5),

                        // Metrics Row (Physical Area & Crop Segments)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFF1F5F9)),
                          ),
                          child: Column(
                            children: [
                              // Segmented Progress Bar (matching web line 72 segment-progress)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: Container(
                                  height: 7,
                                  width: double.infinity,
                                  color: const Color(0xFFE2E8F0),
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: FractionallySizedBox(
                                      widthFactor: usedRatio,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            colors: [
                                              AppColors.primary,
                                              Color(0xFF34D399),
                                            ],
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),

                              // Allocation Subtitle
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${usedAcreage.toStringAsFixed(1)} Ac Used (${(usedRatio * 100).toStringAsFixed(0)}%)',
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.info,
                                    ),
                                  ),
                                  Text(
                                    '${remaining.toStringAsFixed(1)} Ac Remaining',
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 8),

                        // Action Bar (Expand Toggle + Add Crop Button)
                        Row(
                          children: [
                            InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () => controller.toggleExpandLand(land.id),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 5,
                                  horizontal: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: isExpanded
                                      ? const Color(
                                          0xFFF5811F,
                                        ).withValues(alpha: 0.1)
                                      : const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      isExpanded ? 'Hide Crops' : 'View Crops',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: isExpanded
                                            ? AppColors.primary
                                            : const Color(0xFF475569),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    AnimatedRotation(
                                      turns: isExpanded ? 0.5 : 0,
                                      duration: const Duration(
                                        milliseconds: 200,
                                      ),
                                      child: Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        color: isExpanded
                                            ? AppColors.primary
                                            : const Color(0xFF475569),
                                        size: 18,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const Spacer(),
                            InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: land.isInactive
                                  ? null
                                  : () {
                                      Get.toNamed(
                                        Routes.createCropSplit,
                                        arguments: {
                                          'farmId': land.id,
                                          'unallocated': remaining,
                                          'totalArea': acreage,
                                          'allocated': usedAcreage,
                                        },
                                      )?.then((_) async {
                                        await controller.fetchLands();
                                        await controller.fetchFarmCropSplits(
                                          land.id,
                                        );
                                      });
                                    },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: land.isInactive
                                      ? AppColors.textSecondary.withValues(
                                          alpha: 0.45,
                                        )
                                      : AppColors.primary,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.add_circle_outline_rounded,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      'Add Crop',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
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

          // Collapsible Crop Splits Section
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Column(
              children: [
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                _buildCropSplits(land),
              ],
            ),
            crossFadeState: isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 220),
          ),
        ],
      ),
    );
  });

  Widget _buildHealthBadge(String? health) {
    Color bgColor;
    Color textColor;
    Color borderColor;
    String text;

    switch (health?.toLowerCase()) {
      case 'excellent':
        bgColor = const Color(0xFFF0FDF4);
        textColor = const Color(0xFF166534);
        borderColor = const Color(0xFF008236).withValues(alpha: 0.3);
        text = 'Excellent';
        break;
      case 'good':
        bgColor = const Color(0xFFF0FDF4);
        textColor = const Color(0xFF166534);
        borderColor = const Color(0xFF008236).withValues(alpha: 0.3);
        text = 'Good';
        break;
      case 'needs attention':
        bgColor = const Color(0xFFFFF1F2);
        textColor = const Color(0xFF991B1B);
        borderColor = const Color(0xFFC70036).withValues(alpha: 0.3);
        text = 'Needs Attention';
        break;
      default:
        bgColor = const Color(0xFFF1F5F9);
        textColor = const Color(0xFF64748B);
        borderColor = const Color(0xFFE2E8F0);
        text = 'Good';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: borderColor, width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(color: textColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCropSplits(Land land) {
    final isLoadingCrops = controller.loadingFarms.contains(land.id);
    final cropSplits = controller.getCropSplitsForFarm(land.id);

    if (isLoadingCrops) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primary,
            ),
          ),
        ),
      );
    }

    if (cropSplits.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFFE2E8F0),
              style: BorderStyle.solid,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.eco_outlined,
                size: 18,
                color: Color(0xFF94A3B8),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'No crop segments created yet.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              InkWell(
                onTap: () => controller.navigateToLandDetail(land.id),
                child: const Text(
                  'Allocate Acreage',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final visibleCrops = cropSplits.take(3).toList();
    final hasMoreCrops = cropSplits.length > visibleCrops.length;

    return Column(
      children: [
        ...visibleCrops.map((crop) => _buildCropItem(crop, land.id)),
        if (hasMoreCrops)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () =>
                    Get.toNamed(Routes.farmProfile, arguments: land.id),
                icon: const Icon(Icons.visibility_outlined, size: 16),
                label: Text('View all ${cropSplits.length} crops'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: BorderSide(
                    color: AppColors.primary.withValues(alpha: 0.35),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCropItem(CropCardModel crop, int landId) => InkWell(
    onTap: () {
      controller.navigateToCropProfile(landId, crop.id, crop.stage);
    },
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF8FAFC), width: 1)),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFDCFCE7),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Center(
              child: Icon(Icons.eco, color: Color(0xFF16A34A), size: 19),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  crop.name,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(
                      Icons.straighten_outlined,
                      size: 12,
                      color: Color(0xFF64748B),
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '${crop.acreage.toStringAsFixed(1)} Ac',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const Text(
                      ' · ',
                      style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                    ),
                    const Icon(
                      Icons.schedule_outlined,
                      size: 12,
                      color: Color(0xFF64748B),
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '${crop.totalScheduleCount} Days',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          _buildStageBadge(crop),
          const SizedBox(width: 6),
          const Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: Color(0xFF94A3B8),
          ),
        ],
      ),
    ),
  );

  Widget _buildStageBadge(CropCardModel crop) {
    final stage = crop.stage.isEmpty ? 'Active' : crop.stage;

    Color bgColor;
    Color textColor;

    switch (stage.toLowerCase()) {
      case 'sown':
        bgColor = const Color(0xFFE0F2FE);
        textColor = const Color(0xFF0284C7);
        break;
      case 'vegetative':
        bgColor = const Color(0xFFFEF3C7);
        textColor = const Color(0xFFD97706);
        break;
      case 'flowering':
        bgColor = const Color(0xFFEDE9FE);
        textColor = const Color(0xFF7C3AED);
        break;
      case 'yield':
        bgColor = const Color(0xFFDCFCE7);
        textColor = const Color(0xFF16A34A);
        break;
      case 'harvested':
        bgColor = const Color(0xFFF1F5F9);
        textColor = const Color(0xFF475569);
        break;
      case 'sold':
        bgColor = const Color(0xFFE2E8F0);
        textColor = const Color(0xFF1E293B);
        break;
      default:
        bgColor = const Color(0xFFF1F5F9);
        textColor = const Color(0xFF475569);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        stage,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }

  Widget _buildNoFarmsEmptyState() => EmptyStateCard(
    icon: Icons.eco,
    screenName: 'No Farm Lands Registered',
    desctiption:
        "You haven't added any farms yet.\nRegister your first farm land to get started with crop allocation and monitoring.",
    actionName: 'Add Your First Farm',
    onPressed: () => Get.toNamed(
      Routes.addLand,
    )?.then((_) => controller.fetchLands(isRefresh: true)),
  );

  Widget _buildFilterEmptyState() => EmptyStateCard(
    icon: Icons.search_off_rounded,
    screenName: 'No Matching Farms Found',
    desctiption: 'Try changing your search keywords or filter criteria.',
    actionName: 'Clear Filters',
    onPressed: controller.clearFilters,
  );

  Widget _buildErrorState() => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: 52,
            color: Color(0xFF94A3B8),
          ),
          const SizedBox(height: 14),
          const Text(
            'Unable to Load Farms',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            controller.error.value,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: () => controller.fetchLands(),
            icon: const Icon(Icons.refresh, size: 16, color: Colors.white),
            label: const Text('Retry', style: TextStyle(color: Colors.white)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  void _showDeleteConfirmation(Land land) {
    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: Color(0xFFEF4444),
              size: 24,
            ),
            SizedBox(width: 8),
            Text(
              'Delete Farm',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0F172A),
              ),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to delete "${land.name}"? This action cannot be undone and will remove all associated crops.',
          style: const TextStyle(
            fontSize: 13.5,
            color: Color(0xFF64748B),
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.deleteLand(land.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Delete Farm'),
          ),
        ],
      ),
    );
  }
}
