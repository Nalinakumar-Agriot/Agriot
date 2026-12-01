import 'package:get/get.dart';
import '../controller/labour_force_controller.dart';

class LabourForceBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LabourForceController>(() => LabourForceController());
  }
}
