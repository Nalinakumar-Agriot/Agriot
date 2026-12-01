import 'dart:async';
import 'package:get/get.dart';
import '../model/expense_edit_history_model.dart';
import '../../forming/model/transaction_model.dart';
import '../../forming/repository/forming_repository.dart';

class ExpenseController extends GetxController {
  final FormingRepository _repository = FormingRepository();

  final RxList<Transaction> expenses = <Transaction>[].obs;
  final RxInt totalCount = 0.obs;
  final RxBool isLoading = true.obs;
  final RxBool isLoadingMore = false.obs;
  final RxString error = ''.obs;
  final RxInt currentPage = 1.obs;
  final RxBool hasMore = false.obs;

  final RxString searchQuery = ''.obs;
  final Rxn<String> selectedCategory = Rxn<String>();
  final Rxn<String> selectedPaymentMethod = Rxn<String>();
  final Rxn<DateTime> dateFrom = Rxn<DateTime>();
  final Rxn<DateTime> dateTo = Rxn<DateTime>();
  final RxBool outstandingOnly = false.obs;
  final RxString inventoryQuery = ''.obs;
  final RxList<String> categoryOptions = <String>[].obs;
  final RxList<String> paymentMethodOptions = <String>[].obs;
  final expenseEditHistory = <ExpenseEditLog>[].obs;
  final isLoadingExpenseEditHistory = false.obs;
  final expenseEditHistoryError = ''.obs;

  final isSearchOpen = false.obs;
  Timer? _searchDebounce;

  bool get hasActiveFilters =>
      selectedCategory.value != null ||
      selectedPaymentMethod.value != null ||
      dateFrom.value != null ||
      dateTo.value != null ||
      outstandingOnly.value ||
      inventoryQuery.value.isNotEmpty;

  int get activeFilterCount => [
    selectedCategory.value,
    selectedPaymentMethod.value,
    dateFrom.value,
    inventoryQuery.value.isNotEmpty ? inventoryQuery.value : null,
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
    searchQuery.value = '';
    _searchDebounce?.cancel();
    fetchExpenses(refresh: true);
  }

  Future<void> fetchAll() async {
    isLoading(true);
    error('');
    try {
      await fetchExpenses(refresh: true);
    } finally {
      isLoading(false);
    }
  }

  Future<void> fetchExpenses({bool refresh = false}) async {
    try {
      if (refresh) {
        currentPage.value = 1;
      }
      final result = await _repository.getExpenses(
        page: currentPage.value,
        pageSize: 15,
        search: searchQuery.value.isNotEmpty ? searchQuery.value : null,
        category: selectedCategory.value,
        paymentMethod: selectedPaymentMethod.value,
        dateFrom: _formatDate(dateFrom.value),
        dateTo: _formatDate(dateTo.value),
        outstandingOnly: outstandingOnly.value,
        inventoryQuery: inventoryQuery.value.isEmpty
            ? null
            : inventoryQuery.value,
      );
      _rememberFilterOptions(result.results);
      if (refresh || currentPage.value == 1) {
        expenses.assignAll(result.results);
      } else {
        final existingIds = expenses.map((expense) => expense.id).toSet();
        expenses.addAll(
          result.results.where((expense) => existingIds.add(expense.id)),
        );
      }
      totalCount.value = result.count;
      hasMore.value = result.next != null;
    } catch (e) {
      error(e.toString());
    }
  }

  Future<void> refreshExpenses() async {
    await fetchAll();
  }

  Future<void> fetchExpenseEditHistory(int expenseId) async {
    isLoadingExpenseEditHistory.value = true;
    expenseEditHistoryError.value = '';
    expenseEditHistory.clear();
    try {
      expenseEditHistory.value = await _repository.getExpenseEditHistory(
        expenseId,
      );
    } catch (e) {
      expenseEditHistoryError.value = e.toString().replaceFirst(
        'Exception: ',
        '',
      );
    } finally {
      isLoadingExpenseEditHistory.value = false;
    }
  }

  Future<void> loadMore() async {
    if (isLoadingMore.value || !hasMore.value || isLoading.value) return;
    isLoadingMore(true);
    final previousPage = currentPage.value;
    currentPage.value++;
    try {
      await fetchExpenses();
    } catch (_) {
      currentPage.value = previousPage;
    } finally {
      isLoadingMore(false);
    }
  }

  void setSearch(String value) {
    searchQuery.value = value;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      fetchExpenses(refresh: true);
    });
  }

  void clearFilters() {
    searchQuery.value = '';
    selectedCategory.value = null;
    selectedPaymentMethod.value = null;
    dateFrom.value = null;
    dateTo.value = null;
    outstandingOnly.value = false;
    inventoryQuery.value = '';
    _searchDebounce?.cancel();
    fetchExpenses(refresh: true);
  }

  void setFilters({
    String? category,
    String? paymentMethod,
    DateTime? from,
    DateTime? to,
    bool onlyOutstanding = false,
    String? inventorySearch,
  }) {
    selectedCategory.value = category;
    selectedPaymentMethod.value = paymentMethod;
    dateFrom.value = from;
    dateTo.value = to;
    outstandingOnly.value = onlyOutstanding;
    inventoryQuery.value = inventorySearch ?? '';
    fetchExpenses(refresh: true);
  }

  void _rememberFilterOptions(Iterable<Transaction> items) {
    _mergeOptions(categoryOptions, items.map((item) => item.category));
    _mergeOptions(
      paymentMethodOptions,
      items.map(
        (item) =>
            item.paymentMethod.trim().isEmpty ? 'Not set' : item.paymentMethod,
      ),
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

  Future<void> deleteExpense(int id) async {
    try {
      await _repository.deleteExpense(id);
      expenses.removeWhere((e) => e.id == id);
      totalCount.value = expenses.length;
    } catch (e) {
      error(e.toString());
    }
  }
}
