import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/app_colors.dart';
import '../../../../../core/app_images.dart';
import '../../../../controller/module_enum.dart';
import '../../../../routes/app_routes.dart';
import '../../controller/bottombar_controller.dart';

class SideMenu extends GetView<BottomBarContoller> {
  const SideMenu({super.key});

  @override
  Widget build(BuildContext context) {
    // List of menu items matching the screenshot with sub-modules for Employee Management
    // 'permission' maps to the canonical website permission string.
    final List<Map<String, dynamic>> menuItems = [
      {
        'title': 'Inventory ',
        'icon': Icons.opacity_rounded,
        'route': Routes.inventory,
        'permission': AppModule.inventory,
      },
      {
        'title': 'Sales',
        'icon': Icons.receipt_long_rounded,
        'permission':  AppModule.sales,
        'subItems': [
          {
            'title': 'Sales',
            'icon': Icons.shopping_cart_rounded,
            'route': Routes.tradeSales,
          },
          {
            'title': 'Customer',
            'icon': Icons.people_rounded,
            'route': Routes.tradeCustomer,
          },
          {
            'title': 'Outstanding',
            'icon': Icons.account_balance_wallet_rounded,
            'route': Routes.outstandingPayments,
          },
        ],
      },
      {
        'title': 'Expense',
        'icon': Icons.account_balance_wallet_rounded,
        'permission':  AppModule.expenses,
        'subItems': [
          {
            'title': 'Expense',
            'icon': Icons.receipt_long_rounded,
            'route': Routes.expense,
          },
          {
            'title': 'Vendor',
            'icon': Icons.store_rounded,
            'route': Routes.vendor,
          },
          {
            'title': 'Outstanding',
            'icon': Icons.account_balance_wallet_rounded,
            'route': Routes.expenseOutstanding,
          },
        ],
      },
      // {
      //   'title': 'Subscription',
      //   'icon': Icons.card_membership_rounded,
      //   'permission': 'Profile & Subscription',
      //   'subItems': [
      //     {
      //       'title': 'Subscription History',
      //       'icon': Icons.history_rounded,
      //       'route': Routes.subscriptionHistory,
      //     },
      //     {
      //       'title': 'Package List',
      //       'icon': Icons.inventory_2_rounded,
      //       'route': Routes.subscriptionPlans,
      //     },
      //   ],
      // },

      {
        'title': 'Employee',
        'icon': Icons.groups_rounded,
        'permission':  AppModule.employee,
        'subItems': [
          {
            'title': 'User',
            'icon': Icons.people_outline_rounded,
            'route': Routes.employeeManager,
          },
          {
            'title': 'Attendance',
            'icon': Icons.book_outlined,
            'route': Routes.monthlyLedger,
          },
          {
            'title': 'Payroll',
            'icon': Icons.payments_outlined,
            'route': Routes.payoutlistscreen,
          },
        ],
      },

      {
        'title': 'My Documents',
        'icon': Icons.folder_shared_rounded,
        'route': Routes.myDocuments,
        'permission':  AppModule.farms,
      },
      {
        'title': 'Market & Smart Resources Hub',
        'icon': Icons.storefront_rounded,
        'permission':  AppModule.marketResourcesHub,
        'subItems': [
          {
            'title': 'Market Prices',
            'icon': Icons.trending_up_rounded,
            'route': Routes.marketPrices,
          },
          {
            'title': 'Smart Farming Guide',
            'icon': Icons.menu_book_rounded,
            'route': Routes.smartFarmingGuide,
          },
          {
            'title': 'Trading Mandis',
            'icon': Icons.store_rounded,
            'route': Routes.tradingMandis,
          },
          {
            'title': 'Schedule Tracker',
            'icon': Icons.schedule_rounded,
            'route': Routes.scheduleTracker,
          },
          {
            'title': 'Agri Locations',
            'icon': Icons.location_on_rounded,
            'route': Routes.agriLocations,
          },
          {
            'title': 'On Demand Labour',
            'icon': Icons.engineering_rounded,
            'route': Routes.onDemandLabour,
          },
          {
            'title': 'Machinery Rentals',
            'icon': Icons.agriculture_rounded,
            'route': Routes.machineryRentals,
          },
        ],
      },
    ];

    return Drawer(
      backgroundColor: AppColors.white,
      width: 280,
      child: SafeArea(
        child: Column(
          children: [
            // Drawer Header with Logo and Collapse Icon
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Agriot WiFarm Logo Container
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Image.asset(
                      AppImages.logo,
                      height: 32,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => const Text(
                        'Agriot WiFarm',
                        style: TextStyle(
                          color: AppColors.background,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  // Collapse / Close Menu Icon
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: IconButton(
                      constraints: const BoxConstraints(
                        minWidth: 40,
                        minHeight: 40,
                      ),
                      padding: EdgeInsets.zero,
                      icon: const Icon(
                        Icons.first_page_rounded,
                        color: AppColors.primary,
                        size: 24,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ],
              ),
            ),

            // Menu Items List
            Expanded(
              child: Obx(() {
                final List<Map<String, dynamic>> visibleItems = menuItems
                    .where((e)=>controller.canShow(e["permission"]))
                    .toList();
                return ListView.builder(
                  itemCount: visibleItems.length,
                  padding: const EdgeInsets.only(bottom: 24),
                  itemBuilder: (context, index) {
                    final item = visibleItems[index];
                    final String title = item['title'];
                    final IconData icon = item['icon'];

                    // Check if it is a collapsible sub-menu item
                    if (item.containsKey('subItems')) {
                      final List<Map<String, dynamic>> subItems =
                          List<Map<String, dynamic>>.from(item['subItems']);

                      return ExpandableMenuItem(
                        title: title,
                        icon: icon,
                        subItems: subItems,

                        onSubTap: (route, subTitle) => {
                          Navigator.of(context).pop(),
                          Get.toNamed(route),
                        },
                      );
                    }

                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      child: InkWell(
                        onTap: () {
  final String? route = item['route'];

  if (route != null && route.isNotEmpty) {
    Navigator.of(context).pop(); // Close drawer
    Get.toNamed(route);          // Navigate to screen
  }
},
                        borderRadius: BorderRadius.circular(12),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.transparent,
                              width: 1.5,
                            ),
                            color: Colors.transparent,
                          ),
                          child: Row(
                            children: [
                              Icon(icon, color: Colors.blueGrey, size: 22),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  title,
                                  style: const TextStyle(
                                    color: Colors.blueGrey,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class ExpandableMenuItem extends StatefulWidget {
  final String title;
  final IconData icon;
  final List<Map<String, dynamic>> subItems;
  final Function(String, String) onSubTap;

  const ExpandableMenuItem({
    super.key,
    required this.title,
    required this.icon,
    required this.subItems,
    required this.onSubTap,
  });

  @override
  State<ExpandableMenuItem> createState() => _ExpandableMenuItemState();
}

class _ExpandableMenuItemState extends State<ExpandableMenuItem> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      // Main expandable parent tile
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: InkWell(
          onTap: () {
            setState(() {
              _isExpanded = !_isExpanded;
            });
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.transparent,
              border: Border.all(color: Colors.transparent, width: 1.5),
            ),
            child: Row(
              children: [
                Icon(widget.icon, color: Colors.blueGrey, size: 22),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    widget.title,
                    style: const TextStyle(
                      color: Colors.blueGrey,
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                    ),
                  ),
                ),
                Icon(
                  _isExpanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: Colors.blueGrey,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),

      // Animated Sub-items List
      AnimatedCrossFade(
        firstChild: const SizedBox.shrink(),
        secondChild: Padding(
          padding: const EdgeInsets.only(left: 20, top: 2, bottom: 6),
          child: Column(
            children: widget.subItems.map((sub) {
              final String subTitle = sub['title'];
              final IconData subIcon = sub['icon'];
              final String subRoute = sub['route'];

              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 2,
                ),
                child: InkWell(
                  onTap: () => widget.onSubTap(subRoute, subTitle),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.transparent,
                    ),
                    child: Row(
                      children: [
                        Icon(subIcon, color: Colors.blueGrey, size: 18),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            subTitle,
                            style: const TextStyle(
                              color: Colors.blueGrey,
                              fontWeight: FontWeight.w500,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        crossFadeState: _isExpanded
            ? CrossFadeState.showSecond
            : CrossFadeState.showFirst,
        duration: const Duration(milliseconds: 200),
      ),
    ],
  );
}
