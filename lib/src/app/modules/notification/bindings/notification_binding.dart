import 'package:get/get.dart';
import '../repository/notification_repository.dart';
import '../controller/notification_controller.dart';

class NotificationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<NotificationController>(() => NotificationController());
    Get.lazyPut<NotificationRepository>(() => NotificationRepository());
  }
}
