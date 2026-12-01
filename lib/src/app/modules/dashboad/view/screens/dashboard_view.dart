import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/app_colors.dart';
import '../../../../controller/module_enum.dart';
import '../../../../controller/module_management_controller.dart';
import '../../../../controller/subscription_access_controller.dart';
import '../../../../routes/app_routes.dart';
import '../../../../widgets/page_loading.dart';
import '../../controller/dashboard_controller.dart';
import '../../model/dashboard_data.dart';
import '../widgets/hero_section.dart';
import '../widgets/kpi_cards.dart';
import '../widgets/subscription_expiry_card.dart';
import '../widgets/weather_section.dart';
import '../widgets/sales_analytics_section.dart';
import '../widgets/expense_analytics_section.dart';
import '../widgets/task_analytics_section.dart';
import '../widgets/mandi_price_section.dart';
import '../widgets/inventory_machinery_section.dart';
import '../widgets/workforce_section.dart';
import '../widgets/financials_section.dart';
import '../widgets/subscription_dashboard_alert_card.dart';
import '../../../subscription/model/subscription_alert_logic.dart';

class DashboardView extends GetView<DashboardController> {
  const DashboardView({super.key});

  ModuleManagementController get moduleController =>
      Get.find<ModuleManagementController>();

  /// One dashboard section: renders as soon as its backend group lands and
  /// stays hidden while that group is still loading.
  List<Widget>? _section({
    required String group,
    required bool visible,
    required DashboardData? data,
    required Widget Function(DashboardData data) builder,
    double spacing = 12,
    double skeletonHeight = 160,
  }) {
    if (!visible) return null;
    if (!controller.isGroupLoaded(group)) return null;
    if (data == null) return null;
    return [builder(data), SizedBox(height: spacing)];
  }

  List<Widget> _buildSubscriptionAlerts() {
    if (moduleController.isManager) return const [];

    final accessController = Get.find<SubscriptionAccessController>();
    final accessState = accessController.state.value;
    if (accessState == SubscriptionAccessState.required) {
      return [
        SubscriptionDashboardAlertCard(
          title: 'No active subscription',
          message:
              'No active paid plan was found. Your previous plan may have '
              'expired, or you have not subscribed yet. Subscribe or renew '
              'to continue creating records.',
          urgent: true,
          onViewPlans: () => Get.toNamed(Routes.subscriptionPlans),
        ),
        const SizedBox(height: 8),
      ];
    }

    if (accessState != SubscriptionAccessState.active) return const [];

    final alerts = <Widget>[];
    final daysRemaining = moduleController.subscriptionDaysRemaining;
    if (daysRemaining != null && expiresWithinFinalWeek(daysRemaining)) {
      alerts.add(
        SubscriptionExpiryCard(
          packageName: moduleController.subscription.value?.packageName ?? '-',
          daysRemaining: daysRemaining,
          expiryDate: moduleController.subscriptionExpiryDate ?? '-',
          onRenew: () => Get.toNamed(Routes.subscriptionPlans),
        ),
      );
      alerts.add(const SizedBox(height: 8));
    }

    final reachedLimits = reachedSubscriptionLimits(
      moduleController.subscription.value,
    );
    if (reachedLimits.isNotEmpty) {
      final resources = reachedLimits.join(', ');
      alerts.add(
        SubscriptionDashboardAlertCard(
          title: 'Plan limit reached',
          message:
              'Your plan has no remaining capacity for $resources. Upgrade '
              'your plan or manage existing resources to continue.',
          onViewPlans: () => Get.toNamed(Routes.subscriptionPlans),
        ),
      );
      alerts.add(const SizedBox(height: 8));
    }
    return alerts;
  }

  Future<void> _refreshDashboard() async {
    await controller.refreshData();
    await moduleController.refreshData();
    if (!moduleController.isManager) {
      await Get.find<SubscriptionAccessController>().checkSubscription();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    body: Obx(() {
      final data = controller.dashboardData.value;

      return RefreshIndicator(
        color: const Color(0xFF0F9D6C),
        backgroundColor: Colors.white,
        onRefresh: _refreshDashboard,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Dashboard',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),

                      InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => _showDashboardSections(context),
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: const Icon(
                            Icons.widgets_outlined,
                            color: Color(0xFF64748B),
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _buildTimelineFilter(),
                  const SizedBox(height: 8),
                ],
              ),
            ),
            if (data == null)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 50),
                child: PageLoading(),
              )
            else
              Expanded(
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate([
                          ..._buildSubscriptionAlerts(),
                          ...?_section(
                            group: 'overview',
                            visible: controller.isSectionVisible('hero'),
                            data: data,
                            skeletonHeight: 150,
                            builder: (d) => HeroSection(data: d),
                          ),
                          ...?_section(
                            group: 'overview',
                            spacing: 8,
                            skeletonHeight: 100,
                            visible:
                                controller.isSectionVisible('kpi_cards') &&
                                controller.bottomBarContoller.canShow( AppModule.farms),
                            data: data,
                            builder: (d) => KpiCards(data: d),
                          ),
                          ...?_section(
                            group: 'overview',
                            skeletonHeight: 100,
                            visible:
                                controller.isSectionVisible(
                                  'secondary_kpi_cards',
                                ) &&
                                controller.bottomBarContoller.canShow( AppModule.task),
                            data: data,
                            builder: (d) => SecondaryKpiCards(data: d),
                          ),
                          ...?_section(
                            group: 'overview',
                            skeletonHeight: 240,
                            visible: controller.isSectionVisible('weather'),
                            data: data,
                            builder: (d) => WeatherSection(data: d),
                          ),
                          ...?_section(
                            group: 'analytics',
                            skeletonHeight: 250,
                            visible:
                                controller.isSectionVisible(
                                  'sales_analytics',
                                ) &&
                                controller.bottomBarContoller.canShow( AppModule.sales),
                            data: data,
                            builder: (d) => SalesAnalyticsSection(data: d),
                          ),
                          ...?_section(
                            group: 'analytics',
                            skeletonHeight: 250,
                            visible:
                                controller.isSectionVisible(
                                  'expense_analytics',
                                ) &&
                                controller.bottomBarContoller.canShow( AppModule.expenses),
                            data: data,
                            builder: (d) => ExpenseAnalyticsSection(data: d),
                          ),
                          ...?_section(
                            group: 'analytics',
                            skeletonHeight: 260,
                            visible:
                                controller.isSectionVisible('task_analytics') &&
                                controller.bottomBarContoller.canShow( AppModule.task),
                            data: data,
                            builder: (d) => TaskAnalyticsSection(data: d),
                          ),
                          ...?_section(
                            group: 'market',
                            skeletonHeight: 200,
                            visible:
                                controller.isSectionVisible('market_prices') &&
                                controller.bottomBarContoller.canShow( AppModule.marketResourcesHub),
                            data: data,
                            builder: (d) => MandiPriceSection(data: d),
                          ),
                          ...?_section(
                            group: 'operations',
                            skeletonHeight: 240,
                            visible:
                                controller.isSectionVisible(
                                  'inventory_machinery',
                                ) &&
                                controller.bottomBarContoller.canShow( AppModule.inventory),
                            data: data,
                            builder: (d) => InventoryMachinerySection(data: d),
                          ),
                          ...?_section(
                            group: 'operations',
                            skeletonHeight: 220,
                            visible:
                                controller.isSectionVisible('workforce') &&
                                controller.bottomBarContoller.canShow( AppModule.employee),
                            data: data,
                            builder: (d) => WorkforceSection(data: d),
                          ),
                          ...?_section(
                            group: 'operations',
                            spacing: 0,
                            skeletonHeight: 300,
                            visible:
                                controller.isSectionVisible('financials') &&
                                controller.bottomBarContoller.canShow( AppModule.sales),
                            data: data,
                            builder: (d) => FinancialsSection(data: d),
                          ),
                        ]),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
    }),
  );

  Widget _buildTimelineFilter() => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: const Color(0xFFEFF6F2),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFFD8EBDD)),
    ),
    child: Obx(
      () => Row(
        children: ['This Week', 'This Month', 'This Year'].map((option) {
          final selected = controller.timeline.value == option;
          return Expanded(
            child: GestureDetector(
              onTap: () => controller.setTimeline(option),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: selected
                      ? const Color(0xFF0F9D6C)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  option,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    color: selected ? Colors.white : const Color(0xFF4B6356),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    ),
  );

  void _showDashboardSections(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => FractionallySizedBox(
        heightFactor: 0.75,
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 12, 12),
                child: Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Customize Dashboard',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Choose which sections appear on your dashboard.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      tooltip: 'Close',
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.separated(
                  itemCount: DashboardController.sectionLabels.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1, indent: 56),
                  itemBuilder: (context, index) {
                    final section = DashboardController.sectionLabels.entries
                        .elementAt(index);
                    return Obx(
                      () => CheckboxListTile(
                        value: controller.isSectionVisible(section.key),
                        title: Text(
                          section.value,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF334155),
                          ),
                        ),
                        activeColor: const Color(0xFF0F9D6C),
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                        ),
                        dense: true,
                        onChanged: (value) async {
                          if (value != null) {
                            await controller.setSectionVisibility(
                              section.key,
                              value,
                            );
                          }
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
