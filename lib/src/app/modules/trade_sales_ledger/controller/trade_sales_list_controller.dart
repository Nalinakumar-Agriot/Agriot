import 'dart:async';
import 'package:get/get.dart';
import '../model/trade_sales_transaction_model.dart';
import '../repository/trade_sales_repository.dart';

class TradeSalesListController extends GetxController {
  final TradeSalesRepository _repository = TradeSalesRepository();

  final RxList<TradeSalesTransaction> transactions =
      <TradeSalesTransaction>[].obs;

  final RxBool isLoading = true.obs;
  final RxBool isLoadingMore = false.obs;
  final RxString error = ''.obs;
  final RxInt currentPage = 1.obs;
  final RxBool hasMore = false.obs;

  final RxString searchQuery = ''.obs;
  final Rx<String?> selectedFarm = Rx<String?>(null);
  final Rx<String?> selectedCategory = Rx<String?>(null);
  final Rx<String?> selectedDateFilter = Rx<String?>(null);
  final Rx<String?> selectedCustomer = Rx<String?>(null);
  final Rx<String?> selectedPaymentMethod = Rx<String?>(null);
  final Rxn<DateTime> dateFrom = Rxn<DateTime>();
  final Rxn<DateTime> dateTo = Rxn<DateTime>();
  final RxBool outstandingOnly = false.obs;
  final RxList<String> farmOptions = <String>[].obs;
  final RxList<String> categoryOptions = <String>[].obs;
  final RxList<String> customerOptions = <String>[].obs;
  final RxList<String> paymentMethodOptions = <String>[].obs;

  Timer? _searchDebounce;

  List<String> get uniqueFarms => farmOptions.toList();

  List<String> get categories => categoryOptions.toList();

  bool get hasActiveFilters =>
      selectedFarm.value != null ||
      selectedCategory.value != null ||
      selectedDateFilter.value != null ||
      selectedCustomer.value != null ||
      selectedPaymentMethod.value != null ||
      dateFrom.value != null ||
      dateTo.value != null ||
      outstandingOnly.value;

  int get activeFilterCount => [
    selectedFarm.value,
    selectedCategory.value,
    selectedCustomer.value,
    selectedPaymentMethod.value,
    dateFrom.value ?? selectedDateFilter.value,
    outstandingOnly.value ? true : null,
  ].where((value) => value != null).length;

  @override
  void onInit() {
    super.onInit();
    fetchAll();
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    super.onClose();
  }

  Future<void> fetchAll() async {
    isLoading(true);
    error('');
    try {
      await fetchTransactions(refresh: true);
    } catch (e) {
      error(e.toString());
    } finally {
      isLoading(false);
    }
  }

  Future<void> fetchTransactions({bool refresh = false}) async {
    try {
      if (refresh) {
        currentPage.value = 1;
      }
      final result = await _repository.getTransactions(
        page: currentPage.value,
        category: selectedCategory.value,
        farmName: selectedFarm.value,
        dateFilter: selectedDateFilter.value,
        customer: selectedCustomer.value,
        paymentMethod: selectedPaymentMethod.value,
        dateFrom: _formatDate(dateFrom.value),
        dateTo: _formatDate(dateTo.value),
        outstandingOnly: outstandingOnly.value,
        search: searchQuery.value.isNotEmpty ? searchQuery.value : null,
      );
      _rememberFilterOptions(result.results);
      if (refresh || currentPage.value == 1) {
        transactions.assignAll(result.results);
      } else {
        final existingIds = transactions
            .map((transaction) => transaction.id)
            .toSet();
        transactions.addAll(
          result.results.where(
            (transaction) => existingIds.add(transaction.id),
          ),
        );
      }
      hasMore.value = result.hasNext;
    } catch (e) {
      error(e.toString());
    }
  }

  Future<void> loadMore() async {
    if (isLoadingMore.value || !hasMore.value || isLoading.value) return;
    isLoadingMore(true);
    final previousPage = currentPage.value;
    currentPage.value++;
    try {
      await fetchTransactions();
    } catch (_) {
      currentPage.value = previousPage;
    } finally {
      isLoadingMore(false);
    }
  }

  Future<void> refreshSales() async {
    await fetchAll();
  }

  void setSearch(String value) {
    searchQuery.value = value;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      fetchTransactions(refresh: true);
    });
  }

  void setFarmFilter(String? farm) {
    selectedFarm.value = farm;
    fetchTransactions(refresh: true);
  }

  void setCategoryFilter(String? category) {
    selectedCategory.value = category;
    fetchTransactions(refresh: true);
  }

  void setDateFilter(String? dateFilter) {
    selectedDateFilter.value = dateFilter;
    dateFrom.value = null;
    dateTo.value = null;
    fetchTransactions(refresh: true);
  }

  void setFilters({
    String? category,
    String? customer,
    String? farm,
    String? paymentMethod,
    DateTime? from,
    DateTime? to,
    bool onlyOutstanding = false,
  }) {
    selectedFarm.value = farm;
    selectedCategory.value = category;
    selectedDateFilter.value = null;
    selectedCustomer.value = customer;
    selectedPaymentMethod.value = paymentMethod;
    dateFrom.value = from;
    dateTo.value = to;
    outstandingOnly.value = onlyOutstanding;
    fetchTransactions(refresh: true);
  }

  void clearFilters() {
    selectedFarm.value = null;
    selectedCategory.value = null;
    selectedDateFilter.value = null;
    selectedCustomer.value = null;
    selectedPaymentMethod.value = null;
    dateFrom.value = null;
    dateTo.value = null;
    outstandingOnly.value = false;
    searchQuery.value = '';
    _searchDebounce?.cancel();
    fetchTransactions(refresh: true);
  }

  void _rememberFilterOptions(Iterable<TradeSalesTransaction> items) {
    _mergeOptions(categoryOptions, items.map((item) => item.category));
    _mergeOptions(
      farmOptions,
      items
          .map((item) => item.farmName ?? '')
          .where((farmName) => farmName.isNotEmpty),
    );
    _mergeOptions(customerOptions, items.map((item) => item.buyerLabel));
    _mergeOptions(
      paymentMethodOptions,
      items.map((item) => item.paymentMethodLabel),
    );
  }

  void _mergeOptions(RxList<String> target, Iterable<String> values) {
    final merged = {
      ...target,
      ...values.map((value) => value.trim()).where((value) => value.isNotEmpty),
    }.toList()..sort();
    target.assignAll(merged);
  }

  String? _formatDate(DateTime? date) => date == null
      ? null
      : '${date.year.toString().padLeft(4, '0')}-'
            '${date.month.toString().padLeft(2, '0')}-'
            '${date.day.toString().padLeft(2, '0')}';

  Future<void> deleteSale(int id) async {
    try {
      await _repository.deleteTransaction(id);
      transactions.removeWhere((t) => t.id == id);

      Get.snackbar('Deleted', 'Sale deleted successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete sale: $e');
    }
  }
}
