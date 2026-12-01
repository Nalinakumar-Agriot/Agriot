import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../trade_sales_ledger/model/trade_outstanding_model.dart';
import '../model/vendor_model.dart';
import '../repository/vendor_outstanding_repository.dart';

class VendorOutstandingController extends GetxController {
  final VendorOutstandingRepository _repository =
      VendorOutstandingRepository();

  final Rx<TradeOutstandingListResponse> outstandings =
      Rx<TradeOutstandingListResponse>(
    TradeOutstandingListResponse(count: 0, results: []),
  );
  final RxBool isLoading = true.obs;
  final RxString error = ''.obs;
  final RxString selectedFilter = 'All'.obs;

  final RxDouble totalOutstanding = 0.0.obs;
  final RxDouble totalPaid = 0.0.obs;
  final RxInt overdueCount = 0.obs;
  final RxInt activeCount = 0.obs;

  final RxList<Vendor> vendors = <Vendor>[].obs;
  final RxBool isLoadingVendors = false.obs;

  final RxSet<int> settlingIds = <int>{}.obs;
  final RxSet<int> deletingIds = <int>{}.obs;

  @override
  void onInit() {
    super.onInit();
    fetchOutstandings();
    fetchSummary();
    fetchVendors();
  }

  Future<void> fetchOutstandings() async {
    try {
      isLoading(true);
      error('');
      final result = await _repository.getVendorOutstandings(
        status: selectedFilter.value == 'All' ? null : selectedFilter.value,
      );
      outstandings.value = result;
    } catch (e) {
      error(e.toString());
    } finally {
      isLoading(false);
    }
  }

  Future<void> fetchSummary() async {
    try {
      final result = await _repository.getVendorOutstandingSummary();
      totalOutstanding.value = (result['total_outstanding'] ?? 0).toDouble();
      totalPaid.value = (result['total_paid'] ?? 0).toDouble();
      overdueCount.value = result['overdue_count'] ?? 0;
      activeCount.value = result['active_count'] ?? 0;
    } catch (_) {}
  }

  Future<void> fetchVendors() async {
    try {
      isLoadingVendors(true);
      final result = await _repository.getVendors();
      vendors.assignAll(result.results);
    } catch (_) {
    } finally {
      isLoadingVendors(false);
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
      fetchSummary();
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

  Future<void> deleteOutstanding(int outstandingId) async {
    deletingIds.add(outstandingId);
    try {
      await _repository.deleteOutstanding(outstandingId);
      Get.snackbar(
        'Deleted',
        'Outstanding liability removed',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF10B981),
        colorText: Colors.white,
      );
      fetchOutstandings();
      fetchSummary();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to delete: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
    } finally {
      deletingIds.remove(outstandingId);
    }
  }

  Future<void> addVendorInvoice({
    String? invoiceNo,
    required String dueDate,
    required double amountTotal,
    String status = 'Unpaid',
  }) async {
    try {
      await _repository.addVendorInvoice(
        invoiceNo: invoiceNo,
        dueDate: dueDate,
        amountTotal: amountTotal,
        status: status,
      );
      Get.back();
      Get.snackbar(
        'Invoice Added',
        'Vendor outstanding invoice created successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF10B981),
        colorText: Colors.white,
      );
      fetchOutstandings();
      fetchSummary();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to add invoice: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
    }
  }

  void onFilterChanged(String filter) {
    selectedFilter.value = filter;
    fetchOutstandings();
  }
}
