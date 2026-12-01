import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/app_colors.dart';
import '../../../../routes/app_routes.dart';
import '../../../../widgets/page_loading.dart';
import '../../../../widgets/searchable_dropdown.dart';
import '../../../../widgets/custom_app_bar.dart';
import '../../../smart_farming_guide/controller/smart_farming_guide_controller.dart';
import '../../../smart_farming_guide/model/guideline_model.dart';
import '../../controller/blueprint_controller.dart';
import '../../model/blueprint_model.dart';

class ScheduleTrackerView extends StatelessWidget {
  final controller = Get.put(BlueprintController());
  final guideController = Get.put(SmartFarmingGuideController());

  ScheduleTrackerView({super.key});

  Color _categoryColor(String type) {
    switch (type.toLowerCase()) {
      case 'land preparation':
        return const Color(0xFF2563EB);
      case 'seed selection':
        return const Color(0xFF16A34A);
      case 'seed sowing':
        return const Color(0xFF7C3AED);
      case 'irrigation':
        return const Color(0xFF0891B2);
      case 'fertilizer application':
        return const Color(0xFFEA580C);
      case 'seed treatment':
        return const Color(0xFF7C3AED);
      default:
        return const Color(0xFF6B7280);
    }
  }

  Color _categoryBg(String type) {
    switch (type.toLowerCase()) {
      case 'land preparation':
        return const Color(0xFFEFF6FF);
      case 'seed selection':
        return const Color(0xFFDCFCE7);
      case 'seed sowing':
        return const Color(0xFFF3E8FF);
      case 'irrigation':
        return const Color(0xFFECFEFF);
      case 'fertilizer application':
        return const Color(0xFFFFF7ED);
      case 'seed treatment':
        return const Color(0xFFF3E8FF);
      default:
        return const Color(0xFFF3F4F6);
    }
  }

  Color _priorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return const Color(0xFFDC2626);
      case 'medium':
        return const Color(0xFFEA580C);
      default:
        return const Color(0xFF6B7280);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: const CustomAppBar(
      titleText: 'Schedule Tracker',
      showBackButton: true,
    ),
    body: SafeArea(
      child: Obx(() {
        if (controller.isLoading.value) {
          return const PageLoading();
        }
        if (controller.error.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  controller.error.value,
                  style: const TextStyle(color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => controller.fetchBlueprints(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }
        return _buildContent();
      }),
    ),
  );

  Widget _buildContent() => Column(
    children: [
      _buildSubToggle(),
      Expanded(
        child: Obx(
          () => controller.subTab.value == 0
              ? _buildSchedulerTab()
              : _buildGuideTab(),
        ),
      ),
    ],
  );

  /// Website parity: Crop Blueprints & Scheduler | Smart Farming Guide.
  Widget _buildSubToggle() => Container(
    padding: const EdgeInsets.fromLTRB(16, 5, 16, 5),
    child: Obx(() {
      final tab = controller.subTab.value;
      return Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 201, 204, 209),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            _toggleButton(0, 'Crop Blueprints & Scheduler', tab),
            const SizedBox(width: 6),
            _toggleButton(1, 'Smart Farming Guide', tab),
          ],
        ),
      );
    }),
  );

  Widget _toggleButton(int index, String label, int currentTab) {
    final isSelected = currentTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => controller.subTab.value = index,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: isSelected ? AppColors.textPrimary : Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // Scheduler sub-tab (blueprints search + priority filter + timeline)
  // ─────────────────────────────────────────────
  Widget _buildSchedulerTab() => Column(
    children: [
      _buildSchedulerFilters(),
      SizedBox(
        height: 90,
        child: Obx(() {
          final blueprints = controller.filteredBlueprints;
          final selectedId = controller.selectedBlueprint.id;
          if (blueprints.isEmpty) {
            return const Center(
              child: Text(
                'No blueprints match your search.',
                style: TextStyle(color: Colors.blueGrey, fontSize: 13),
              ),
            );
          }
          return ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
            itemCount: blueprints.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) => _buildCropChip(
              blueprints[index],
              blueprints[index].id == selectedId,
              () => controller.selectBlueprint(blueprints[index]),
            ),
          );
        }),
      ),
      Obx(() {
        final loadingMore = controller.isLoadingMore.value;
        if (!controller.hasMore) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Center(
            child: TextButton.icon(
              onPressed: loadingMore ? null : () => controller.loadMore(),
              icon: loadingMore
                  ? const SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.expand_more, size: 16),
              label: const Text('Load More'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        );
      }),
      const Divider(height: 1, color: Color(0xFFE5E7EB)),
      Expanded(child: _buildTaskTimeline()),
    ],
  );

  Widget _buildSchedulerFilters() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 5, 16, 3),
    child: Row(
      children: [
        Expanded(
          child: TextField(
            onChanged: (val) => controller.searchQuery.value = val,
            style: const TextStyle(fontSize: 13, color: Color(0xFF1F2937)),
            decoration: InputDecoration(
              hintText: 'Search crops...',
              hintStyle: const TextStyle(
                color: Color(0xFF9CA3AF),
                fontSize: 13,
              ),
              prefixIcon: const Icon(
                Icons.search,
                color: Color(0xFF9CA3AF),
                size: 18,
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _buildCropChip(Blueprint bp, bool isSelected, VoidCallback onTap) =>
      InkWell(
        onTap: onTap,
        child: Container(
          width: 140,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFFFF7ED) : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFFFDBA74)
                  : const Color(0xFFE5E7EB),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                bp.cropName,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: isSelected
                      ? const Color(0xFFEA580C)
                      : const Color(0xFF111827),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                '${bp.cultivationSeason} • ${bp.lifecycle}',
                style: TextStyle(
                  fontSize: 10,
                  color: isSelected
                      ? const Color(0xFFEA580C)
                      : const Color(0xFF6B7280),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${bp.chores} chores',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? const Color(0xFFEA580C)
                      : const Color(0xFF9CA3AF),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _buildTaskTimeline() => Obx(() {
    final bp = controller.selectedBlueprint;
    final stages = controller.filteredStages;
    return Container(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Blueprint: ${bp.cropName}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF7ED),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        bp.cropType,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFEA580C),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${bp.yieldCycleDays} Days lifecycle',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const Divider(height: 1, color: Color(0xFFE5E7EB)),
          Expanded(
            child: stages.isEmpty
                ? const Center(
                    child: Text(
                      'No chores scheduled for this crop.',
                      style: TextStyle(color: Colors.blueGrey, fontSize: 13),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    itemCount: stages.length,
                    itemBuilder: (context, index) =>
                        _buildTaskCard(stages[index]),
                  ),
          ),
        ],
      ),
    );
  });

  Widget _buildTaskCard(Stage stage) => Container(
    padding: const EdgeInsets.all(12),
    margin: const EdgeInsets.only(bottom: 8),
    decoration: BoxDecoration(
      color: const Color(0xFFFAFAFA),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: const Color(0xFFE5E7EB)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF7ED),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            'Day ${stage.dayOffset}',
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Color(0xFFEA580C),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 6,
                runSpacing: 4,
                children: [
                  Text(
                    stage.milestoneTitle,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF111827),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: _categoryBg(stage.activityType),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      stage.activityType,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: _categoryColor(stage.activityType),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: _categoryColor(stage.activityType).withAlpha(20),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      stage.priorityLevel,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: _priorityColor(stage.priorityLevel),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Planting Date + ${stage.dayOffset} days',
                style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  // ─────────────────────────────────────────────
  // Smart Farming Guide sub-tab (search + category + cards)
  // ─────────────────────────────────────────────
  Widget _buildGuideTab() => Column(
    children: [
      _buildGuideHeader(),
      Expanded(child: _buildGuidelinesList()),
    ],
  );

  Widget _buildGuideHeader() => Container(
    padding: const EdgeInsets.fromLTRB(16, 6, 16, 5),
    child: Column(
      children: [
        TextField(
          onChanged: (val) => guideController.searchQuery.value = val,
          style: const TextStyle(fontSize: 13, color: Color(0xFF1F2937)),
          decoration: InputDecoration(
            hintText: 'Search guidelines...',
            hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
            prefixIcon: const Icon(
              Icons.search,
              color: Color(0xFF9CA3AF),
              size: 18,
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.5,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Obx(() {
          if (guideController.isLoadingCategories.value) {
            return const SizedBox(
              height: 36,
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            );
          }
          return SearchableDropdown<String>(
            value: guideController.selectedCategoryName.value,
            displayItem: (v) => v,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 1.5,
                ),
              ),
            ),
            items: guideController.categoryDropdownItems
                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                .toList(),
            onChanged: (val) {
              if (val == null) return;
              if (val == 'All') {
                guideController.selectCategory(0, 'All');
              } else {
                final cat = guideController.categories.firstWhereOrNull(
                  (c) => c.name == val,
                );
                if (cat != null) {
                  guideController.selectCategory(cat.id, cat.name);
                }
              }
            },
          );
        }),
      ],
    ),
  );

  Widget _buildGuidelinesList() => Obx(() {
    if (guideController.isLoadingGuidelines.value) {
      return const PageLoading();
    }
    final guidelines = guideController.filteredGuidelines;
    if (guidelines.isEmpty) {
      return const Center(
        child: Text(
          'No guidelines found',
          style: TextStyle(color: Color(0xFF7B8D99)),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      children: [
        ...guidelines.map((g) => _buildGuideCard(g)),
        if (guideController.hasMore)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Center(
              child: ElevatedButton(
                onPressed: guideController.isLoadingMore.value
                    ? null
                    : () => guideController.loadMore(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
                child: guideController.isLoadingMore.value
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      )
                    : const Text('Load More'),
              ),
            ),
          ),
        const SizedBox(height: 40),
      ],
    );
  });

  Widget _buildGuideCard(Guideline guideline) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFFE5E7EB)),
    ),
    child: InkWell(
      onTap: () => Get.toNamed(Routes.guidelineDetail, arguments: guideline.id),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  guideline.title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF111827),
                  ),
                ),
              ),
              if (guideline.authorName.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    guideline.authorName,
                    style: const TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            guideline.detailedContent,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF6B7280),
              height: 1.4,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.timer_outlined,
                size: 12,
                color: AppColors.primary,
              ),
              const SizedBox(width: 3),
              Text(
                guideline.readTime,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF6B7280),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
