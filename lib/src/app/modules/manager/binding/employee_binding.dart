import 'package:get/get.dart';
import '../controller/payroll_controller.dart';
import '../controller/advance_controller.dart';

class EmployeeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PayrollController>(() => PayrollController());
    Get.lazyPut<AdvanceController>(() => AdvanceController());
  }
}
