import 'package:argiot/src/app/modules/dashboad/controller/dashboard_controller.dart';
import 'package:argiot/src/app/modules/dashboad/repository/dashboard_repository.dart'; 
import 'package:argiot/src/app/modules/expense/controller/expense_controller.dart'; 
import 'package:argiot/src/app/modules/forming/controller/forming_controller.dart';
import 'package:argiot/src/app/modules/forming/controller/land_detail_controller.dart';
import 'package:argiot/src/app/modules/forming/repository/forming_repository.dart'; 
import 'package:argiot/src/app/modules/sales/controller/sales_list_controller.dart';
import 'package:argiot/src/app/modules/task_management/controller/task_management_controller.dart';
import 'package:get/get.dart';
import '../controller/bottombar_controller.dart';

class HomeBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => BottomBarContoller());
    Get.lazyPut(() => DashboardRepository());
    Get.lazyPut(() => DashboardController());
    Get.lazyPut<FormingRepository>(() => FormingRepository());
    Get.lazyPut<FormingController>(() => FormingController());
    Get.lazyPut<LandDetailController>(() => LandDetailController()); 
     
    Get.lazyPut<SalesListController>(() => SalesListController());
    // Bottom-bar tab controllers: re-registered on every /home push so they
    // are never left unregistered after a logout/login stack rebuild.
    Get.lazyPut<TaskManagementController>(() => TaskManagementController());
    Get.lazyPut<ExpenseController>(() => ExpenseController());
  }
}
