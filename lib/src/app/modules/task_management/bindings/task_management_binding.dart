import 'package:get/get.dart';
import '../controller/task_management_controller.dart';

class TaskManagementBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TaskManagementController>(
      () => TaskManagementController(),
      fenix: true,
    );
  }
}
