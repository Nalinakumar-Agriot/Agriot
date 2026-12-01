import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/app_colors.dart';
import '../../../../../core/app_style.dart';
import '../../../../widgets/custom_app_bar.dart';
import '../../../../routes/app_routes.dart';
import '../../../../widgets/page_loading.dart';
import '../../../../widgets/searchable_dropdown.dart';
import '../../controller/smart_farming_guide_controller.dart';
import '../../model/guideline_model.dart';

class SmartFarmingGuideView extends StatelessWidget {
  final controller = Get.put(SmartFarmingGuideController());

  SmartFarmingGuideView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: const CustomAppBar(
      titleText: 'Smart Farming Guide',
      showBackButton: true,
    ),
    body: SafeArea(
      child: Column(
        children: [
          _buildCategoryDropdown(),
          const SizedBox(height: 8),
          Expanded(child: _buildGuidelinesList()),
        ],
      ),
    ),
  );

  Widget _buildCategoryDropdown() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),

    child: Obx(() {
      if (controller.isLoadingCategories.value) {
        return const SizedBox(
          height: 44,
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        );
      }
      return SearchableDropdown<String>(
        value: controller.selectedCategoryName.value,
        displayItem: (v) => v,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
          ),
        ),
        items: controller.categoryDropdownItems
            .map(
              (e) => DropdownMenuItem(
                value: e,
                child: Text(e, style: const TextStyle(fontSize: 13)),
              ),
            )
            .toList(),
        onChanged: (val) {
          if (val == null) return;
          if (val == 'All') {
            controller.selectCategory(0, 'All');
          } else {
            final cat = controller.categories.firstWhereOrNull(
              (c) => c.name == val,
            );
            if (cat != null) controller.selectCategory(cat.id, cat.name);
          }
        },
      );
    }),
  );

  Widget _buildGuidelinesList() => Obx(() {
    if (controller.isLoadingGuidelines.value) {
      return const PageLoading();
    }
    if (controller.guidelines.isEmpty) {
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
        ...controller.guidelines.map((g) => _buildArticleCard(g)),
        if (controller.hasMore)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Center(
              child: ElevatedButton(
                onPressed: controller.isLoadingMore.value
                    ? null
                    : () => controller.loadMore(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
                child: controller.isLoadingMore.value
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

  Widget _buildArticleCard(Guideline guideline) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    decoration: AppStyle.decoration,
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () =>
            Get.toNamed(Routes.guidelineDetail, arguments: guideline.id),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 5,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                guideline.title,
                                style: const TextStyle(
                                  color: Colors.black87,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            if (guideline.authorName.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withAlpha(50),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  guideline.authorName,
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 8,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          guideline.detailedContent,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 9,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 1),
                        child: Icon(
                          Icons.timer_outlined,
                          size: 10,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Text(
                        guideline.readTime,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Divider(color: Colors.grey.withAlpha(50), height: 1),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'AUTHOR:',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          guideline.authorName.isNotEmpty
                              ? guideline.authorName
                              : 'Unknown',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
