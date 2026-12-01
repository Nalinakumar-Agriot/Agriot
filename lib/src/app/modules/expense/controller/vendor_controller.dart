import 'dart:async';
import 'package:get/get.dart';
import '../model/vendor_model.dart';
import '../repository/vendor_repository.dart';

class VendorController extends GetxController {
  final VendorRepository _repository = VendorRepository();

  final RxList<Vendor> vendors = <Vendor>[].obs;
  final RxInt totalCount = 0.obs;
  final RxBool isLoading = true.obs;
  final RxBool isLoadingMore = false.obs;
  final RxString error = ''.obs;
  final RxString searchQuery = ''.obs;

  int _currentPage = 1;
  bool get hasMore => vendors.length < totalCount.value;

  Timer? _debounce;

  @override
  void onInit() {
    super.onInit();
fetchVendors(refresh: true);
    ever(searchQuery, (_) => _onSearchChanged());
  }

  @override
  void onClose() {
    _debounce?.cancel();
    super.onClose();
  }

  void _onSearchChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      fetchVendors(refresh: true);
    });
  }

  Future<void> fetchVendors({bool refresh = false}) async {
    if ( isLoading.value && !refresh) return;
    try {
      isLoading(true);
      error('');
      if (refresh) {
        _currentPage = 1;
      }
      final search =  searchQuery.value.isEmpty ? null : searchQuery.value;
      final result = await _repository.getVendors(
        page: _currentPage,
        search: search,
      );
      if (refresh || _currentPage == 1) {
        vendors.value = result.results;
      } else {
        vendors.addAll(result.results);
      }
      totalCount.value = result.count;
      _currentPage++;
    } catch (e) {
      if (vendors.isEmpty) {
        error(e.toString());
      }
    } finally {
      isLoading(false);
    }
  }

  Future<void> loadMore() async {
    if (isLoadingMore.value || !hasMore) return;
    isLoadingMore(true);
    await fetchVendors();
    isLoadingMore(false);
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
  }
}
