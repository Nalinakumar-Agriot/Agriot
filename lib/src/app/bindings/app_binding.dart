import 'package:argiot/src/app/controller/storage_service.dart';
import 'package:argiot/src/app/controller/subscription_access_controller.dart';
import 'package:argiot/src/app/modules/auth/repository/auth_repository.dart';
import 'package:argiot/src/app/modules/expense/bindings/expense_binding.dart';
import 'package:argiot/src/app/modules/inventory/bindings/inventory_binding.dart';
import 'package:argiot/src/app/modules/manager/binding/employee_binding.dart'; 
import 'package:argiot/src/app/modules/task_management/bindings/task_management_binding.dart';
import 'package:argiot/src/app/service/http/http_service.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart'; 
import '../controller/app_controller.dart';
import '../controller/module_management_controller.dart';

class AppBinding implements Bindings {
  @override
  void dependencies() {
    Get.put(AppDataController(), permanent: true);
    Get.put(GetStorage(), permanent: true);
    Get.put(GetConnect(), permanent: true);

    //Service
    // Get.put(NetworkController(), permanent: true);
    Get.lazyPut(() => StorageService(), fenix: true);
    Get.lazyPut(() => HttpService(), fenix: true);
    Get.put(ModuleManagementController(), permanent: true);
    Get.put(SubscriptionAccessController(), permanent: true);
 
    ExpenseBinding().dependencies();
    TaskManagementBinding().dependencies();
    InventoryBinding().dependencies();
    EmployeeBinding().dependencies();
    Get.lazyPut(() => AuthRepository(), fenix: true); 
  }
}
