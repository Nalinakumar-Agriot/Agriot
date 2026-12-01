import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../registration/model/dropdown_item.dart';
import '../model/consumption_utility_model.dart';
import '../model/land.dart';
import '../repository/forming_repository.dart';
import '../../../../core/app_colors.dart';

class ConsumptionController extends GetxController {
  final FormingRepository _repository = Get.find();

  final formKey = GlobalKey<FormState>();
  final quantityController = TextEditingController();
  final unitPriceController = TextEditingController();
  final notesController = TextEditingController();
  final vehicleNameController = TextEditingController(
    text: 'Tractor Fuel Consumption',
  );
  final toolNameController = TextEditingController(
    text: 'Screw Driver / Equipment',
  );

  // Resource type: 0=Warehouse, 1=Vehicle, 2=Tool
  final selectedTabIndex = 0.obs;
  String get resourceType {
    switch (selectedTabIndex.value) {
      case 1:
        return 'Vehicle & Fleet';
      case 2:
        return 'Tools & Equipment';
      default:
        return 'Warehouse';
    }
  }

  // All utilities from API
  final RxList<ConsumptionUtility> allUtilities = <ConsumptionUtility>[].obs;

  // Filtered lists by category
  final RxList<ConsumptionUtility> warehouseUtilities =
      <ConsumptionUtility>[].obs;
  final RxList<ConsumptionUtility> vehicleUtilities =
      <ConsumptionUtility>[].obs;
  final RxList<ConsumptionUtility> toolUtilities = <ConsumptionUtility>[].obs;

  final Rx<ConsumptionUtility?> selectedUtility = Rx<ConsumptionUtility?>(null);
  final Rx<ConsumptionUtility?> selectedVehicle = Rx<ConsumptionUtility?>(null);
  final Rx<ConsumptionUtility?> selectedTool = Rx<ConsumptionUtility?>(null);
  final Rx<Land?> selectedFarm = Rx<Land?>(null);
  final RxList<Land> farms = <Land>[].obs;
  final RxBool isLoadingUtilities = false.obs;
  final RxBool isLoadingFarms = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxDouble totalAmount = 0.0.obs;

  final RxList<AppDropdownItem> cropSplits = <AppDropdownItem>[].obs;
  final Rx<AppDropdownItem?> selectedCropSplit = Rx<AppDropdownItem?>(null);
  final RxBool isLoadingCropSplits = false.obs;

  // Farm / crop passed in from the Farm Profile or Crop Profile screen
  int? initialFarmId;
  int? initialCropId;
  bool _initialSelectionDone = false;

  void _updateTotalAmount() {
    final quantity = double.tryParse(quantityController.text) ?? 0;
    final unitPrice = _getCurrentUnitPrice();
    totalAmount.value = quantity * unitPrice;
  }

  double _getCurrentUnitPrice() {
    switch (selectedTabIndex.value) {
      case 1:
        if (selectedVehicle.value != null && unitPriceController.text.isEmpty) {
          return selectedVehicle.value!.unitPrice;
        }
        return double.tryParse(unitPriceController.text) ?? 0;
      case 2:
        if (selectedTool.value != null && unitPriceController.text.isEmpty) {
          return selectedTool.value!.unitPrice;
        }
        return double.tryParse(unitPriceController.text) ?? 0;
      default:
        if (selectedUtility.value != null && unitPriceController.text.isEmpty) {
          return selectedUtility.value!.unitPrice;
        }
        return double.tryParse(unitPriceController.text) ?? 0;
    }
  }

  String get _currentUnit {
    switch (selectedTabIndex.value) {
      case 1:
        return 'Liters';
      case 2:
        return 'Hours';
      default:
        return selectedUtility.value?.unit ?? 'Units';
    }
  }

  @override
  void onInit() {
    super.onInit();
    quantityController.addListener(_updateTotalAmount);
    unitPriceController.addListener(_updateTotalAmount);
    loadUtilities();
    _readInitialArgs();
    _applyInitialSelection();
  }

  void _readInitialArgs() {
    final args = Get.arguments;
    if (args is Map<String, dynamic>) {
      initialFarmId = args['farmId'] as int?;
      initialCropId = (args['cropId'] ?? args['splitId']) as int?;
    } else if (args is int) {
      initialFarmId = args;
    }
  }

  /// Pre-selects the farm (and crop split) this screen was opened from,
  /// e.g. "Log Usage" on the Farm Profile or Crop Profile screen.
  Future<void> _applyInitialSelection() async {
    if (_initialSelectionDone) return;
    _initialSelectionDone = true;

    await loadFarms();

    final farmId = initialFarmId;
    if (farmId == null || farmId <= 0) return;

    if (selectedFarm.value == null) {
      final farm = await _resolveFarm(farmId);
      if (farm != null) selectedFarm.value = farm;
    }

    await loadCropSplits(farmId);

    final cropId = initialCropId;
    if (cropId == null || cropId <= 0 || selectedCropSplit.value != null) {
      return;
    }
    final crop = cropSplits.firstWhereOrNull((c) => c.id == cropId);
    if (crop != null) selectedCropSplit.value = crop;
  }

  /// Resolves a farm into an item of [farms], calling the farm detail
  /// endpoint only when the farm is missing from the loaded list, so the
  /// dropdown always has the exact instance it is showing selected.
  Future<Land?> _resolveFarm(int farmId) async {
    final existing = farms.firstWhereOrNull((f) => f.id == farmId);
    if (existing != null) return existing;
    try {
      final land = await _repository.getLandDetails(farmId);
      if (land.id <= 0) return null;
      if (!farms.any((f) => f.id == land.id)) farms.add(land);
      return farms.firstWhereOrNull((f) => f.id == land.id) ?? land;
    } catch (_) {
      return null;
    }
  }

  @override
  void onClose() {
    quantityController.dispose();
    unitPriceController.dispose();
    notesController.dispose();
    vehicleNameController.dispose();
    toolNameController.dispose();
    super.onClose();
  }

  Future<void> loadUtilities() async {
    isLoadingUtilities(true);
    try {
      final result = await _repository.getConsumptionUtilities();
      allUtilities.assignAll(result);
      _filterUtilitiesByCategory();
    } catch (_) {
    } finally {
      isLoadingUtilities(false);
    }
  }

  void _filterUtilitiesByCategory() {
    warehouseUtilities.clear();
    vehicleUtilities.clear();
    toolUtilities.clear();
    for (final u in allUtilities) {
      final cat = u.category.toLowerCase();
      if (cat.contains('vehicle') ||
          cat.contains('fleet') ||
          cat.contains('machin') ||
          cat.contains('tractor') ||
          cat.contains('harvester')) {
        vehicleUtilities.add(u);
      } else if (cat.contains('tool') ||
          cat.contains('equip') ||
          cat.contains('spray') ||
          cat.contains('pump') ||
          cat.contains('rotavat')) {
        toolUtilities.add(u);
      } else {
        warehouseUtilities.add(u);
      }
    }
  }

  Future<void> loadFarms() async {
    isLoadingFarms(true);
    try {
      final result = await _repository.getActiveFarms();
      farms.assignAll(result.results);
    } catch (_) {
    } finally {
      isLoadingFarms(false);
    }
  }

  Future<void> loadCropSplits(int farmId) async {
    // The previous farm's crop no longer belongs to the new list
    selectedCropSplit.value = null;
    isLoadingCropSplits(true);
    try {
      final result = await _repository.getCropSplits(
        farmId: farmId,
        pageSize: 100,
      );
      cropSplits.assignAll(
        result.results.map((s) => AppDropdownItem(id: s.id, name: s.cropName)),
      );
    } catch (_) {
    } finally {
      isLoadingCropSplits(false);
    }
  }

  void onUtilityChanged(ConsumptionUtility? utility) {
    selectedUtility.value = utility;
    if (utility != null) {
      if (unitPriceController.text.isEmpty) {
        unitPriceController.text = utility.unitPrice.toString();
      }
    }
    _updateTotalAmount();
  }

  void onVehicleChanged(ConsumptionUtility? vehicle) {
    selectedVehicle.value = vehicle;
    if (vehicle != null) {
      vehicleNameController.text = vehicle.itemName;
      if (unitPriceController.text.isEmpty || selectedVehicle.value != null) {
        unitPriceController.text = vehicle.unitPrice.toString();
      }
    }
    _updateTotalAmount();
  }

  void onToolChanged(ConsumptionUtility? tool) {
    selectedTool.value = tool;
    if (tool != null) {
      toolNameController.text = tool.itemName;
      if (unitPriceController.text.isEmpty || selectedTool.value != null) {
        unitPriceController.text = tool.unitPrice.toString();
      }
    }
    _updateTotalAmount();
  }

  Future<void> submit(int defaultFarmId) async {
    if (!formKey.currentState!.validate()) return;

    final farm = selectedFarm.value;
    if (farm == null) {
      Get.snackbar(
        'Error',
        'Please select a target field location',
        backgroundColor: const Color(0xFFBA1A1A),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final quantity = quantityController.text.trim();
    if (quantity.isEmpty || double.tryParse(quantity) == null) {
      Get.snackbar(
        'Error',
        'Please enter a valid quantity',
        backgroundColor: const Color(0xFFBA1A1A),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final quantityValue = double.tryParse(quantity) ?? 0;
    if (quantityValue <= 0) {
      Get.snackbar(
        'Error',
        'Quantity must be greater than zero',
        backgroundColor: const Color(0xFFBA1A1A),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    // Validate item selection per tab
    if (selectedTabIndex.value == 0 && selectedUtility.value == null) {
      Get.snackbar(
        'Error',
        'Please select a warehouse item',
        backgroundColor: const Color(0xFFBA1A1A),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    isSubmitting(true);
    try {
      final unitPrice = _getCurrentUnitPrice();
      final totalCost = quantityValue * unitPrice;
      final unit = _currentUnit;

      String assetName;
      int? inventoryItemId;

      switch (selectedTabIndex.value) {
        case 1:
          assetName = vehicleNameController.text.trim().isNotEmpty
              ? vehicleNameController.text.trim()
              : 'Tractor Fuel Consumption';
          inventoryItemId = selectedVehicle.value?.id;
          break;
        case 2:
          assetName = toolNameController.text.trim().isNotEmpty
              ? toolNameController.text.trim()
              : 'Screw Driver / Equipment';
          inventoryItemId = selectedTool.value?.id;
          break;
        default:
          assetName = selectedUtility.value?.itemName ?? 'Warehouse Consumable';
          inventoryItemId = selectedUtility.value?.id;
      }

      final quantityMetric = '$quantity $unit';
      final notes = '$resourceType Resource Consumption';

      await _repository.createConsumption(
        farmId: farm.id,
        activityType: 'Resource Consumption',
        assetName: assetName,
        quantityMetric: quantityMetric,
        operatorName: 'Field Operations',
        notes: notes,
        amount: totalCost,
        cropSplitId: selectedCropSplit.value?.id,
        inventoryItemId: inventoryItemId,
      );
      Get.back(result: true);
      Get.snackbar(
        'Success',
        'Consumption logged successfully',
        backgroundColor: AppColors.primary,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString().replaceFirst('Exception: ', ''),
        backgroundColor: const Color(0xFFBA1A1A),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSubmitting(false);
    }
  }
}
