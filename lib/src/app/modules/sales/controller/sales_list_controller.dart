import 'dart:async';
import 'package:get/get.dart';
import '../../../routes/app_routes.dart';
import '../model/sales_transaction_model.dart';
import '../repository/sales_repository.dart';

class SalesListController extends GetxController {
  final SalesRepository _repository = SalesRepository();

  final RxList<SalesTransaction> transactions = <SalesTransaction>[].obs;

  final RxBool isLoading = true.obs;
  final RxBool isLoadingMore = false.obs;
  final RxString error = ''.obs;
  final RxInt currentPage = 1.obs;
  final RxBool hasMore = false.obs;

  final RxString searchQuery = ''.obs;
  final Rxn<String> selectedCategory = Rxn<String>();
  final Rxn<String> selectedCustomer = Rxn<String>();
  final Rxn<String> selectedPaymentMethod = Rxn<String>();
  final Rxn<DateTime> dateFrom = Rxn<DateTime>();
  final Rxn<DateTime> dateTo = Rxn<DateTime>();
  final RxBool outstandingOnly = false.obs;
  final RxList<String> categoryOptions = <String>[].obs;
  final RxList<String> customerOptions = <String>[].obs;
  final RxList<String> paymentMethodOptions = <String>[].obs;

  Timer? _searchDebounce;

  final isSearchOpen = false.obs;

  bool get hasActiveFilters =>
      selectedCategory.value != null ||
      selectedCustomer.value != null ||
      selectedPaymentMethod.value != null ||
      dateFrom.value != null ||
      dateTo.value != null ||
      outstandingOnly.value;

  int get activeFilterCount => [
    selectedCategory.value,
    selectedCustomer.value,
    selectedPaymentMethod.value,
    dateFrom.value,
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

  void openSearch() {
    isSearchOpen.value = true;
  }

  void closeSearch() {
    isSearchOpen.value = false;
    if (searchQuery.value.isNotEmpty) setSearch('');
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

  void setFilters({
    String? category,
    String? customer,
    String? paymentMethod,
    DateTime? from,
    DateTime? to,
    bool onlyOutstanding = false,
  }) {
    selectedCategory.value = category;
    selectedCustomer.value = customer;
    selectedPaymentMethod.value = paymentMethod;
    dateFrom.value = from;
    dateTo.value = to;
    outstandingOnly.value = onlyOutstanding;
    fetchTransactions(refresh: true);
  }

  void clearFilters() {
    selectedCategory.value = null;
    selectedCustomer.value = null;
    selectedPaymentMethod.value = null;
    dateFrom.value = null;
    dateTo.value = null;
    outstandingOnly.value = false;
    searchQuery.value = '';
    _searchDebounce?.cancel();
    fetchTransactions(refresh: true);
  }

  void _rememberFilterOptions(Iterable<SalesTransaction> items) {
    _mergeOptions(categoryOptions, items.map((item) => item.category));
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

  void navigateToDetail(int id) {
    Get.toNamed(Routes.salesDetails, arguments: id);
  }
}
