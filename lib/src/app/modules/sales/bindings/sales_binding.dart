import 'package:get/get.dart';
import '../controller/add_sales_controller.dart';
import '../controller/sales_detail_controller.dart';
import '../controller/sales_list_controller.dart';

class SalesBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SalesListController>(() => SalesListController());
  }
}

class SalesDetailBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SalesDetailController>(() => SalesDetailController());
  }
}

class AddSalesBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AddSalesController>(() => AddSalesController());
  }
}
