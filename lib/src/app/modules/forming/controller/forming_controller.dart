import 'dart:async';

import 'package:argiot/src/app/controller/app_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../routes/app_routes.dart';
import '../../../service/utils/pop_messages.dart';
import '../model/crop_card_model.dart';
import '../model/land.dart';
import '../repository/forming_repository.dart';

class FormingController extends GetxController {
  final FormingRepository _repository = FormingRepository();
  final AppDataController appDeta = Get.find();

  /// Farms fetched per page (lazy loading — next page loads on scroll).
  static const int pageSize = 15;

  final RxList<Land> lands = <Land>[].obs;
  final RxBool isLoading = true.obs;
  final RxBool isRefreshing = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxInt totalCount = 0.obs;
  final RxBool hasMore = false.obs;
  final RxString error = ''.obs;
  final RxBool isSearchOpen = false.obs;
  final RxInt expandedLandId = (-1).obs;
  final RxSet<int> expandedLandIds = <int>{}.obs;
  final RxMap<int, List<CropCardModel>> farmCropSplits =
      <int, List<CropCardModel>>{}.obs;
  final RxSet<int> loadingFarms = <int>{}.obs;

  final searchController = TextEditingController();
  final RxString searchQuery = ''.obs;
  final RxnString selectedRegion = RxnString(null);
  final RxnString selectedStatus = RxnString(null);
  final RxList<String> regions = <String>[].obs;

  int _currentPage = 1;
  Timer? _searchDebounce;

  bool get hasActiveFilters =>
      (selectedRegion.value != null && selectedRegion.value!.isNotEmpty) ||
      (selectedStatus.value != null && selectedStatus.value!.isNotEmpty);

  int get activeFilterCount {
    int count = 0;
    if (selectedRegion.value != null && selectedRegion.value!.isNotEmpty) {
      count++;
    }
    if (selectedStatus.value != null && selectedStatus.value!.isNotEmpty) {
      count++;
    }
    return count;
  }

  @override
  void onInit() {
    fetchLands();
    super.onInit();
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    searchController.dispose();
    super.onClose();
  }

  /// Reload from page 1 with the current server-side search/filters.
  Future<void> fetchLands({bool isRefresh = false}) async {
    try {
      if (isRefresh) {
        isRefreshing.value = true;
      } else if (lands.isEmpty) {
        isLoading(true);
      }
      error('');

      final response = await _repository.getFarmsPage(
        page: 1,
        pageSize: pageSize,
        search: searchQuery.value,
        health: selectedStatus.value,
        region: selectedRegion.value,
      );

      lands.assignAll(response.results);
      _currentPage = 1;
      totalCount.value = response.count;
      hasMore.value = response.next != null;
      _extractRegions();
    } catch (e) {
      error(e.toString());
    } finally {
      isLoading(false);
      expandedLandIds.clear();
      expandedLandId.value = -1;
      isRefreshing.value = false;
    }
  }

  /// Lazy loading: fetch and append the next page when the list scrolls
  /// near the bottom. Guarded so concurrent calls collapse into one.
  Future<void> loadMoreLands() async {
    if (isLoadingMore.value ||
        isLoading.value ||
        isRefreshing.value ||
        !hasMore.value) {
      return;
    }
    isLoadingMore.value = true;
    try {
      final response = await _repository.getFarmsPage(
        page: _currentPage + 1,
        pageSize: pageSize,
        search: searchQuery.value,
        health: selectedStatus.value,
        region: selectedRegion.value,
      );
      lands.addAll(response.results);
      _currentPage += 1;
      totalCount.value = response.count;
      hasMore.value = response.next != null;

      _extractRegions();
    } catch (e) {
      debugPrint('Failed to load more farms: $e');
    } finally {
      isLoadingMore.value = false;
    }
  }

  void _extractRegions() {
    final regionSet = <String>{};
    for (final land in lands) {
      if (land.stateName != null && land.stateName!.isNotEmpty) {
        regionSet.add(land.stateName!);
      }
      if (land.districtName != null && land.districtName!.isNotEmpty) {
        regionSet.add(land.districtName!);
      }
    }
    regions.assignAll(regionSet);
  }

  /// Debounced search — the query is sent to the API, results are NOT
  /// filtered on the client.
  void applyFilters(String query) {
    searchQuery.value = query;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      fetchLands(isRefresh: true);
    });
  }

  void openSearch() {
    isSearchOpen.value = true;
  }

  void closeSearch() {
    isSearchOpen.value = false;
    searchController.clear();
    searchQuery.value = '';
    _searchDebounce?.cancel();
    fetchLands(isRefresh: true);
  }

  void clearFilters() {
    searchQuery.value = '';
    searchController.clear();
    selectedRegion.value = null;
    selectedStatus.value = null;
    _searchDebounce?.cancel();
    fetchLands(isRefresh: true);
  }

  void setQuickStatus(String? status) {
    selectedStatus.value = (selectedStatus.value == status) ? null : status;
    fetchLands(isRefresh: true);
  }

  bool isLandExpanded(int landId) =>
      expandedLandIds.contains(landId) || expandedLandId.value == landId;

  void toggleExpandLand(int landId) {
    if (expandedLandIds.contains(landId) || expandedLandId.value == landId) {
      expandedLandIds.remove(landId);
      expandedLandId.value = -1;
      if (farmCropSplits.containsKey(landId)) {
        farmCropSplits.remove(landId);
      }
    } else {
      expandedLandIds.add(landId);
      expandedLandId.value = landId;
      if (!farmCropSplits.containsKey(landId)) {
        fetchFarmCropSplits(landId);
      }
    }
  }

  Future<void> fetchFarmCropSplits(int farmId) async {
    try {
      loadingFarms.add(farmId);
      final response = await _repository.getCropSplits(
        farmId: farmId,
        pageSize: 50,
      );
      farmCropSplits[farmId] = response.results
          .map(
            (split) => CropCardModel(
              id: split.id,
              name: split.cropName,
              expense: 0,
              sales: 0,
              totalScheduleCount: split.growthDuration,
              completedScheduleCount: 0,
              stage: split.stage,
              acreage: double.tryParse(split.acreage) ?? 0,
              harvestType: split.harvestType,
            ),
          )
          .toList();
    } catch (e) {
      debugPrint('Failed to load crop splits for farm $farmId: $e');
    } finally {
      loadingFarms.remove(farmId);
    }
  }

  List<CropCardModel> getCropSplitsForFarm(int farmId) =>
      farmCropSplits[farmId] ?? [];

  void navigateToLandDetail(int landId) {
    Get.toNamed(Routes.farmProfile, arguments: landId)?.then((result) {
      if (result ?? false) {
        fetchLands(isRefresh: true);
      }
    });
  }

  void navigateToCropProfile(int landId, int cropSplitId, String stage) {
    Get.toNamed(
      Routes.cropProfile,
      arguments: {'farmId': landId, 'cropSplitId': cropSplitId, 'stage': stage},
    )?.then((result) {
      if (result ?? false) {
        fetchLands(isRefresh: true);
      }
    });
  }

  Future<void> deleteLand(int landId) async {
    try {
      isLoading(true);
      final result = await _repository.daleteLandDetails(landId);
      if (result['success'] == false && result['has_dependencies'] == true) {
        Get.dialog(
          AlertDialog(
            title: const Text('Mark Farm as Inactive'),
            content: Text(
              result['error']?.toString() ??
                  'This farm has linked records and cannot be deleted.',
            ),
            actions: [
              TextButton(onPressed: Get.back, child: const Text('Cancel')),
              TextButton(
                onPressed: () {
                  Get.back();
                  deactivateLand(landId);
                },
                child: const Text('Mark as Inactive'),
              ),
            ],
          ),
        );
        return;
      }
      if (result['success'] != true) {
        throw Exception(result['error']?.toString() ?? 'Failed to delete farm');
      }
      showSuccess(result['message']?.toString() ?? 'Farm deleted successfully');
      await fetchLands(isRefresh: true);
    } catch (e) {
      showError('Failed to delete farm: ${e.toString()}');
    } finally {
      isLoading(false);
    }
  }

  Future<void> deactivateLand(int landId) async {
    try {
      isLoading(true);
      final result = await _repository.daleteLandDetails(
        landId,
        setInactive: true,
      );
      if (result['success'] != true) {
        throw Exception(
          result['error']?.toString() ?? 'Failed to mark farm inactive',
        );
      }
      showSuccess(result['message']?.toString() ?? 'Farm marked as Inactive');
      await fetchLands(isRefresh: true);
    } catch (e) {
      showError('Failed to mark farm inactive: ${e.toString()}');
    } finally {
      isLoading(false);
    }
  }

  Future<void> toggleLand(int landId, {required bool activate}) async {
    if (!activate) {
      final land = lands.firstWhereOrNull((item) => item.id == landId);
      Get.dialog(
        AlertDialog(
          title: Text('Mark "${land?.name ?? 'Farm'}" as Inactive?'),
          content: const Text(
            'All crops on this farm will become Inactive (View-Only). '
            'Farm history remains intact.',
          ),
          actions: [
            TextButton(onPressed: Get.back, child: const Text('Cancel')),
            TextButton(
              onPressed: () {
                Get.back();
                toggleLandConfirmed(landId);
              },
              child: const Text('Yes, Mark Inactive'),
            ),
          ],
        ),
      );
      return;
    }
    await toggleLandConfirmed(landId, activate: true);
  }

  Future<void> toggleLandConfirmed(int landId, {bool activate = false}) async {
    try {
      isLoading(true);
      final result = await _repository.daleteLandDetails(
        landId,
        setInactive: !activate,
        setActive: activate,
      );
      if (result['success'] != true) {
        if (result['limit_reached'] == true) {
          showError(
            result['error']?.toString() ??
                'Cannot reactivate farm due to package limits.',
          );
        } else {
          throw Exception(
            result['error']?.toString() ?? 'Failed to update farm status',
          );
        }
        return;
      }
      showSuccess(
        result['message']?.toString() ??
            (activate ? 'Farm reactivated' : 'Farm marked as Inactive'),
      );
      await fetchLands(isRefresh: true);
    } catch (e) {
      showError(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      isLoading(false);
    }
  }
}
