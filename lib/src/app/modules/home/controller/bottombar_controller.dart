import 'package:argiot/src/core/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../controller/module_enum.dart';
import '../../../controller/module_management_controller.dart';
import '../../dashboad/view/screens/dashboard_view.dart';
import '../../forming/view/screen/forming_page.dart';
import '../../sales/view/screens/sales_view.dart';
import '../../task_management/view/screens/task_management_view.dart';
import '../../expense/view/screens/expense_view.dart';

class BottomBarContoller extends GetxController {
  final ModuleManagementController module = Get.find();

  final RxInt selectedIndex = 0.obs;
  late final PageController pageController;
  RxList<Navigationscreen> get pages {
    final list = <Navigationscreen>[ 
        Navigationscreen(
          name: 'Dashboards',
          icon: AppIcons.homeSvg,
          screen: const DashboardView(),
        ),
      if (canShow(AppModule.farms))
        Navigationscreen(
          name: 'Forming',
          icon: AppIcons.treeSapling,
          screen: const FormingView(),
        ),
      if (canShow(AppModule.task))
        Navigationscreen(
          name: 'Task Management',
          icon: AppIcons.toDoAlt,
          screen: const TaskManagementView(),
        ),
      if (canShow(AppModule.sales))
        Navigationscreen(
          name: 'Sales',
          icon: AppIcons.salesSvg,
          screen: const SalesScreen(),
        ),
      if (canShow(AppModule.expenses))
        Navigationscreen(
          name: 'Expense',
          icon: AppIcons.expenseSvg,
          screen: const ExpenseView(),
        ),
    ];
    return list.obs;
  }

  @override
  void onInit() {
    super.onInit();
    pageController = PageController(initialPage: selectedIndex.value);
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }

  bool canShow(AppModule item) => module.canAccess(item);
}

class Navigationscreen {
  String name;
  String icon;
  Widget screen;
  Navigationscreen({
    required this.name,
    required this.icon,
    required this.screen,
  });
}
