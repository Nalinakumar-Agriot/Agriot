import 'package:get/get.dart';
import '../controller/monthly_ledger_controller.dart';

class MonthlyLedgerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MonthlyLedgerController>(() => MonthlyLedgerController());
  }
}
