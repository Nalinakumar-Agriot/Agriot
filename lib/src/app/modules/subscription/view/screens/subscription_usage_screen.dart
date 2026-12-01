import 'package:argiot/src/app/widgets/custom_app_bar.dart';
import 'package:argiot/src/app/modules/subscription/controller/subscription_controller.dart';
import 'package:argiot/src/app/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../widgets/page_loading.dart';

class SubscriptionUsageScreen extends StatelessWidget {
  const SubscriptionUsageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SubscriptionController>();

    return Scaffold(
      appBar: const CustomAppBar(titleText: 'current_subscription'),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const PageLoading();
        }

        if (controller.errorMessage.value.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(controller.errorMessage.value),
                ElevatedButton(
                  onPressed: controller.loadData,
                  child: const Text('retry'),
                ),
              ],
            ),
          );
        }

        final subscription = controller.currentSubscription.value;
        if (subscription == null) {
          return const Center(child: Text('no_usage_data'));
        }

        final currentPkg = controller.packages.value?.results.firstWhereOrNull(
          (p) => p.name == subscription.packageName,
        );

        return RefreshIndicator(
          onRefresh: controller.loadData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  elevation: 0,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        Text(
                          subscription.packageName,
                          style: Get.textTheme.titleLarge!.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subscription.subscriptionStatus,
                          style: TextStyle(
                            color: subscription.isActive
                                ? Colors.green
                                : Colors.red,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildUsageItem(
                          'land_limit',
                          subscription.maxLandLimit -
                              subscription.balanceLandLimit,
                          subscription.maxLandLimit,
                        ),
                        if (currentPkg != null) ...[
                          _buildUsageItem('crops_limit', 0, currentPkg.myCrop),
                          _buildUsageItem(
                            'manager_limit',
                            0,
                            currentPkg.myUsers,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: () =>
                          Get.toNamed(Routes.subscriptionPlans)?.then((result) {
                            if (result ?? false) {
                              Get.back(result: true);
                            }
                          }),
                      child: const Text('view_subscription_plans'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildUsageItem(String title, int used, dynamic total) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title),
        Text(total is int ? '${(total > used) ? total - used : 0}' : '$total'),
      ],
    ),
  );
}
