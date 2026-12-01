import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../model/vendor_model.dart';
import '../repository/vendor_repository.dart';
import '../../trade_sales_ledger/model/trade_sales_transaction_model.dart';
import '../../trade_sales_ledger/model/trade_outstanding_model.dart';

class VendorDetailController extends GetxController {
  final VendorRepository _repository = VendorRepository();

  final Rx<Vendor?> vendor = Rx<Vendor?>(null);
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

  int? vendorId;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Vendor) {
      vendor.value = args;
      vendorId = args.id;
    } else if (args is int) {
      vendorId = args;
    }
    fetchVendor();
  }

  Future<void> fetchVendor() async {
    if (vendorId == null) return;
    try {
      isLoading(true);
      error('');
      final result = await _repository.getVendor(vendorId!);
      vendor.value = result;
      fetchTransactions();
      fetchOutstandings();
    } catch (e) {
      error(e.toString());
    } finally {
      isLoading(false);
    }
  }

  Future<void> deleteVendor() async {
    if (vendorId == null) return;
    try {
      await _repository.deleteVendor(vendorId!);
      Get.back();
      Get.snackbar('Success', 'Vendor deleted successfully',
          snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete vendor: $e',
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<void> fetchTransactions() async {
    if (vendorId == null) return;
    try {
      isLoadingTransactions(true);
      final result = await _repository.getVendorTransactions(
        vendorId: vendorId!,
      );
      transactions.value = result;
    } catch (_) {
    } finally {
      isLoadingTransactions(false);
    }
  }

  Future<void> fetchOutstandings() async {
    if (vendorId == null) return;
    try {
      isLoadingOutstandings(true);
      final result = await _repository.getVendorOutstandings(
        vendorId: vendorId!,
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
      await _repository.settleVendorOutstanding(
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
}
