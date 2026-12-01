import 'package:get/get.dart';
import '../../../routes/app_routes.dart';
import '../model/sales_transaction_model.dart';
import '../repository/sales_repository.dart';

class SalesDetailController extends GetxController {
  final SalesRepository _repository = SalesRepository();

  final Rx<SalesTransaction?> transaction = Rx<SalesTransaction?>(null);
  final RxBool isLoading = true.obs;
  final RxString error = ''.obs;

  late final int transactionId;

  @override
  void onInit() {
    super.onInit();
    transactionId = Get.arguments as int;
    fetchTransactionDetail();
  }

  Future<void> fetchTransactionDetail() async {
    try {
      isLoading(true);
      error('');
      final result = await _repository.getTransactionDetail(transactionId);
      transaction.value = result;
    } catch (e) {
      error(e.toString());
    } finally {
      isLoading(false);
    }
  }

  void navigateToEdit() {
    Get.toNamed(Routes.newSales, arguments: transaction.value);
  }
}
