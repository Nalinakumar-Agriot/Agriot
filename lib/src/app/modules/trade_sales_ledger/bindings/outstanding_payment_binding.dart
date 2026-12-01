import 'package:get/get.dart';
import '../controller/outstanding_payment_controller.dart';

class OutstandingPaymentBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OutstandingPaymentController>(
      () => OutstandingPaymentController(),
    );
  }
}
