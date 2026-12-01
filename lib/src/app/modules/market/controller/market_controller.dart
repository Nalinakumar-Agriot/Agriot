import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../forming/repository/forming_repository.dart';
import '../model/agri_location_model.dart';

class MarketController extends GetxController {
  final FormingRepository _repository = FormingRepository();

  final RxList<AgriLocation> locations = <AgriLocation>[].obs;
  final RxInt totalCount = 0.obs;
  final RxBool isLoading = true.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasMore = false.obs;
  final RxInt currentPage = 1.obs;
  final RxString error = ''.obs;

  final RxString searchQuery = ''.obs;
  final searchController = TextEditingController();
  // null = All (server-side service_class filter)
  final Rx<String?> selectedCategory = Rx<String?>(null);
  // True while a debounced search / category refetch is in flight
  final RxBool isFiltering = false.obs;

  // Location types for the category chips (dropdown API — full list,
  // so chips don't collapse when a category filter is applied).
  final RxList<Map<String, dynamic>> serviceClasses =
      <Map<String, dynamic>>[].obs;

  Timer? _searchDebounce;

  List<String> get uniqueCategories => [
    'All',
    ...(serviceClasses.map((c) => c['name'].toString()).toSet().toList()
      ..sort()),
  ];

  bool get hasActiveFilters =>
      selectedCategory.value != null || searchQuery.value.trim().isNotEmpty;

  @override
  void onInit() {
    fetchAll();
    fetchServiceClasses();
    super.onInit();
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    searchController.dispose();
    super.onClose();
  }

  Future<void> fetchAll() async {
    isLoading(true);
    error('');
    try {
      await fetchLocations(refresh: true);
    } finally {
      isLoading(false);
    }
  }

  Future<void> refreshLocations() => fetchAll();

  Future<void> fetchLocations({bool refresh = false}) async {
    if (refresh) {
      currentPage.value = 1;
    }
    try {
      final query = searchQuery.value.trim();
      final result = await _repository.getLocations(
        page: currentPage.value,
        pageSize: 15,
        search: query.isNotEmpty ? query : null,
        serviceClass: selectedCategory.value,
      );
      if (refresh || currentPage.value == 1) {
        locations.value = result.results;
      } else {
        locations.addAll(result.results);
      }
      totalCount.value = result.count;
      hasMore.value = result.next != null;
    } catch (e) {
      error(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> loadMore() async {
    if (isLoadingMore.value || !hasMore.value || isLoading.value) return;
    isLoadingMore(true);
    currentPage.value++;
    try {
      await fetchLocations();
    } finally {
      isLoadingMore(false);
    }
  }

  void setSearch(String value) {
    searchQuery.value = value;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () async {
      isFiltering(true);
      try {
        await fetchLocations(refresh: true);
      } finally {
        isFiltering(false);
      }
    });
  }

  Future<void> setCategoryFilter(String? category) async {
    selectedCategory.value =
        (category == null || category == 'All') ? null : category;
    isFiltering(true);
    try {
      await fetchLocations(refresh: true);
    } finally {
      isFiltering(false);
    }
  }

  void clearFilters() {
    _searchDebounce?.cancel();
    searchController.clear();
    searchQuery.value = '';
    selectedCategory.value = null;
    setCategoryFilter(null); // triggers the filtered refetch
  }

  /// Insert a location created on the Create screen (returned via route result).
  void onLocationCreated(AgriLocation location) {
    locations.insert(0, location);
    totalCount.value += 1;
  }

  Future<void> fetchServiceClasses() async {
    try {
      final result = await _repository.getServiceClasses();
      serviceClasses.assignAll(result);
    } catch (_) {
      // Chips fall back to 'All' only; the create screen fetches its own copy.
    }
  }
}
