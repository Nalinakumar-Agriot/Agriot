import 'package:get/get.dart';
import '../controller/vendor_outstanding_controller.dart';

class VendorOutstandingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<VendorOutstandingController>(
      () => VendorOutstandingController(),
    );
  }
}
