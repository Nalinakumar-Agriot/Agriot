import 'package:get/get.dart';
import '../controller/subscription_controller.dart';

class SubscriptionBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => SubscriptionController());
  }
}
