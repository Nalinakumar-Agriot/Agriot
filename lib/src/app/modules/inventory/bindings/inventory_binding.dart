import 'package:get/get.dart';
import '../controller/inventory_controller.dart';
import '../repository/inventory_repository.dart';

class InventoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<InventoryRepository>(() => InventoryRepository());
    Get.lazyPut<InventoryController>(() => InventoryController());
  }
}
