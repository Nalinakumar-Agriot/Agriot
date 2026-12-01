import 'package:argiot/src/core/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:argiot/src/app/modules/subscription/controller/subscription_controller.dart';
import 'package:argiot/src/app/modules/subscription/view/widgets/subscription_history_item.dart';
import 'package:argiot/src/app/widgets/custom_app_bar.dart';
import '../../../../widgets/page_loading.dart';
import '../../model/subscription_model.dart';

class SubscriptionHistoryScreen extends GetView<SubscriptionController> {
  const SubscriptionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: const CustomAppBar(
      titleText: 'Subscription History',
      showBackButton: true,
    ),
    body: Obx(() {
      if (controller.isLoading.value) {
        return const PageLoading();
      }

      return RefreshIndicator(
        onRefresh: controller.loadData,
        child: NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification.metrics.pixels >=
                notification.metrics.maxScrollExtent - 400) {
              controller.loadMoreHistory();
            }
            return false;
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Obx(() {
                  final subscription = controller.currentSubscription.value;
                  if (subscription == null) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _buildActivePlanCard(
                      subscription,
                      subscription.balanceLandLimit,
                      subscription.maxLandLimit,
                    ),
                  );
                }),
                Obx(() {
                  final items = controller.historyItems;
                  if (items.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Text(
                          'No subscription history found',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF6D7A72),
                          ),
                        ),
                      ),
                    );
                  }
                  return Column(
                    children: [
                      for (var i = 0; i < items.length; i++)
                        Padding(
                          padding: EdgeInsets.only(
                            bottom: i < items.length - 1 ? 8 : 0,
                          ),
                          child: SubscriptionHistoryItem(entry: items[i]),
                        ),
                      if (controller.historyLoadingMore.value)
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
                }),
              ],
            ),
          ),
        ),
      );
    }),
  );
  Widget _buildActivePlanCard(
    SubscriptionModel pkg,
    int balanceLand,
    int maxLand,
  ) {
    final unlimited = pkg.landLimitUnlimited;
    final usedLand = (maxLand - balanceLand).clamp(0, maxLand);
    final ratio = !unlimited && maxLand > 0 ? (usedLand / maxLand) : 0.0;
    final statusColor = pkg.isActive
        ? AppColors.tertiary
        : pkg.isPaymentPending
        ? AppColors.warning
        : AppColors.white;

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.deepGreen,
            AppColors.darkGreen,
            AppColors.midGreen,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGreen.withValues(alpha: 0.24),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -50,
            top: -70,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: -30,
            bottom: -60,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PACKAGE',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                              color: AppColors.white.withValues(alpha: 0.6),
                            ),
                          ),
                          Text(
                            pkg.packageName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '₹${(pkg.amountPaid > 0 ? pkg.amountPaid : pkg.packagePrice).toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.tertiary,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Padding(
                                padding: const EdgeInsets.only(bottom: 3),
                                child: Text(
                                  '/ ${pkg.billingCycleLabel}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.white.withValues(
                                      alpha: 0.7,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: AppColors.white.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            pkg.isActive
                                ? Icons.verified_rounded
                                : pkg.isPaymentPending
                                ? Icons.pending_actions
                                : Icons.info_outline,
                            size: 14,
                            color: statusColor,
                          ),
                          SizedBox(width: 5),
                          Text(
                            pkg.displayStatus,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: statusColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'FARMS USED',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                        color: AppColors.white,
                      ),
                    ),
                    Text(
                      unlimited
                          ? 'Unlimited'
                          : '$usedLand / $maxLand',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.white.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: unlimited ? null : ratio.clamp(0.0, 1.0),
                    backgroundColor: AppColors.white.withValues(alpha: 0.15),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.tertiary,
                    ),
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildPlanStat(
                      'Land Limit',
                      unlimited ? 'Unlimited' : pkg.maxLandLimit.toString(),
                    ),
                    _buildPlanStatDivider(),
                    _buildPlanStat('Crop Limit', pkg.maxCropLimit),
                    _buildPlanStatDivider(),
                    _buildPlanStat('User Limit', pkg.maxUserLimit),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanStat(String label, String value) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: AppColors.white.withValues(alpha: 0.6),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.white,
          ),
        ),
      ],
    ),
  );

  Widget _buildPlanStatDivider() => Container(
    width: 1,
    height: 30,
    margin: const EdgeInsets.symmetric(horizontal: 12),
    color: AppColors.white.withValues(alpha: 0.18),
  );
}
