import 'package:get/get.dart';
import '../controller/depot_controller.dart';
import '../controller/market_price_controller.dart';

class MarketBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DepotController>(() => DepotController());
    Get.lazyPut<MarketPriceController>(() => MarketPriceController());
  }
}
