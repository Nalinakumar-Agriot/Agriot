import 'dart:async';
import 'package:get/get.dart';
import '../model/trade_customer_model.dart';
import '../repository/trade_sales_ledger_repository.dart';

class CustomerController extends GetxController {
  final TradeSalesLedgerRepository _repository = TradeSalesLedgerRepository();

  final RxList<TradeCustomer> customers = <TradeCustomer>[].obs;
  final RxInt totalCount = 0.obs;
  final RxBool isLoading = true.obs;
  final RxBool isLoadingMore = false.obs;
  final RxString error = ''.obs;
  final RxString searchQuery = ''.obs;
  final RxString selectedStatus = 'All'.obs;

  int _currentPage = 1;
  bool get hasMore => customers.length < totalCount.value;

  Timer? _debounce;

  final List<String> statusOptions = ['All', 'Active', 'Inactive'];

  @override
  void onInit() {
    super.onInit();
    fetchCustomers(refresh: true);
    ever(searchQuery, (_) => _onSearchChanged());
    ever(selectedStatus, (_) => _onFilterChanged());
  }

  @override
  void onClose() {
    _debounce?.cancel();
    super.onClose();
  }

  void _onSearchChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      fetchCustomers(refresh: true);
    });
  }

  void _onFilterChanged() {
    fetchCustomers(refresh: true);
  }

  Future<void> fetchCustomers({bool refresh = false}) async {
    if (isLoading.value && !refresh) return;
    try {
      isLoading(true);
      error('');
      if (refresh) {
        _currentPage = 1;
      }
      final statusFilter =
          selectedStatus.value == 'All' ? null : selectedStatus.value;
      final search = searchQuery.value.isEmpty ? null : searchQuery.value;
      final result = await _repository.getCustomers(
        page: _currentPage,
        status: statusFilter,
        search: search,
      );
      if (refresh || _currentPage == 1) {
        customers.value = result.results;
      } else {
        customers.addAll(result.results);
      }
      totalCount.value = result.count;
      _currentPage++;
    } catch (e) {
      if (customers.isEmpty) {
        error(e.toString());
      }
    } finally {
      isLoading(false);
    }
  }

  Future<void> loadMore() async {
    if (isLoadingMore.value || !hasMore) return;
    isLoadingMore(true);
    await fetchCustomers();
    isLoadingMore(false);
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
  }

  void onStatusFilterChanged(String? status) {
    if (status == null) return;
    selectedStatus.value = status;
  }
}
