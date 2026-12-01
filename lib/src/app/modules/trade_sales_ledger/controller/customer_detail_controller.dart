import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../model/trade_customer_model.dart';
import '../model/trade_sales_transaction_model.dart';
import '../model/trade_outstanding_model.dart';
import '../repository/trade_sales_ledger_repository.dart';

class CustomerDetailController extends GetxController {
  final TradeSalesLedgerRepository _repository = TradeSalesLedgerRepository();

  final Rx<TradeCustomer?> customer = Rx<TradeCustomer?>(null);
  final RxBool isLoading = true.obs;
  final RxString error = ''.obs;
  final RxInt selectedTab = 0.obs;

  final Rx<TradeSalesTransactionListResponse> transactions =
      Rx<TradeSalesTransactionListResponse>(
    TradeSalesTransactionListResponse(count: 0, results: []),
  );
  final RxBool isLoadingTransactions = true.obs;

  final Rx<TradeOutstandingListResponse> outstandings =
      Rx<TradeOutstandingListResponse>(
    TradeOutstandingListResponse(count: 0, results: []),
  );
  final RxBool isLoadingOutstandings = true.obs;
  final RxSet<int> settlingIds = <int>{}.obs;

  int? customerId;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is TradeCustomer) {
      customer.value = args;
      customerId = args.id;
    } else if (args is int) {
      customerId = args;
    }
    fetchCustomer();
  }

  Future<void> fetchCustomer() async {
    if (customerId == null) return;
    try {
      isLoading(true);
      error('');
      final result = await _repository.getCustomer(customerId!);
      customer.value = result;
      fetchTransactions();
      fetchOutstandings();
    } catch (e) {
      error(e.toString());
    } finally {
      isLoading(false);
    }
  }

  Future<void> fetchTransactions() async {
    if (customerId == null) return;
    try {
      isLoadingTransactions(true);
      final result = await _repository.getCustomerTransactions(
        customerId: customerId!,
      );
      transactions.value = result;
    } catch (_) {
    } finally {
      isLoadingTransactions(false);
    }
  }

  Future<void> fetchOutstandings() async {
    if (customerId == null) return;
    try {
      isLoadingOutstandings(true);
      final result = await _repository.getCustomerOutstandings(
        customerId: customerId!,
      );
      outstandings.value = result;
    } catch (_) {
    } finally {
      isLoadingOutstandings(false);
    }
  }

  Future<void> settleOutstanding({
    required int outstandingId,
    required String paymentType,
    required double amountPaid,
    String paymentMethod = 'Cash',
    String notes = '',
  }) async {
    settlingIds.add(outstandingId);
    try {
      await _repository.settleOutstanding(
        outstandingId: outstandingId,
        paymentType: paymentType,
        amountPaid: amountPaid,
        paymentMethod: paymentMethod,
        notes: notes,
      );
      Get.back();
      Get.snackbar(
        'Payment Recorded',
        'Payment of ₹${amountPaid.toStringAsFixed(2)} recorded successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF10B981),
        colorText: Colors.white,
      );
      fetchOutstandings();
      fetchCustomer();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to record payment: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
    } finally {
      settlingIds.remove(outstandingId);
    }
  }

  Future<void> deleteCustomer() async {
    try {
      await _repository.deleteCustomer(customerId!);
      Get.back();
      Get.snackbar(
        'Deleted',
        'Customer deleted successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF10B981),
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to delete: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
    }
  }
}
