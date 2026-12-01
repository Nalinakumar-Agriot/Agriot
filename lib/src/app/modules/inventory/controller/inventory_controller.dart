import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/quick_add_utils.dart';
import 'package:http/http.dart' as http;
import '../model/harvest_stock_model.dart';
import '../model/inventory_model.dart';
import '../repository/inventory_repository.dart';
import '../../forming/repository/forming_repository.dart';
import '../../task_management/model/farm_model.dart';

class InventoryController extends GetxController {
  final InventoryRepository _repository = InventoryRepository();
  late final FormingRepository _formingRepository;

  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final selectedTab =
      0.obs; // 0 = Warehouse, 1 = Machinery / Tools, 2 = Harvest

  // ── Tab datasets (server-paginated; lazy loaded per tab) ──
  final warehouseItems = <InventoryItemModel>[].obs;
  final vehicleItems = <InventoryItemModel>[].obs;

  static const int pageSize = 15;

  // ── Warehouse pagination ──
  final whPage = 1.obs;
  final whHasMore = false.obs;
  final whLoadingMore = false.obs;

  // ── Machinery / Tools pagination ──
  final vhPage = 1.obs;
  final vhHasMore = false.obs;
  final vhLoadingMore = false.obs;

  // ── Harvest Produce & Stock (website harvest tab parity) ──
  final harvestItems = <HarvestStockItem>[].obs;
  final harvestStats = Rxn<HarvestStockStats>();
  final hvPage = 1.obs;
  final hvHasMore = false.obs;
  final hvLoadingMore = false.obs;
  final hvLoaded = false.obs;
  final harvestFarmId = Rxn<int>();
  final harvestStatus = Rxn<String>();
  String _hvSearchApplied = '';
  static const List<String> harvestStatusOptions = [
    'In Stock',
    'In Stock (Partial)',
    'Sold Out',
    'Lost / Waste',
  ];

  // ── Website stats (inventory.html stats cards) ──
  final warehouseCount = 0.obs; // Stock SKUs
  final lowStockItems = 0.obs; // Low Stock Items
  final totalInventoryValue = 0.0.obs; // Total Value
  final barnLocations = 0.obs; // Barn Locations
  final machineryCount = 0.obs; // Machinery / Tools tab count
  final fleetCount = 0.obs; // Fleet Count
  final operationalCount = 0.obs; // Operational
  final maintenanceCount = 0.obs; // In Maintenance
  final toolsCount = 0.obs; // Tools Registered

  // ── Search (server-side, debounced) ──
  final searchQuery = ''.obs;
  final searchController = TextEditingController();
  Timer? _searchDebounce;
  String _whSearchApplied = '';
  String _vhSearchApplied = '';

  // ── All items (for the Add Log item picker) ──
  final allItems = <InventoryItemModel>[].obs;

  // ── Dropdown options ──
  final dropdownUnits = <String>[].obs;
  final dropdownTypes = <String>[].obs;
  final dropdownLocations = <String>[].obs;
  final dropdownCategories = <Map<String, dynamic>>[].obs;
  final dropdownVendors = <Map<String, dynamic>>[].obs;
  final isLoadingDropdowns = false.obs;

  // ── Farms ──
  final farms = <FarmModel>[].obs;
  final isLoadingFarms = false.obs;

  // ── Stock log ──
  final stockLogs = <Map<String, dynamic>>[].obs;
  final isLoadingStockLogs = false.obs;
  final stockLogItemName = ''.obs;
  final stockLogCurrentQty = 0.0.obs;
  final stockLogUnit = ''.obs;

  @override
  void onInit() {
    _formingRepository = FormingRepository();
    refreshInventory();
    fetchDropdownOptions();
    loadFarms();
    super.onInit();
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    searchController.dispose();
    super.onClose();
  }

  // ═══════════════════════════════════════════════════════════════
  // DATA FETCHING (website parity: warehouse vs machinery split)
  // ═══════════════════════════════════════════════════════════════

  Future<void> refreshInventory() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      await Future.wait([
        _fetchTab('warehouse'),
        _fetchTab('machinery'),
        fetchStats(),
        fetchHarvest(force: true),
      ]);
    } catch (e) {
      errorMessage.value = _errorText(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _fetchTab(String tab) async {
    final search = searchQuery.value.trim();
    final response = await _repository.getInventory(
      page: 1,
      pageSize: pageSize,
      tab: tab,
      search: search,
    );
    if (tab == 'warehouse') {
      warehouseItems.assignAll(response.results);
      whPage.value = 1;
      whHasMore.value = response.next != null;
      _whSearchApplied = search;
    } else {
      vehicleItems.assignAll(response.results);
      vhPage.value = 1;
      vhHasMore.value = response.next != null;
      _vhSearchApplied = search;
    }
  }

  Future<void> loadMoreSelected() {
    switch (selectedTab.value) {
      case 0:
        return loadMoreWarehouse();
      case 1:
        return loadMoreMachinery();
      default:
        return loadMoreHarvest();
    }
  }

  Future<void> loadMoreWarehouse() => _loadMore('warehouse');

  Future<void> loadMoreMachinery() => _loadMore('machinery');

  Future<void> _loadMore(String tab) async {
    final loadingMore = tab == 'warehouse' ? whLoadingMore : vhLoadingMore;
    final hasMore = tab == 'warehouse' ? whHasMore : vhHasMore;
    final page = tab == 'warehouse' ? whPage : vhPage;
    if (isLoading.value || loadingMore.value || !hasMore.value) return;
    try {
      loadingMore(true);
      final response = await _repository.getInventory(
        page: page.value + 1,
        pageSize: pageSize,
        tab: tab,
        search: searchQuery.value.trim(),
      );
      if (tab == 'warehouse') {
        warehouseItems.addAll(response.results);
        whPage.value++;
        whHasMore.value = response.next != null;
      } else {
        vehicleItems.addAll(response.results);
        vhPage.value++;
        vhHasMore.value = response.next != null;
      }
    } catch (_) {
      _showError('Could not load more items');
    } finally {
      loadingMore(false);
    }
  }

  // ── Harvest Produce & Stock ─────────────────────────────────────

  Future<void> fetchHarvest({bool force = false}) async {
    if (!hvLoaded.value || force) {
      isLoading.value = true;
    }
    try {
      final search = searchQuery.value.trim();
      final page = await _repository.getHarvestStock(
        page: 1,
        pageSize: pageSize,
        search: search,
        farmId: harvestFarmId.value,
        status: harvestStatus.value,
      );
      harvestItems.assignAll(page.results);
      harvestStats.value = page.stats;
      hvPage.value = 1;
      hvHasMore.value = page.count > page.results.length;
      _hvSearchApplied = search;
      hvLoaded.value = true;
    } catch (e) {
      errorMessage.value = _errorText(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMoreHarvest() async {
    if (isLoading.value || hvLoadingMore.value || !hvHasMore.value) return;
    try {
      hvLoadingMore(true);
      final page = await _repository.getHarvestStock(
        page: hvPage.value + 1,
        pageSize: pageSize,
        search: searchQuery.value.trim(),
        farmId: harvestFarmId.value,
        status: harvestStatus.value,
      );
      harvestItems.addAll(page.results);
      hvPage.value++;
      hvHasMore.value = harvestItems.length < page.count;
    } catch (_) {
      _showError('Could not load more harvest stock');
    } finally {
      hvLoadingMore(false);
    }
  }

  void setHarvestFarmFilter(int? farmId) {
    if (harvestFarmId.value == farmId) return;
    harvestFarmId.value = farmId;
    fetchHarvest(force: true);
  }

  void setHarvestStatusFilter(String? status) {
    if (harvestStatus.value == status) return;
    harvestStatus.value = status;
    fetchHarvest(force: true);
  }

  void clearHarvestFilters() {
    harvestFarmId.value = null;
    harvestStatus.value = null;
    clearSearch();
  }

  Future<String?> sellHarvestBatch({
    required HarvestStockItem item,
    required HarvestStockBatch batch,
    required String customerName,
    required double quantity,
    required double price,
    required double amountPaid,
    required String paymentMethod,
    String customerPhone = '',
  }) async {
    try {
      final total = quantity * price;
      final paymentStatus = amountPaid >= total
          ? 'Received'
          : amountPaid > 0
          ? 'Partial'
          : 'Pending';
      final result = await _formingRepository.recordBatchSale(
        splitId: item.id,
        batchIndex: batch.batchIndex,
        soldTo: customerName,
        quantitySold: quantity,
        soldAtPrice: price,
        soldTotal: total,
        paymentMethod: paymentMethod,
        paymentStatus: paymentStatus,
        amountPaid: amountPaid,
        directCustomerName: customerName,
        directCustomerPhone: customerPhone,
        quality: batch.quality,
        unit: batch.unit,
      );
      if (result['success'] != true) {
        return result['error']?.toString() ??
            result['message']?.toString() ??
            'Unable to record the batch sale.';
      }
      await Future.wait([fetchHarvest(force: true), fetchStats()]);
      return null;
    } catch (e) {
      return _errorText(e);
    }
  }

  /// Website recordCropLoss → POST /inventory/harvest-loss/.
  /// Returns null on success, error text on failure.
  Future<String?> recordLoss({
    required HarvestStockItem item,
    required double quantity,
    String? reason,
    String? date,
    double? estimatedValue,
    String? notes,
  }) async {
    try {
      await _repository.recordHarvestLoss(
        splitId: item.id,
        quantity: quantity,
        reason: reason,
        date: date,
        estimatedValue: estimatedValue,
        notes: notes,
      );
      await Future.wait([fetchHarvest(force: true), fetchStats()]);
      return null;
    } catch (e) {
      return _errorText(e);
    }
  }

  /// Website crop_loss_history_api → GET /inventory/harvest-loss/history/.
  Future<List<HarvestLossRecord>> getLossHistory(int? splitId) =>
      _repository.getHarvestLossHistory(splitId: splitId);

  Future<void> fetchStats() async {
    try {
      final data = await _repository.getStats();
      final wh = Map<String, dynamic>.from(data['warehouse'] ?? {});
      final vh = Map<String, dynamic>.from(data['machinery'] ?? {});
      warehouseCount.value = (wh['count'] ?? 0) as int;
      lowStockItems.value = (wh['low_stock_items'] ?? 0) as int;
      barnLocations.value = (wh['barn_locations'] ?? 0) as int;
      totalInventoryValue.value = ((wh['total_inventory_value'] ?? 0) as num)
          .toDouble();
      machineryCount.value = (vh['count'] ?? 0) as int;
      fleetCount.value = (vh['total_vehicles'] ?? 0) as int;
      toolsCount.value = (vh['total_tools'] ?? 0) as int;
      operationalCount.value = (vh['operational_count'] ?? 0) as int;
      maintenanceCount.value = (vh['maintenance_count'] ?? 0) as int;
    } catch (_) {
      // Stats are non-fatal; keep previous values.
    }
  }

  /// Website search box (debounced, server-side contains match).
  void onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      searchQuery.value = value.trim();
      _refetchCurrentTab();
    });
  }

  void clearSearch() {
    _searchDebounce?.cancel();
    searchController.clear();
    searchQuery.value = '';
    _refetchCurrentTab();
  }

  Future<void> _refetchCurrentTab() async {
    try {
      isLoading.value = true;
      switch (selectedTab.value) {
        case 0:
          await _fetchTab('warehouse');
        case 1:
          await _fetchTab('machinery');
        default:
          await fetchHarvest();
      }
    } catch (e) {
      errorMessage.value = _errorText(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchAllItemsForLog() async {
    try {
      final response = await _repository.getAllItems(pageSize: 100);
      allItems.value = response.results;
    } catch (_) {
      allItems.clear();
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // MUTATIONS (website parity: rental toggle, status, delete, log)
  // ═══════════════════════════════════════════════════════════════

  /// Website toggleFarmerRentalSwitch → toggle_inventory_rental.
  Future<String?> toggleRental(
    int itemId,
    bool available, {
    String? rentalPrice,
    String? rentalUnit,
  }) async {
    try {
      final data = await _repository.toggleRental(
        itemId: itemId,
        available: available,
        rentalPrice: rentalPrice,
        rentalUnit: rentalUnit,
      );
      if (data['success'] == true) {
        _patchVehicle(
          itemId,
          (i) => i.copyWith(
            rentalAvailable: data['rental_available'] == true,
            rentalPrice:
                data['rental_price']?.toString() ??
                rentalPrice ??
                i.rentalPrice,
            rentalUnit:
                data['rental_unit']?.toString() ?? rentalUnit ?? i.rentalUnit,
            status: (data['status'] as String?) ?? i.status,
          ),
        );
        await fetchStats();
        return data['message'] as String?;
      }
      return data['error'] as String?;
    } catch (e) {
      return 'Network error while updating rental status.';
    }
  }

  /// Website updateFarmerRentalStatus → update_inventory_status.
  Future<String?> updateToolStatus(int itemId, String status) async {
    try {
      final data = await _repository.updateStatus(
        itemId: itemId,
        status: status,
      );
      if (data['success'] == true) {
        _patchVehicle(itemId, (i) => i.copyWith(status: status));
        await fetchStats();
        return data['message'] as String?;
      }
      return data['error'] as String?;
    } catch (e) {
      return 'Network error while updating status.';
    }
  }

  /// Website delete_inventory → DELETE /inventory/{id}/.
  Future<String?> deleteInventoryItem(int itemId) async {
    try {
      await _repository.deleteInventory(itemId);
      warehouseItems.removeWhere((i) => i.id == itemId);
      vehicleItems.removeWhere((i) => i.id == itemId);
      allItems.removeWhere((i) => i.id == itemId);
      await fetchStats();
      return null;
    } catch (e) {
      return 'Failed to delete item.';
    }
  }

  void _patchVehicle(
    int itemId,
    InventoryItemModel Function(InventoryItemModel) patch,
  ) {
    final idx = vehicleItems.indexWhere((i) => i.id == itemId);
    if (idx != -1) {
      vehicleItems[idx] = patch(vehicleItems[idx]);
      return;
    }
    final whIdx = warehouseItems.indexWhere((i) => i.id == itemId);
    if (whIdx != -1) {
      warehouseItems[whIdx] = patch(warehouseItems[whIdx]);
    }
  }

  Future<void> addItem(InventoryItemModel item) async {
    await _repository.createInventory(item.toJson());
    await refreshInventory();
  }

  Future<void> addItemWithFiles({
    required Map<String, String> fields,
    Map<String, dynamic>? files,
  }) async {
    final fileMap = <String, dynamic>{};
    if (files != null) {
      fileMap.addAll(files);
    }
    await _repository.createInventoryWithFiles(
      fields: fields,
      files: fileMap.map((k, v) => MapEntry(k, v as dynamic)),
    );
    await refreshInventory();
  }

  Future<void> updateItemWithFiles({
    required int id,
    required Map<String, String> fields,
    Map<String, dynamic>? files,
  }) async {
    final fileMap = <String, http.MultipartFile>{};
    files?.forEach((k, v) {
      if (v is http.MultipartFile) fileMap[k] = v;
    });
    await _repository.updateInventoryWithFiles(
      id: id,
      fields: fields,
      files: fileMap,
    );
    await refreshInventory();
  }

  // ── Stock log (website add_stock_log modal + offcanvas history) ──

  Future<String?> addStockLog({
    required int itemId,
    required String action,
    required double quantity,
    required String logDate,
    String notes = '',
  }) async {
    try {
      await _repository.addStockLog(
        itemId: itemId,
        action: action,
        quantity: quantity,
        logDate: logDate,
        notes: notes,
      );
      await refreshInventory();
      return null;
    } catch (e) {
      return 'Failed to add stock log.';
    }
  }

  Future<void> fetchStockLogs(int itemId) async {
    try {
      isLoadingStockLogs.value = true;
      final data = await _repository.getStockLogs(itemId);
      stockLogItemName.value = (data['item_name'] as String?) ?? '';
      stockLogCurrentQty.value = ((data['current_qty'] ?? 0) as num).toDouble();
      stockLogUnit.value = (data['unit'] as String?) ?? '';
      stockLogs.value = List<Map<String, dynamic>>.from(
        (data['logs'] ?? []).map((e) => Map<String, dynamic>.from(e)),
      );
    } catch (_) {
      stockLogs.clear();
    } finally {
      isLoadingStockLogs.value = false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // FORM HELPERS (Add / Edit Inventory screen)
  // ═══════════════════════════════════════════════════════════════

  List<String> get farmNames => farms.map((f) => f.landName).toList();

  int? getFarmId(String? name) {
    if (name == null || name.isEmpty) return null;
    final found = farms.firstWhereOrNull((f) => f.landName == name);
    return found?.id;
  }

  Future<void> loadFarms() async {
    isLoadingFarms(true);
    try {
      final response = await _formingRepository.getActiveFarms();
      farms.value = response.results
          .map((land) => FarmModel(id: land.id, landName: land.name))
          .toList();
    } catch (_) {
      farms.value = [];
    } finally {
      isLoadingFarms(false);
    }
  }

  /// Returns the category value to send to the API based on selected category and layout type.
  /// Web mapping: Machinery → "Vehicles & Fleet", Tools → "Tool & Implements", Warehouse → inventory type name.
  String getCategoryValue(String selectedCategory, {String? inventoryType}) {
    if (selectedCategory == 'Machinery & Fleet') return 'Vehicles & Fleet';
    if (selectedCategory == 'Tools') return 'Tool & Implements';
    // Warehouse or custom category from API
    if (inventoryType != null && inventoryType.isNotEmpty) return inventoryType;
    return selectedCategory;
  }

  /// Returns the layout type for a given category name from API categories.
  String getLayoutType(String categoryName) {
    final found = dropdownCategories.firstWhereOrNull(
      (c) => c['name'] == categoryName,
    );
    return found?['layout_type'] ?? 'Warehouse';
  }

  /// Returns display names for the category selector (handles Warehouse Stock → Warehouse mapping).
  List<String> get categoryDisplayNames => dropdownCategories.map<String>((c) {
    final name = c['name'] as String? ?? '';
    if (name == 'Warehouse Stock') return 'Warehouse';
    return name;
  }).toList();

  /// Maps a display name back to the API category name.
  String getCategoryApiName(String displayName) {
    if (displayName == 'Warehouse') return 'Warehouse Stock';
    return displayName;
  }

  Future<void> fetchDropdownOptions() async {
    try {
      isLoadingDropdowns.value = true;
      final data = await _repository.getDropdownOptions();
      dropdownUnits.value = List<String>.from({
        for (final u in (data['units'] ?? [])) u as String,
      });
      dropdownTypes.value = List<String>.from({
        for (final t in (data['inventory_types'] ?? [])) t as String,
      });
      dropdownLocations.value = List<String>.from({
        for (final l in (data['locations'] ?? [])) l as String,
      });
      dropdownCategories.value = <Map<String, dynamic>>[];
      dropdownVendors.value = (data['vendors'] as List<dynamic>? ?? [])
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
      final seenNames = <String>{};
      for (final c in (data['categories'] ?? [])) {
        final map = Map<String, dynamic>.from(c);
        final name = map['name'] as String? ?? '';
        if (seenNames.add(name)) {
          dropdownCategories.add(map);
        }
      }
    } catch (_) {
      // Use defaults on failure
      dropdownUnits.value = [
        'Units',
        'Bags',
        'Kg',
        'Quintal',
        'Litres',
        'Tonnes',
        'Packs',
      ];
      dropdownLocations.value = [
        'Main Warehouse',
        'Field Storage',
        'Tool Shed',
        'Machinery Bay',
        'Other',
      ];
      dropdownVendors.clear();
    } finally {
      isLoadingDropdowns.value = false;
    }
  }

  Future<String?> quickAddLocation(String name) async {
    final existing = findQuickAddName(dropdownLocations, name);
    if (existing != null) return existing;
    final result = await _repository.quickAddLocation(
      name.trim().replaceAll(RegExp(r'\s+'), ' '),
    );
    if (result['success'] != true) {
      throw StateError(result['error']?.toString() ?? 'Unable to add location');
    }
    final locName = result['name'] as String;
    final canonical = findQuickAddName(dropdownLocations, locName) ?? locName;
    if (findQuickAddName(dropdownLocations, canonical) == null) {
      dropdownLocations.add(canonical);
    }
    return canonical;
  }

  Future<String?> quickAddInventoryType(String name) async {
    final existing = findQuickAddName(dropdownTypes, name);
    if (existing != null) return existing;
    final result = await _repository.quickAddInventoryType(
      name.trim().replaceAll(RegExp(r'\s+'), ' '),
    );
    if (result['success'] != true) {
      throw StateError(
        result['error']?.toString() ?? 'Unable to add inventory type',
      );
    }
    final typeName = result['name'] as String;
    final canonical = findQuickAddName(dropdownTypes, typeName) ?? typeName;
    if (findQuickAddName(dropdownTypes, canonical) == null) {
      dropdownTypes.add(canonical);
    }
    return canonical;
  }

  Future<String?> quickAddCategory(
    String name, {
    String layoutType = 'Warehouse',
  }) async {
    final existing = findQuickAddName(categoryDisplayNames, name);
    if (existing != null) return existing;
    final result = await _repository.quickAddCategory(
      name.trim().replaceAll(RegExp(r'\s+'), ' '),
      layoutType: layoutType,
    );
    if (result['success'] != true) {
      throw StateError(
        result['error']?.toString() ?? 'Unable to add inventory category',
      );
    }
    final catName = result['name'] as String;
    final canonical =
        findQuickAddName(categoryDisplayNames, catName) ?? catName;
    if (findQuickAddName(categoryDisplayNames, canonical) == null) {
      dropdownCategories.add({
        'id': result['id'] ?? 0,
        'name': canonical,
        'layout_type': result['layout_type'] ?? layoutType,
      });
    }
    return canonical;
  }

  Future<String?> quickAddUnit(String name) async {
    final existing = findQuickAddName(dropdownUnits, name);
    if (existing != null) return existing;
    final result = await _repository.quickAddUnit(
      name.trim().replaceAll(RegExp(r'\s+'), ' '),
    );
    if (result['success'] != true) {
      throw StateError(result['error']?.toString() ?? 'Unable to add unit');
    }
    final unitName = result['name'] as String;
    final canonical = findQuickAddName(dropdownUnits, unitName) ?? unitName;
    if (findQuickAddName(dropdownUnits, canonical) == null) {
      dropdownUnits.add(canonical);
    }
    return canonical;
  }

  Future<Map<String, dynamic>?> quickAddVendor(String name) async {
    final existing = dropdownVendors.firstWhereOrNull(
      (vendor) =>
          normalizeQuickAddName(vendor['vendor_name']?.toString() ?? '') ==
          normalizeQuickAddName(name),
    );
    if (existing != null) return existing;
    final result = await _repository.quickAddVendor(
      name.trim().replaceAll(RegExp(r'\s+'), ' '),
    );
    if (result['success'] != true) {
      throw StateError(result['error']?.toString() ?? 'Unable to add vendor');
    }
    final savedName = result['vendor_name']?.toString() ?? name;
    final canonical =
        dropdownVendors.firstWhereOrNull(
          (vendor) =>
              normalizeQuickAddName(vendor['vendor_name']?.toString() ?? '') ==
              normalizeQuickAddName(savedName),
        ) ??
        <String, dynamic>{
          'id': result['id'],
          'vendor_name': savedName,
          'business_name': '',
        };
    if (!dropdownVendors.any((vendor) => vendor['id'] == canonical['id'])) {
      dropdownVendors.add(canonical);
    }
    return canonical;
  }

  void changeTab(int index) {
    if (selectedTab.value == index) return;
    selectedTab.value = index;
    // Refetch the target tab only when the applied search is stale.
    final search = searchQuery.value.trim();
    final applied = switch (index) {
      0 => _whSearchApplied,
      1 => _vhSearchApplied,
      _ => _hvSearchApplied,
    };
    if (applied != search) {
      _refetchCurrentTab();
    } else if (index == 2 && !hvLoaded.value) {
      fetchHarvest();
    }
  }

  String _errorText(Object error) =>
      error.toString().replaceFirst(RegExp(r'^Exception: '), '').trim();

  void _showError(String message) {
    Get.snackbar(
      'Error',
      message,
      backgroundColor: Colors.redAccent,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
