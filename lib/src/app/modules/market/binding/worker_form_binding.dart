import 'package:get/get.dart';
import '../controller/worker_form_controller.dart';

class WorkerFormBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<WorkerFormController>(() => WorkerFormController());
  }
}
