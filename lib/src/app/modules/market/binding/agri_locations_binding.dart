import 'package:get/get.dart';
import '../controller/create_agri_location_controller.dart';
import '../controller/market_controller.dart';

class AgriLocationsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MarketController>(() => MarketController());
  }
}

class CreateAgriLocationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CreateAgriLocationController>(
      () => CreateAgriLocationController(),
    );
  }
}
