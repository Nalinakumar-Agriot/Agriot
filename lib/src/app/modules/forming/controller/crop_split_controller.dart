import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import '../../../service/utils/utils.dart';
import '../../registration/binding/registration_binding.dart';
import '../../registration/model/dropdown_item.dart';
import '../../registration/view/screen/location_picker_view.dart';
import '../model/crop_split_model.dart';
import '../repository/forming_repository.dart';
import '../../../../core/app_colors.dart';
import '../../../service/utils/pop_messages.dart';
import '../../../controller/module_management_controller.dart';
import '../../../../core/quick_add_bottom_sheet.dart';
import '../../../../core/quick_add_utils.dart';

class CropSplitController extends GetxController {
  final FormingRepository _repository = Get.find();
  final ModuleManagementController module = Get.find();

  final formKey = GlobalKey<FormState>();
  final acreageController = TextEditingController();
  final durationMinController = TextEditingController();
  final durationMaxController = TextEditingController();
  final methodController = TextEditingController();
  final sowingDateController = TextEditingController();
  final rowCountController = TextEditingController();
  final plantCountController = TextEditingController();
  final expectedYieldController = TextEditingController();
  final seedDetailsController = TextEditingController();
  final plantSpacingController = TextEditingController();
  final cropNotesController = TextEditingController();
  final cropLatitudeController = TextEditingController();
  final cropLongitudeController = TextEditingController();
  // final totalFlushesController = TextEditingController(text: '1');

  final Rx<AppDropdownItem?> selectedCrop = Rx<AppDropdownItem?>(null);
  final Rx<AppDropdownItem?> selectedSupervisor = Rx<AppDropdownItem?>(null);
  final RxList<AppDropdownItem> selectedSupervisors = <AppDropdownItem>[].obs;
  final Rx<AppDropdownItem?> selectedCropCategory = Rx<AppDropdownItem?>(null);
  final Rx<AppDropdownItem?> selectedCropVariety = Rx<AppDropdownItem?>(null);
  final Rx<AppDropdownItem?> selectedCropQuality = Rx<AppDropdownItem?>(null);
  final Rx<AppDropdownItem?> selectedYieldUnit = Rx<AppDropdownItem?>(null);
  final Rx<AppDropdownItem?> selectedCropPattern = Rx<AppDropdownItem?>(null);
  final Rx<String?> selectedHarvestType = Rx<String?>('single');

  final RxList<AppDropdownItem> cropTypes = <AppDropdownItem>[].obs;
  final RxList<AppDropdownItem> cropCategories = <AppDropdownItem>[].obs;
  final RxList<AppDropdownItem> cropPatterns = <AppDropdownItem>[].obs;
  final RxList<AppDropdownItem> cropVarieties = <AppDropdownItem>[].obs;
  final RxList<AppDropdownItem> cropQualities = <AppDropdownItem>[].obs;
  final RxList<AppDropdownItem> yieldUnits = <AppDropdownItem>[].obs;
  final RxList<AppDropdownItem> supervisors = <AppDropdownItem>[].obs;

  final RxBool isLoadingCropTypes = true.obs;
  final RxBool isLoadingCropCategories = false.obs;
  final RxBool isLoadingCropPatterns = false.obs;
  final RxBool isLoadingCropVarieties = false.obs;
  final RxBool isLoadingCropQualities = false.obs;
  final RxBool isLoadingYieldUnits = false.obs;
  final RxBool isLoadingSupervisors = true.obs;
  final RxBool isSubmitting = false.obs;
  final RxBool autoGenerateTasks = true.obs;
  final RxBool hasAdvancedDetails = false.obs;
  final RxBool isEditMode = false.obs;
  final RxInt editingSplitId = 0.obs;

  // Farm boundary (restriction polygon) + crop geo-marks
  final RxList<LatLng?> farmBoundary = <LatLng>[].obs;
  final RxList<LatLng?> cropCoordinates = <LatLng>[].obs;
  final RxList geoMarks = [].obs;
  // Sibling crops' boundaries on the same farm (display only).
  final RxList<List<LatLng>> otherCropBoundaries = <List<LatLng>>[].obs;
  final RxList<String> otherCropNames = <String>[].obs;
  int _boundaryFarmId = 0;

  final RxString acreageError = ''.obs;
  final RxString cropError = ''.obs;
  final RxBool isAcreageInvalid = false.obs;
  final RxDouble maxCropAcreage = 0.0.obs;
  final RxBool isAcreageLimitReady = false.obs;
  double? _createUnallocatedAcreage;
  int _editingFarmId = 0;
  double? _editingCropAcres;
  bool _editingCropIsActive = true;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map<String, dynamic>) {
      _editingFarmId = int.tryParse(args['farmId']?.toString() ?? '') ?? 0;
      final splitId = int.tryParse(args['cropSplitId']?.toString() ?? '');
      if (splitId != null && splitId > 0) {
        isEditMode.value = true;
        editingSplitId.value = splitId;
      }
      final unallocated = _toFiniteDouble(args['unallocated']);
      if (unallocated != null && unallocated >= 0) {
        _createUnallocatedAcreage = unallocated;
        if (!isEditMode.value) {
          maxCropAcreage.value = unallocated;
          isAcreageLimitReady.value = true;
        }
      }
    }
    isAcreageInvalid.value = true;
    fetchAvailableAcres();
    _loadAllData().then((_) {
      if (isEditMode.value) {
        return loadCropSplitDetails().then((_) => _loadEditAcreageLimit());
      }
    });
    // sowingDateController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  Future<void> _loadAllData() async {
    await Future.wait([
      loadCropTypes(),
      loadCropCategories(),
      loadCropPatterns(),
      loadSupervisors(),
      loadCropVarieties(),
      loadCropQualities(),
      loadYieldUnits(),
    ]);
  }

  Future<void> fetchAvailableAcres() async {
    await showLandLimitWarningOnPageOpen();
  }

  Future<void> showLandLimitWarningOnPageOpen() async {
    if (isEditMode.value) return;

    await module.showLimitWarning(
      resource: 'crop',
      title: 'Crop limit reached',
      message:
          'Please update your subscription, as you have reached your Crop limit.',
    );
  }

  @override
  void onClose() {
    acreageController.dispose();
    durationMinController.dispose();
    durationMaxController.dispose();
    methodController.dispose();
    sowingDateController.dispose();
    rowCountController.dispose();
    plantCountController.dispose();
    expectedYieldController.dispose();
    seedDetailsController.dispose();
    plantSpacingController.dispose();
    cropNotesController.dispose();
    cropLatitudeController.dispose();
    cropLongitudeController.dispose();
    // totalFlushesController.dispose();
    super.onClose();
  }

  /// Mirrors the website: switching to Multiple Harvest defaults the
  /// planned flushes to 3, switching back to Single resets it to 1.
  void setHarvestType(String? value) {
    selectedHarvestType.value = value;
    // final isMultiple = _isMultipleHarvest(value);
    // if (isMultiple) {
    //   final current = int.tryParse(totalFlushesController.text.trim());
    //   if (current == null || current < 1) {
    //     totalFlushesController.text = '3';
    //   }
    // } else {
    //   totalFlushesController.text = '1';
    // }
  }

  // bool _isMultipleHarvest(String? type) =>
  //     type == 'multiple' || type == 'Multiple Harvest';

  // int get totalFlushes {
  //   final parsed = int.tryParse(totalFlushesController.text.trim()) ?? 1;
  //   return parsed.clamp(1, 50);
  // }

  double? _toFiniteDouble(dynamic value) {
    final parsed = double.tryParse(value?.toString().trim() ?? '');
    return parsed != null && parsed.isFinite ? parsed : null;
  }

  Future<void> _loadEditAcreageLimit() async {
    try {
      final split = await _repository.getCropSplitDetails(editingSplitId.value);
      final farmId = _editingFarmId > 0 ? _editingFarmId : split.farm;
      if (farmId <= 0 || split.farm != farmId) {
        _setAcreageLimitError('Unable to verify the farm acreage.');
        return;
      }
      _editingFarmId = farmId;
      final farm = await _repository.getFarmDetailJson(farmId);
      final farmArea = _toFiniteDouble(farm['total_area']);
      final allocated = _toFiniteDouble(farm['allocated_acres']);
      final currentCropArea = _toFiniteDouble(split.acreage);
      if (farmArea == null ||
          allocated == null ||
          currentCropArea == null ||
          farmArea <= 0 ||
          allocated < 0 ||
          currentCropArea <= 0) {
        _setAcreageLimitError('Unable to verify the farm acreage.');
        return;
      }

      _editingCropAcres = currentCropArea;
      _editingCropIsActive = split.stage.trim().toLowerCase() != 'inactive';
      _setEditAcreageLimit(farmArea, allocated);
      validateAcreage(_createUnallocatedAcreage ?? 0, acreageController.text);
    } catch (e) {
      debugPrint('loadEditAcreageLimit error: $e');
      _setAcreageLimitError('Unable to verify the farm acreage.');
    }
  }

  void _setEditAcreageLimit(double farmArea, double allocated) {
    final currentCropArea = _editingCropAcres;
    if (farmArea <= 0 ||
        allocated < 0 ||
        (_editingCropIsActive &&
            (currentCropArea == null || currentCropArea <= 0))) {
      _setAcreageLimitError('Unable to verify the farm acreage.');
      return;
    }

    maxCropAcreage.value = _editingCropIsActive
        ? (farmArea - allocated + currentCropArea!).clamp(0.0, farmArea)
        : farmArea;
    isAcreageLimitReady.value = true;
  }

  Future<void> _refreshAcreageLimit(int farmId) async {
    if (farmId <= 0) {
      throw StateError('Unable to verify the farm acreage.');
    }

    final farm = await _repository.getFarmDetailJson(farmId);
    final farmArea = _toFiniteDouble(farm['total_area']);
    final allocated = _toFiniteDouble(farm['allocated_acres']);
    if (farmArea == null ||
        farmArea <= 0 ||
        allocated == null ||
        allocated < 0) {
      throw StateError('Unable to verify the farm acreage.');
    }

    if (isEditMode.value) {
      final split = await _repository.getCropSplitDetails(editingSplitId.value);
      if (split.farm != farmId) {
        throw StateError('The crop no longer belongs to this farm.');
      }

      _editingFarmId = farmId;
      _editingCropAcres = _toFiniteDouble(split.acreage);
      _editingCropIsActive = split.stage.trim().toLowerCase() != 'inactive';
      _setEditAcreageLimit(farmArea, allocated);
      if (!isAcreageLimitReady.value) {
        throw StateError(acreageError.value);
      }
    } else {
      _createUnallocatedAcreage = (farmArea - allocated).clamp(0.0, farmArea);
      maxCropAcreage.value = _createUnallocatedAcreage!;
      isAcreageLimitReady.value = true;
    }
  }

  void _setAcreageLimitError(String message) {
    isAcreageLimitReady.value = false;
    acreageError.value = message;
    isAcreageInvalid.value = true;
  }

  void validateAcreage(double unallocated, String value) {
    if (!isEditMode.value &&
        _createUnallocatedAcreage == null &&
        unallocated.isFinite &&
        unallocated >= 0) {
      _createUnallocatedAcreage = unallocated;
      maxCropAcreage.value = unallocated;
      isAcreageLimitReady.value = true;
    }

    final acreageLimit = isEditMode.value
        ? (isAcreageLimitReady.value ? maxCropAcreage.value : null)
        : (_createUnallocatedAcreage ?? unallocated);

    if (acreageLimit == null || !acreageLimit.isFinite || acreageLimit < 0) {
      _setAcreageLimitError('Unable to verify the available farm acreage.');
      return;
    }
    if (value.trim().isEmpty) {
      acreageError.value = 'Please enter acreage';
      isAcreageInvalid.value = true;
      return;
    }

    final entered = _toFiniteDouble(value);
    if (entered == null) {
      acreageError.value = 'Enter a valid acreage';
      isAcreageInvalid.value = true;
      return;
    }
    if (entered <= 0) {
      acreageError.value = 'Acreage must be greater than zero';
      isAcreageInvalid.value = true;
      return;
    }
    if (entered > acreageLimit) {
      acreageError.value =
          'Exceeds available acreage (${acreageLimit.toStringAsFixed(2)} Ac)';
      isAcreageInvalid.value = true;
      return;
    }

    acreageError.value = '';
    isAcreageInvalid.value = false;
  }

  Future<void> loadCropTypes() async {
    isLoadingCropTypes(true);
    try {
      final types = await _repository.getCropTypeOptions();
      cropTypes.assignAll(types);
    } catch (e) {
      debugPrint('loadCropTypes error: $e');
    } finally {
      isLoadingCropTypes(false);
    }
  }

  Future<void> loadCropCategories() async {
    isLoadingCropCategories(true);
    try {
      final types = await _repository.getCropCategoryOptions();
      cropCategories.assignAll(types);
    } catch (e) {
      debugPrint('loadCropCategories error: $e');
    } finally {
      isLoadingCropCategories(false);
    }
  }

  Future<void> loadCropPatterns() async {
    isLoadingCropPatterns(true);
    try {
      final types = await _repository.getCropPatternOptions();
      cropPatterns.assignAll(types);
    } catch (e) {
      debugPrint('loadCropPatterns error: $e');
    } finally {
      isLoadingCropPatterns(false);
    }
  }

  Future<void> loadCropVarieties() async {
    isLoadingCropVarieties(true);
    try {
      final types = await _repository.getCropVarietyOptions();
      cropVarieties.assignAll(types);
    } catch (e) {
      debugPrint('loadCropVarieties error: $e');
    } finally {
      isLoadingCropVarieties(false);
    }
  }

  Future<void> loadCropQualities() async {
    isLoadingCropQualities(true);
    try {
      final types = await _repository.getCropQualityOptions();
      cropQualities.assignAll(types);
    } catch (e) {
      debugPrint('loadCropQualities error: $e');
    } finally {
      isLoadingCropQualities(false);
    }
  }

  Future<void> loadYieldUnits() async {
    isLoadingYieldUnits(true);
    try {
      final types = await _repository.getYieldUnitOptions();
      yieldUnits.assignAll(types);
    } catch (e) {
      debugPrint('loadYieldUnits error: $e');
    } finally {
      isLoadingYieldUnits(false);
    }
  }

  Future<void> loadSupervisors() async {
    isLoadingSupervisors(true);
    try {
      final list = await _repository.getSupervisors();
      supervisors.assignAll(list);
    } catch (e) {
      debugPrint('loadSupervisors error: $e');
    }
    isLoadingSupervisors(false);
  }

  /// Loads the farm's boundary (geo_marks) once per farm so the crop
  /// coordinates picker can restrict taps to inside the farm polygon.
  Future<void> ensureFarmBoundary(int farmId) async {
    if (farmId == 0 || _boundaryFarmId == farmId) return;
    _boundaryFarmId = farmId;
    try {
      final farm = await _repository.getFarmDetailJson(farmId);
      final geo = farm['geo_marks'];
      if (geo is List && geo.isNotEmpty) {
        farmBoundary.value = parseLatLngListFromString(geo).toList();
      }
    } catch (e) {
      debugPrint('ensureFarmBoundary error: $e');
    }
    await _loadOtherCropBoundaries(farmId);
  }

  /// Loads every other crop split's boundary on this farm so the picker
  /// and the field preview can show them alongside the crop being edited.
  Future<void> _loadOtherCropBoundaries(int farmId) async {
    try {
      final response = await _repository.getCropSplits(
        farmId: farmId,
        pageSize: 100,
      );
      final boundaries = <List<LatLng>>[];
      final names = <String>[];
      for (final split in response.results) {
        if (split.id == editingSplitId.value) continue;
        final geo = split.geoMarks;
        if (geo == null || geo.isEmpty) continue;
        final points = parseLatLngListFromString(
          geo,
        ).whereType<LatLng>().toList();
        if (points.length < 3) continue;
        boundaries.add(points);
        names.add(
          split.cropName.isNotEmpty
              ? split.cropName
              : 'Crop ${boundaries.length}',
        );
      }
      otherCropBoundaries.assignAll(boundaries);
      otherCropNames.assignAll(names);
    } catch (e) {
      debugPrint('load other crop boundaries error: $e');
    }
  }

  /// Opens the map picker with the farm boundary as the restriction
  /// polygon — taps outside the farm are rejected by LandPickerController.
  Future<void> pickLocation() async {
    if (farmBoundary.isEmpty) {
      showWarning(
        'Mark the farm boundary on the farm first — crop marks must stay inside it',
      );
      return;
    }
    try {
      final location = await Get.to(
        const LandPickerView(),
        arguments: {
          'land': farmBoundary,
          if (cropCoordinates.isNotEmpty) 'crop': cropCoordinates,
          if (otherCropBoundaries.isNotEmpty)
            'priviese_crop': otherCropBoundaries.toList(),
          if (otherCropNames.isNotEmpty)
            'priviese_crop_names': otherCropNames.toList(),
        },
        binding: LandPickerViewerBinding(),
      );
      if (location != null) {
        cropCoordinates.value = parseLatLngListFromString(location).toList();
        geoMarks.value = location;
        // Keep Sector Lat/Lng in sync with the picked boundary's first
        // point — rounded to 8 dp to match the backend DecimalField.
        cropLatitudeController.text = _coordText(location[0][0]);
        cropLongitudeController.text = _coordText(location[0][1]);
      }
    } catch (e) {
      showError('Failed to pick location');
    }
  }

  /// Formats a coordinate to a plain string with at most 8 decimals so
  /// DRF's DecimalField (max_digits=18, decimal_places=8) accepts it.
  String _coordText(dynamic v) => ((v as num).toDouble()).toStringAsFixed(8);

  String? _normalizedCoord(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return null;
    final value = double.tryParse(text);
    return value == null ? text : value.toStringAsFixed(8);
  }

  void showQuickAddCropCategory() {
    _showDropdownQuickAdd(
      title: 'Crop Category',
      hint: 'Vegetables, Cereals',
      items: cropCategories,
      selectedItem: selectedCropCategory,
      submit: _repository.quickAddCropCategory,
      idKey: 'id',
    );
  }

  void showQuickAddCrop() {
    _showDropdownQuickAdd(
      title: 'Crop',
      hint: 'Tomato, Cotton, Sugarcane',
      items: cropTypes,
      selectedItem: selectedCrop,
      submit: _repository.quickAddCrop,
      idKey: 'crop_type_id',
    );
  }

  void showQuickAddCropPattern() {
    _showDropdownQuickAdd(
      title: 'Crop Pattern',
      hint: 'Monoculture, Intercropping',
      items: cropPatterns,
      selectedItem: selectedCropPattern,
      submit: _repository.quickAddCropPattern,
      idKey: 'id',
    );
  }

  void showQuickAddCropVariety() {
    _showDropdownQuickAdd(
      title: 'Crop Variety',
      hint: 'Hybrid, Organic, Heirloom',
      items: cropVarieties,
      selectedItem: selectedCropVariety,
      submit: _repository.quickAddCropVariety,
      idKey: 'id',
    );
  }

  void showQuickAddCropQuality() {
    _showDropdownQuickAdd(
      title: 'Crop Quality',
      hint: 'Premium, Grade A, Grade B',
      items: cropQualities,
      selectedItem: selectedCropQuality,
      submit: _repository.quickAddCropQuality,
      idKey: 'id',
    );
  }

  void _showDropdownQuickAdd({
    required String title,
    required String hint,
    required RxList<AppDropdownItem> items,
    required Rx<AppDropdownItem?> selectedItem,
    required Future<Map<String, dynamic>> Function(String name) submit,
    required String idKey,
  }) {
    showQuickAddBottomSheet(
      title: title,
      hint: hint,
      existingItems: items.map((item) => item.name).toList(),
      onSubmit: (name) async {
        final data = await submit(name);
        if (data['success'] != true) {
          showError(data['error']?.toString() ?? 'Failed to add $title');
          return null;
        }

        final savedName = data['name']?.toString() ?? name;
        if (!_addAndSelectQuickAddedItem(
          items: items,
          selectedItem: selectedItem,
          id: data[idKey],
          name: savedName,
        )) {
          showError('The $title was saved, but its ID was invalid.');
          return null;
        }
        return selectedItem.value!.name;
      },
      onSelect: (name) async {
        final existing = items.firstWhereOrNull(
          (item) =>
              normalizeQuickAddName(item.name) == normalizeQuickAddName(name),
        );
        if (existing == null) return null;
        selectedItem.value = existing;
        return existing.name;
      },
    );
  }

  bool _addAndSelectQuickAddedItem({
    required RxList<AppDropdownItem> items,
    required Rx<AppDropdownItem?> selectedItem,
    required dynamic id,
    required String name,
  }) {
    final existingByName = items.firstWhereOrNull(
      (item) => normalizeQuickAddName(item.name) == normalizeQuickAddName(name),
    );
    if (existingByName != null) {
      selectedItem.value = existingByName;
      return true;
    }

    final itemId = int.tryParse(id?.toString() ?? '');
    if (itemId == null || itemId <= 0) return false;

    final item =
        items.firstWhereOrNull((existing) => existing.id == itemId) ??
        AppDropdownItem(id: itemId, name: name);
    if (!items.any((existing) => existing.id == itemId)) {
      items.add(item);
    }
    selectedItem.value = item;
    return true;
  }

  Future<void> loadCropSplitDetails() async {
    try {
      final detail = await _repository.getCropSplitDetails(
        editingSplitId.value,
      );
      if (_editingFarmId <= 0) _editingFarmId = detail.farm;
      _populateFormWithExistingData(detail);
    } catch (e) {
      debugPrint('loadCropSplitDetails error: $e');
    }
  }

  void _populateFormWithExistingData(CropSplitModel? split) {
    acreageController.text = split?.acreage.toString() ?? '';
    methodController.text = split?.cultivationMethod.toString() ?? '';
    sowingDateController.text =
        split?.startDate ?? DateFormat('yyyy-MM-dd').format(DateTime.now());
    rowCountController.text = split?.rowCount?.toString() ?? '';
    plantCountController.text = split?.plantCount?.toString() ?? '';
    expectedYieldController.text = split?.expectedYield?.toString() ?? '';
    seedDetailsController.text = split?.seedDetails?.toString() ?? '';
    plantSpacingController.text = split?.plantSpacing?.toString() ?? '';
    cropNotesController.text = split?.cropNotes?.toString() ?? '';
    cropLatitudeController.text = split?.cropLatitude?.toString() ?? '';
    cropLongitudeController.text = split?.cropLongitude?.toString() ?? '';
    final geoRaw = split?.geoMarks;
    if (geoRaw != null && geoRaw.isNotEmpty) {
      geoMarks.value = List.from(geoRaw);
      cropCoordinates.value = parseLatLngListFromString(geoRaw).toList();
    }
    durationMinController.text =
        (split?.durationMin ?? split?.growthDuration)?.toString() ?? '';
    durationMaxController.text = split?.durationMax?.toString() ?? '';

    final cropId = split?.crop;
    if (cropId != null) {
      final match = cropTypes.firstWhereOrNull((t) => t.id == cropId);
      if (match != null) selectedCrop.value = match;
    }

    final supervisorId = split?.supervisor;
    final supervisorIds = split?.supervisors.isNotEmpty == true
        ? split!.supervisors
        : (supervisorId == null ? const <int>[] : [supervisorId]);
    selectedSupervisors.assignAll(
      supervisors.where((item) => supervisorIds.contains(item.id)),
    );
    if (selectedSupervisors.isNotEmpty) {
      selectedSupervisor.value = selectedSupervisors.first;
    }

    if (split?.harvestType != null && split!.harvestType!.isNotEmpty) {
      selectedHarvestType.value = split.harvestType;
    }
    // if (_isMultipleHarvest(selectedHarvestType.value)) {
    //   totalFlushesController.text = (split?.totalFlushes ?? 3)
    //       .clamp(1, 50)
    //       .toString();
    // } else {
    //   totalFlushesController.text = '1';
    // }
    if (split?.cropCategory != null && split!.cropCategory!.isNotEmpty) {
      final match = cropCategories.firstWhereOrNull(
        (t) => t.name == split.cropCategory,
      );
      if (match != null) {
        selectedCropCategory.value = match;
      } else {
        final item = AppDropdownItem(id: 0, name: split.cropCategory!);
        cropCategories.add(item);
        selectedCropCategory.value = item;
      }
    }
    if (split?.cropPattern != null && split!.cropPattern!.isNotEmpty) {
      final match = cropPatterns.firstWhereOrNull(
        (t) => t.name == split.cropPattern,
      );
      if (match != null) {
        selectedCropPattern.value = match;
      } else {
        final item = AppDropdownItem(id: 0, name: split.cropPattern!);
        cropPatterns.add(item);
        selectedCropPattern.value = item;
      }
    }
    if (split?.cropVariety != null && split!.cropVariety!.isNotEmpty) {
      final match = cropVarieties.firstWhereOrNull(
        (t) => t.name == split.cropVariety,
      );
      if (match != null) {
        selectedCropVariety.value = match;
      } else {
        final item = AppDropdownItem(id: 0, name: split.cropVariety!);
        cropVarieties.add(item);
        selectedCropVariety.value = item;
      }
    }
    if (split?.expectedYieldUnit != null &&
        split!.expectedYieldUnit!.isNotEmpty) {
      final match = yieldUnits.firstWhereOrNull(
        (t) => t.name == split.expectedYieldUnit,
      );
      if (match != null) {
        selectedYieldUnit.value = match;
      } else {
        final item = AppDropdownItem(id: 0, name: split.expectedYieldUnit!);
        yieldUnits.add(item);
        selectedYieldUnit.value = item;
      }
    }
  }

  Future<void> submit(int farmId, {VoidCallback? onCreated}) async {
    if (isSubmitting.value) return;
    isSubmitting(true);
    try {
      await _refreshAcreageLimit(isEditMode.value ? _editingFarmId : farmId);
      validateAcreage(
        _createUnallocatedAcreage ?? double.nan,
        acreageController.text,
      );
      if (isAcreageInvalid.value) return;
      if (!formKey.currentState!.validate()) return;
      if (selectedCrop.value == null) {
        cropError.value = 'Please select a crop';
        return;
      }
      if (acreageController.text.isEmpty) {
        acreageError.value = 'Please enter acreage';
        return;
      }
      cropError.value = '';

      if (isEditMode.value) {
        await _repository.updateCropSplit(
          splitId: editingSplitId.value,
          acreage: acreageController.text.trim(),
          growthDuration: durationMinController.text.isNotEmpty
              ? int.parse(durationMinController.text.trim())
              : 90,
          cultivationMethod: methodController.text.trim(),
          cropId: selectedCrop.value?.id,
          supervisorId: selectedSupervisors.isEmpty
              ? selectedSupervisor.value?.id
              : selectedSupervisors.first.id,
          supervisorIds: selectedSupervisors.map((item) => item.id).toList(),
          hasAdvancedDetails: hasAdvancedDetails.value,
          cropCategory: selectedCropCategory.value?.name,
          cropPattern: selectedCropPattern.value?.name,
          cropVariety: selectedCropVariety.value?.name,
          cropQuality: selectedCropQuality.value?.name,
          harvestType: selectedHarvestType.value,
          // totalFlushes: _isMultipleHarvest(selectedHarvestType.value)
          //     ? totalFlushes
          //     : 1,
          sowingDate: sowingDateController.text.trim().isNotEmpty
              ? sowingDateController.text.trim()
              : null,
          rowCount: rowCountController.text.trim().isNotEmpty
              ? int.parse(rowCountController.text.trim())
              : null,
          plantCount: plantCountController.text.trim().isNotEmpty
              ? int.parse(plantCountController.text.trim())
              : null,
          durationMin: durationMinController.text.trim().isNotEmpty
              ? int.parse(durationMinController.text.trim())
              : null,
          durationMax: durationMaxController.text.trim().isNotEmpty
              ? int.parse(durationMaxController.text.trim())
              : null,
          expectedYield: expectedYieldController.text.trim().isNotEmpty
              ? expectedYieldController.text.trim()
              : null,
          expectedYieldUnit: selectedYieldUnit.value?.name,
          seedDetails: seedDetailsController.text.trim().isNotEmpty
              ? seedDetailsController.text.trim()
              : null,
          plantSpacing: plantSpacingController.text.trim().isNotEmpty
              ? plantSpacingController.text.trim()
              : null,
          cropNotes: cropNotesController.text.trim().isNotEmpty
              ? cropNotesController.text.trim()
              : null,
          cropLatitude: _normalizedCoord(cropLatitudeController.text),
          cropLongitude: _normalizedCoord(cropLongitudeController.text),
          geoMarks: List.from(geoMarks),
        );
      } else {
        await _repository.createCropSplit(
          farmId: farmId,
          acreage: acreageController.text.trim(),
          growthDuration: durationMinController.text.isNotEmpty
              ? int.parse(durationMinController.text.trim())
              : 90,
          cultivationMethod: methodController.text.trim(),
          cropId: selectedCrop.value?.id,
          supervisorId: selectedSupervisors.isEmpty
              ? selectedSupervisor.value?.id
              : selectedSupervisors.first.id,
          supervisorIds: selectedSupervisors.map((item) => item.id).toList(),
          autoGenerateTasks: autoGenerateTasks.value,
          hasAdvancedDetails: hasAdvancedDetails.value,
          cropCategory: selectedCropCategory.value?.name,
          cropPattern: selectedCropPattern.value?.name,
          cropVariety: selectedCropVariety.value?.name,
          cropQuality: selectedCropQuality.value?.name,
          harvestType: selectedHarvestType.value,
          // totalFlushes: _isMultipleHarvest(selectedHarvestType.value)
          //     ? totalFlushes
          //     : 1,
          sowingDate: sowingDateController.text.trim().isNotEmpty
              ? sowingDateController.text.trim()
              : DateFormat('yyyy-MM-dd').format(DateTime.now()),
          rowCount: rowCountController.text.trim().isNotEmpty
              ? int.parse(rowCountController.text.trim())
              : null,
          plantCount: plantCountController.text.trim().isNotEmpty
              ? int.parse(plantCountController.text.trim())
              : null,
          durationMin: durationMinController.text.trim().isNotEmpty
              ? int.parse(durationMinController.text.trim())
              : null,
          durationMax: durationMaxController.text.trim().isNotEmpty
              ? int.parse(durationMaxController.text.trim())
              : null,
          expectedYield: expectedYieldController.text.trim().isNotEmpty
              ? expectedYieldController.text.trim()
              : null,
          expectedYieldUnit: selectedYieldUnit.value?.name,
          seedDetails: seedDetailsController.text.trim().isNotEmpty
              ? seedDetailsController.text.trim()
              : null,
          plantSpacing: plantSpacingController.text.trim().isNotEmpty
              ? plantSpacingController.text.trim()
              : null,
          cropNotes: cropNotesController.text.trim().isNotEmpty
              ? cropNotesController.text.trim()
              : null,
          cropLatitude: _normalizedCoord(cropLatitudeController.text),
          cropLongitude: _normalizedCoord(cropLongitudeController.text),
          geoMarks: List.from(geoMarks),
        );
      }
      if (onCreated != null) {
        onCreated();
      } else {
        Get.back(result: true);
      }
      Get.snackbar(
        'Success',
        isEditMode.value
            ? 'Crop Split updated successfully'
            : 'Crop Split created successfully',
        backgroundColor: AppColors.primary,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      _showApiErrorDialog(
        isEditMode.value
            ? 'Couldn\u2019t update crop'
            : 'Couldn\u2019t create crop',
        e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      isSubmitting(false);
    }
  }

  void _showApiErrorDialog(String title, String message) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final line in message.split('\n'))
              if (line.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    '\u2022 ${line.trim()}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF475569),
                    ),
                  ),
                ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('OK')),
        ],
      ),
      barrierDismissible: true,
    );
  }
}
