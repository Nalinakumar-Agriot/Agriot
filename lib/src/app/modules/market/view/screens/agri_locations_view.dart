import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/app_colors.dart';
import '../../../../routes/app_routes.dart';
import '../../../../widgets/empty_state_card.dart';
import '../../../../widgets/page_loading.dart';
import '../../../../widgets/custom_app_bar.dart';
import '../../controller/market_controller.dart';
import '../../model/agri_location_model.dart';
import '../widgets/agri_location_card.dart';
import '../widgets/agri_location_filters.dart';

class AgriLocationsView extends GetView<MarketController> {
  const AgriLocationsView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: const CustomAppBar(
      titleText: 'Agri Locations',
      showBackButton: true,
    ),
    body: SafeArea(
      child: Column(
        children: [
          AgriLocationFilters(controller: controller),
          const SizedBox(height: 8),
          Expanded(child: _buildListArea()),
        ],
      ),
    ),
    floatingActionButton: FloatingActionButton(
      onPressed: _openCreate,
      backgroundColor: AppColors.primary,
      child: const Icon(Icons.add, color: Colors.white),
    ),
  );

  Future<void> _openCreate() async {
    final result = await Get.toNamed(Routes.createAgriLocation);
    if (result is AgriLocation) controller.onLocationCreated(result);
  }

  Widget _buildListArea() => Obx(() {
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
              onPressed: controller.fetchAll,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }
    // Search / category refetch in flight with no results yet — keep the
    // loading state instead of flashing the empty card.
    if (controller.isFiltering.value && controller.locations.isEmpty) {
      return const PageLoading();
    }
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: controller.refreshLocations,
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          // Lazy loading: fetch the next page near the bottom.
          if (notification.metrics.axis == Axis.vertical) {
            final metrics = notification.metrics;
            if (metrics.pixels >= metrics.maxScrollExtent - 400) {
              controller.loadMore();
            }
          }
          return false;
        },
        child: _buildList(),
      ),
    );
  });

  Widget _buildList() {
    if (controller.locations.isEmpty) return _buildEmptyState();
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      itemCount:
          controller.locations.length +
          (controller.isLoadingMore.value ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == controller.locations.length) {
          return const Padding(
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
          );
        }
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AgriLocationCard(location: controller.locations[index]),
        );
      },
    );
  }

  Widget _buildEmptyState() => SingleChildScrollView(
    physics: const AlwaysScrollableScrollPhysics(),
    child: EmptyStateCard(
      icon: controller.hasActiveFilters
          ? Icons.filter_alt_off_outlined
          : Icons.place_outlined,
      screenName: controller.hasActiveFilters
          ? 'No locations match your filters'
          : 'No locations found',
      desctiption: controller.hasActiveFilters
          ? 'Try adjusting your search or category.'
          : 'No agri locations registered yet. Add your first location to get started.',
      actionName: controller.hasActiveFilters ? 'Clear Filters' : 'Add Location',
      onPressed: controller.hasActiveFilters
          ? controller.clearFilters
          : _openCreate,
    ),
  );
}
