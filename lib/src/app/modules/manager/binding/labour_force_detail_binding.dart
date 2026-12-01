import 'package:get/get.dart';
import '../controller/labour_force_detail_controller.dart';

class LabourForceDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LabourForceDetailController>(() => LabourForceDetailController());
  }
}
