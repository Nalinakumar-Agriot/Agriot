import 'package:get/get.dart';
import '../controller/trade_sales_list_controller.dart';

class TradeSalesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TradeSalesListController>(
      () => TradeSalesListController(),
    );
  }
}
