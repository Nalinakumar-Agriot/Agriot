import 'package:get/get.dart';
import '../controller/vendor_form_controller.dart';

class VendorFormBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<VendorFormController>(() => VendorFormController());
  }
}
