import 'package:argiot/src/app/modules/forming/repository/forming_repository.dart';
import 'package:argiot/src/app/service/utils/pop_messages.dart';
import 'package:argiot/src/core/app_colors.dart';
import 'package:argiot/src/core/quick_add_utils.dart';
import 'package:flutter/material.dart' hide State;
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import '../../../service/utils/utils.dart';
import '../../../modules/registration/binding/registration_binding.dart';
import '../../../controller/app_controller.dart';
import '../../../controller/module_management_controller.dart';
import '../../manager/model/dropdown_model.dart';
import '../../registration/model/dropdown_item.dart';
import '../../registration/view/screen/location_picker_view.dart';

class LandController extends GetxController {
  final FormingRepository _formingRepository = FormingRepository();
  final AppDataController appDeta = Get.put(AppDataController());
  final ModuleManagementController module = Get.find();
  // Form controllers
  final landIdController = TextEditingController();
  final pattaNoController = TextEditingController();

  var managers = <DragDown>[].obs;
  final pincodeController = TextEditingController();
  final addressController = TextEditingController();
  final measurementController = TextEditingController();
  final locationListController = TextEditingController();
  final RxList<LatLng?> landCoordinates = <LatLng>[].obs;
  final RxList geoMarks = [].obs;
  final descriptionController = TextEditingController();

  // Additional controllers matching website fields
  final latController = TextEditingController();
  final lngController = TextEditingController();
  final soilPhController = TextEditingController();
  final doorController = TextEditingController();
  final streetController = TextEditingController();
  final notesController = TextEditingController();
  final organicRegNoController = TextEditingController();
  final fencingDetailsController = TextEditingController();

  // Water source controllers
  final waterSourceMotorController = TextEditingController();
  final waterSourceDetailsController = TextEditingController();

  // Electricity controllers
  final electricityCustomerNoController = TextEditingController();
  final electricityPaymentDetailsController = TextEditingController();
  final electricityDetailsController = TextEditingController();

  // Document controllers
  final documentNameController = TextEditingController();

  // Dropdown values
  final RxList<AppDropdownItem> documentTypes = <AppDropdownItem>[].obs;

  // Selected values
  final Rx<AppDropdownItem?> selectedLandUnit = Rx<AppDropdownItem?>(null);
  final Rx<AppDropdownItem?> selectedSoilType = Rx<AppDropdownItem?>(null);
  final Rx<AppDropdownItem?> selectedDocType = Rx<AppDropdownItem?>(null);

  // API-driven dropdowns
  final RxList<AppDropdownItem> cropTypes = <AppDropdownItem>[].obs;
  final RxList<AppDropdownItem> selectedCropTypes = <AppDropdownItem>[].obs;

  final RxList<AppDropdownItem> stateList = <AppDropdownItem>[].obs;
  final Rx<AppDropdownItem?> selectedState = Rx<AppDropdownItem?>(null);

  final RxList<AppDropdownItem> districtList = <AppDropdownItem>[].obs;
  final Rx<AppDropdownItem?> selectedDistrict = Rx<AppDropdownItem?>(null);

  final RxList<AppDropdownItem> talukList = <AppDropdownItem>[].obs;
  final Rx<AppDropdownItem?> selectedTaluk = Rx<AppDropdownItem?>(null);

  final RxList<String> healthIndicators = [
    'Excellent',
    'Good',
    'Needs Attention',
  ].obs;
  final Rx<String?> selectedHealthIndicator = Rx<String?>('Good');

  // String dropdowns matching website (loaded from DB via API)
  final RxList<String> soilTypes = <String>[].obs;
  final Rx<String?> selectedSoilTypeStr = Rx<String?>(null);

  final RxList<String> irrigationTypes = <String>[].obs;
  final Rx<String?> selectedIrrigationType = Rx<String?>(null);

  final RxList<String> farmingTypes = <String>[].obs;
  final Rx<String?> selectedFarmingType = Rx<String?>(null);

  final RxList<String> fencingTypes = <String>[].obs;
  final Rx<String?> selectedFencingType = Rx<String?>(null);

  final RxList<String> maintenanceSchedules = <String>[].obs;
  final Rx<String?> selectedMaintenanceSchedule = Rx<String?>(null);

  final RxList<String> waterSourceTypes = <String>[].obs;
  final Rx<String?> selectedWaterSourceType = Rx<String?>(null);

  final RxList<String> electricityTypes = <String>[].obs;
  final Rx<String?> selectedElectricityType = Rx<String?>(null);

  final RxList<String> docTypeList = <String>[].obs;
  final Rx<String?> selectedFarmDocType = Rx<String?>(null);

  // Dynamic lists for water source, electricity, documents
  final RxList<Map<String, String>> waterSourceRecords =
      <Map<String, String>>[].obs;
  final RxList<Map<String, String>> electricityRecords =
      <Map<String, String>>[].obs;
  final RxList<Map<String, String>> farmDocumentRecords =
      <Map<String, String>>[].obs;

  final RxList<DragDown> selectedManagers = <DragDown>[].obs;

  // Location
  final RxDouble latitude = 0.0.obs;
  final RxDouble longitude = 0.0.obs;

  // Toggle for Advanced Details
  final RxBool showAdvancedDetails = false.obs;

  // Loading states
  final RxBool isLoadingLandUnits = false.obs;
  final RxBool isLoadingCropTypes = false.obs;
  final RxBool isLoadingStates = false.obs;
  final RxBool isLoadingDistricts = false.obs;
  final RxBool isLoadingTaluks = false.obs;
  final RxBool newSurveyItems = false.obs;
  final RxBool isLoadingSoilTypes = false.obs;
  final RxBool isLoadingDocTypes = false.obs;
  final RxBool isSubmitting = false.obs;
  var isLoadingManager = false.obs;
  final formKey = GlobalKey<FormState>();

  var landId = 0.obs;
  var isLoading = false.obs;
  // Available acres tracking (from subscription package - total - existing farms)
  double? _editingFarmAcres;
  double? _allocatedCropAcres;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    final editLandId = args is Map ? args['landId'] : null;
    if (editLandId is int && editLandId > 0) {
      landId.value = editLandId;
      loadFarmForEdit(editLandId);
    } else {
      _loadInitialData();
    }
  }

  Future<void> loadFarmForEdit(int farmId) async {
    if (isLoading.value) return;
    isLoading.value = true;
    try {
      await _loadInitialData();
      final data = await _formingRepository.getFarmDetailJson(farmId);
      await _populateFarmForm(data);
    } catch (e) {
      showError('Failed to load farm details');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _populateFarmForm(Map<String, dynamic> data) async {
    landId.value = (data['id'] as num?)?.toInt() ?? landId.value;
    landIdController.text = data['land_name']?.toString() ?? '';
    measurementController.text = data['total_area']?.toString() ?? '';
    _editingFarmAcres = _parseAcres(data['total_area']);
    _allocatedCropAcres = _parseAcres(data['allocated_acres']);
    latController.text = data['latitude']?.toString() ?? '';
    lngController.text = data['longitude']?.toString() ?? '';
    pincodeController.text = data['pincode']?.toString() ?? '';
    doorController.text = data['door']?.toString() ?? '';
    streetController.text = data['street']?.toString() ?? '';
    addressController.text = data['address']?.toString() ?? '';
    soilPhController.text = data['soil_ph']?.toString() ?? '';
    notesController.text = data['notes']?.toString() ?? '';
    organicRegNoController.text =
        data['organic_registration_number']?.toString() ?? '';
    fencingDetailsController.text = data['fencing_details']?.toString() ?? '';
    selectedSoilTypeStr.value = data['soil_type']?.toString();
    selectedIrrigationType.value = data['irrigation_type']?.toString();
    selectedHealthIndicator.value =
        data['health_indicator']?.toString() ?? 'Good';
    selectedFarmingType.value = data['farming_type']?.toString();
    selectedFencingType.value = data['fencing_type']?.toString();
    selectedMaintenanceSchedule.value = data['fencing_maintenance_schedule']
        ?.toString();

    final stateId = _nestedId(data['state']);
    final districtId = _nestedId(data['district']);
    if (stateId != null) await loadDistricts(stateId);
    if (districtId != null) await loadTaluks(districtId);

    _selectDropdown(
      selectedState,
      stateList,
      data['state'],
      data['state_name'],
    );
    _selectDropdown(
      selectedDistrict,
      districtList,
      data['district'],
      data['district_name'],
    );
    _selectDropdown(
      selectedTaluk,
      talukList,
      data['taluk'],
      data['taluk_name'],
    );

    selectedCropTypes.assignAll(_readCropItems(data['crops']));
    if (selectedCropTypes.isEmpty && data['crop'] != null) {
      selectedCropTypes.assignAll(_readCropItems([data['crop']]));
    }

    final managerIds =
        (data['managers'] as List?)
            ?.map((id) => int.tryParse(id.toString()))
            .whereType<int>()
            .toSet() ??
        <int>{};
    selectedManagers.assignAll(
      managers.where((manager) => managerIds.contains(manager.id)),
    );

    latitude.value = double.tryParse(latController.text) ?? 0;
    longitude.value = double.tryParse(lngController.text) ?? 0;
    geoMarks.assignAll((data['geo_marks'] as List?) ?? const []);
    landCoordinates.assignAll(parseLatLngListFromString(geoMarks));

    waterSourceRecords.assignAll(
      _readRecords(
        data['water_sources'],
        aliases: {
          'type': 'water_source',
          'motor': 'motor_details',
          'details': 'water_source_details',
        },
      ),
    );
    electricityRecords.assignAll(
      _readRecords(
        data['electricity_details'],
        aliases: {
          'type': 'electricity_type',
          'customer_no': 'electricity_customer_number',
          'payment': 'electricity_payment_details',
          'details': 'electricity_details',
        },
      ),
    );
    farmDocumentRecords.assignAll(_readRecords(data['farm_documents']));
    showAdvancedDetails.value =
        waterSourceRecords.isNotEmpty ||
        electricityRecords.isNotEmpty ||
        farmDocumentRecords.isNotEmpty ||
        selectedSoilTypeStr.value?.isNotEmpty == true ||
        notesController.text.isNotEmpty;
  }

  void _selectDropdown(
    Rx<AppDropdownItem?> selected,
    List<AppDropdownItem> items,
    dynamic id,
    dynamic name,
  ) {
    final parsedId = id is Map ? id['id'] : id;
    final match = items.firstWhereOrNull(
      (item) =>
          item.id == int.tryParse(parsedId?.toString() ?? '') ||
          item.name == name?.toString(),
    );
    if (match != null) selected.value = match;
  }

  List<AppDropdownItem> _readCropItems(dynamic raw) {
    if (raw is! List) return [];
    return raw
        .map((item) {
          if (item is Map) {
            return AppDropdownItem(
              id: int.tryParse(item['id']?.toString() ?? '') ?? 0,
              name: item['name']?.toString() ?? '',
            );
          }
          final id = int.tryParse(item.toString()) ?? 0;
          return cropTypes.firstWhereOrNull((crop) => crop.id == id) ??
              AppDropdownItem(id: 0, name: '');
        })
        .map((item) => item)
        .where((item) => item.id > 0 && item.name.isNotEmpty)
        .toList();
  }

  int? _nestedId(dynamic value) {
    final raw = value is Map ? value['id'] : value;
    return int.tryParse(raw?.toString() ?? '');
  }

  List<Map<String, String>> _readRecords(
    dynamic raw, {
    Map<String, String> aliases = const {},
  }) {
    if (raw is! List) return [];
    return raw
        .whereType<Map>()
        .map(
          (item) => {
            for (final entry in aliases.entries)
              entry.key: item[entry.value]?.toString() ?? '',
            ...item.map(
              (key, value) => MapEntry(key.toString(), value?.toString() ?? ''),
            ),
          },
        )
        .toList();
  }

  Future<void> showLandLimitWarningOnPageOpen() async {
    if (landId.value != 0) return;
    await module.fetchAvailableLimits();
    if (landId.value != 0) {
      return;
    }
    await module.showLimitWarning(
      resource: 'land',
      title: 'Land limit reached',
      message:
          'Please update your subscription, as you have reached your land limit.',
    );
  }

  double? _parseAcres(dynamic value) {
    final parsed = double.tryParse(value?.toString().trim() ?? '');
    return parsed != null && parsed.isFinite ? parsed : null;
  }

  bool get hasUnlimitedAcreLimit =>
      module.availableAcres.value.trim().toLowerCase() == 'unlimited';

  double? get maxAllowedFarmAcres {
    if (hasUnlimitedAcreLimit) return null;

    final available = _parseAcres(module.availableAcres.value);
    if (available == null || available < 0) return null;
    if (landId.value != 0 && _editingFarmAcres == null) return null;

    return available + (landId.value == 0 ? 0 : _editingFarmAcres!);
  }

  String? totalAreaValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Area is required';
    }

    final entered = _parseAcres(value);
    if (entered == null) {
      return 'Enter a valid number';
    }

    if (entered <= 0) {
      return 'Area must be greater than 0';
    }

    if (landId.value != 0) {
      final allocatedCropAcres = _allocatedCropAcres;
      if (allocatedCropAcres == null) {
        return 'Unable to verify acreage allocated to crops. Please try again.';
      }
      if (entered < allocatedCropAcres) {
        return 'Area cannot be smaller than the acres allocated to crops';
      }
    }

    if (!hasUnlimitedAcreLimit) {
      final maxAllowed = maxAllowedFarmAcres;
      if (maxAllowed == null) {
        return 'Unable to verify available acres. Please try again.';
      }
      if (entered > maxAllowed) {
        return 'Exceeds allowed acres (${maxAllowed.toStringAsFixed(2)} Ac)';
      }
    }

    return null;
  }

  Future<void> _loadInitialData() async {
    await Future.wait([
      loadManagers(),
      module.fetchAvailableLimits(),
      loadCropTypeOptions(),
      loadStates(),
      loadSoilTypes(),
      loadIrrigationTypes(),
      loadWaterSourceTypes(),
      loadElectricityTypes(),
      loadFarmingTypes(),
      loadFencingTypes(),
      loadMaintenanceSchedules(),
      loadDocumentTypes(),
    ]);
  }

  Future<void> _refreshAcreageData() async {
    final limitsLoaded = await module.fetchAvailableLimits();
    if (limitsLoaded != true) {
      throw StateError('Unable to refresh your subscription acreage limit.');
    }

    if (landId.value == 0) return;

    final data = await _formingRepository.getFarmDetailJson(landId.value);
    final currentFarmAcres = _parseAcres(data['total_area']);
    final allocatedCropAcres = _parseAcres(data['allocated_acres']);
    if (currentFarmAcres == null ||
        currentFarmAcres <= 0 ||
        allocatedCropAcres == null ||
        allocatedCropAcres < 0) {
      throw StateError('Unable to verify the farm acreage.');
    }

    _editingFarmAcres = currentFarmAcres;
    _allocatedCropAcres = allocatedCropAcres;
  }

  Future<void> loadManagers() async {
    isLoadingManager.value = true;
    try {
      final items = await _formingRepository.getFarmManagers();
      managers.assignAll(
        items.map((item) => DragDown(id: item.id, name: item.name)),
      );
    } catch (_) {
      managers.clear();
    } finally {
      isLoadingManager.value = false;
    }
  }

  Future<void> loadCropTypeOptions() async {
    try {
      isLoadingCropTypes(true);
      final result = await _formingRepository.getCropTypeOptions();
      cropTypes.assignAll(result);
    } catch (_) {
    } finally {
      isLoadingCropTypes(false);
    }
  }

  Future<void> loadSoilTypes() async {
    try {
      final result = await _formingRepository.getSoilTypes();
      if (result.isNotEmpty) soilTypes.assignAll(result);
    } catch (_) {}
  }

  Future<void> loadIrrigationTypes() async {
    try {
      final result = await _formingRepository.getIrrigationTypes();
      if (result.isNotEmpty) irrigationTypes.assignAll(result);
    } catch (_) {}
  }

  Future<void> loadWaterSourceTypes() async {
    try {
      final result = await _formingRepository.getWaterSourceTypes();
      if (result.isNotEmpty) waterSourceTypes.assignAll(result);
    } catch (_) {}
  }

  Future<void> loadElectricityTypes() async {
    try {
      final result = await _formingRepository.getElectricityTypes();
      if (result.isNotEmpty) electricityTypes.assignAll(result);
    } catch (_) {}
  }

  Future<void> loadFarmingTypes() async {
    try {
      final result = await _formingRepository.getFarmingTypes();
      if (result.isNotEmpty) farmingTypes.assignAll(result);
    } catch (_) {}
  }

  Future<void> loadFencingTypes() async {
    try {
      final result = await _formingRepository.getFencingTypes();
      if (result.isNotEmpty) fencingTypes.assignAll(result);
    } catch (_) {}
  }

  Future<void> loadMaintenanceSchedules() async {
    try {
      final result = await _formingRepository.getMaintenanceSchedules();
      if (result.isNotEmpty) maintenanceSchedules.assignAll(result);
    } catch (_) {}
  }

  Future<void> loadDocumentTypes() async {
    try {
      final result = await _formingRepository.getDocumentTypes();
      if (result.isNotEmpty) docTypeList.assignAll(result);
    } catch (_) {}
  }

  Future<void> loadStates() async {
    try {
      isLoadingStates(true);
      final result = await _formingRepository.getStates();
      stateList.assignAll(result);
      if (result.isNotEmpty) selectedState.value = result.first;
    } catch (_) {
    } finally {
      isLoadingStates(false);
    }
  }

  Future<void> loadDistricts(int stateId) async {
    try {
      isLoadingDistricts(true);
      selectedDistrict.value = null;
      selectedTaluk.value = null;
      districtList.clear();
      talukList.clear();
      final result = await _formingRepository.getDistricts(stateId);
      districtList.assignAll(result);
      if (result.isNotEmpty) selectedDistrict.value = result.first;
    } catch (_) {
    } finally {
      isLoadingDistricts(false);
    }
  }

  Future<void> loadTaluks(int districtId) async {
    try {
      isLoadingTaluks(true);
      selectedTaluk.value = null;
      talukList.clear();
      final result = await _formingRepository.getTaluks(districtId);
      talukList.assignAll(result);
      if (result.isNotEmpty) selectedTaluk.value = result.first;
    } catch (_) {
    } finally {
      isLoadingTaluks(false);
    }
  }

  Future<void> listpickLocation() async {
    try {
      final location = await Get.to(
        const LandPickerView(),
        arguments: {
          if (landCoordinates.isNotEmpty) 'crop': landCoordinates,
          "zoom": true,
        },
        binding: LandPickerViewerBinding(),
      );
      if (location != null) {
        landCoordinates.value = parseLatLngListFromString(location).toList();
        latitude.value = location[0][0];
        longitude.value = location[0][1];
        geoMarks.value = location;
        locationListController.text = location.toString();
        // Sync the lat/lng text fields with the picked boundary's first point
        latController.text = location[0][0].toString();
        lngController.text = location[0][1].toString();
        Map addressFromLatLng = await getAddressFromLatLng(
          latitude: location[0][0],
          longitude: location[0][1],
        );
        addressController.text = addressFromLatLng['address'] ?? '';
        pincodeController.text = addressFromLatLng['pincode'] ?? '';
        // measurementController.text = calculatePolygonAreaAcre(
        //   points: landCoordinates,
        // ).toString();
      }
    } catch (e) {
      showError('Failed to pick location');
    }
  }

  Future<void> submitForm() async {
    try {
      isSubmitting(true);
      await _refreshAcreageData();

      final acreageError = totalAreaValidator(measurementController.text);
      if (acreageError != null) {
        showError(acreageError);
        return;
      }
      if (!formKey.currentState!.validate()) {
        showWarning('Fill in all required fields');
        return;
      }

      if (landId.value == 0) {
        // Build water sources array
        final waterSources = waterSourceRecords
            .map(
              (r) => {
                'water_source': r['type'] ?? '',
                'motor_details': r['motor'] ?? '',
                'water_source_details': r['details'] ?? '',
              },
            )
            .toList();

        // Build electricity array
        final electricity = electricityRecords
            .map(
              (r) => {
                'electricity_type': r['type'] ?? '',
                'electricity_customer_number': r['customer_no'] ?? '',
                'electricity_payment_details': r['payment'] ?? '',
                'electricity_details': r['details'] ?? '',
              },
            )
            .toList();

        // Build farm documents array (matches web format: type, name, file_url)
        final documents = farmDocumentRecords
            .map(
              (r) => {
                'type': r['type'] ?? '',
                'name': r['name'] ?? '',
                if (r['file_url'] != null && r['file_url']!.isNotEmpty)
                  'file_url': r['file_url']!,
              },
            )
            .toList();

        await _formingRepository.createFarm(
          landName: landIdController.text.trim(),
          totalArea: measurementController.text.trim(),
          cropIds: selectedCropTypes.map((crop) => crop.id).toList(),
          latitude: latController.text.isNotEmpty
              ? latController.text.trim()
              : (latitude.value != 0 ? latitude.value.toString() : null),
          longitude: lngController.text.isNotEmpty
              ? lngController.text.trim()
              : (longitude.value != 0 ? longitude.value.toString() : null),
          state: selectedState.value?.id,
          district: selectedDistrict.value?.id,
          taluk: selectedTaluk.value?.id,
          door: doorController.text.isNotEmpty
              ? doorController.text.trim()
              : null,
          street: streetController.text.isNotEmpty
              ? streetController.text.trim()
              : null,
          pincode: pincodeController.text.isNotEmpty
              ? pincodeController.text.trim()
              : null,
          address: addressController.text.isNotEmpty
              ? addressController.text.trim()
              : null,
          soilType: selectedSoilTypeStr.value,
          soilPh: soilPhController.text.isNotEmpty
              ? soilPhController.text.trim()
              : null,
          irrigationType: selectedIrrigationType.value,
          healthIndicator: selectedHealthIndicator.value,
          notes: notesController.text.isNotEmpty
              ? notesController.text.trim()
              : null,
          farmingType: selectedFarmingType.value,
          organicRegistrationNumber: organicRegNoController.text.isNotEmpty
              ? organicRegNoController.text.trim()
              : null,
          fencingType: selectedFencingType.value,
          fencingMaintenanceSchedule: selectedMaintenanceSchedule.value,
          fencingDetails: fencingDetailsController.text.isNotEmpty
              ? fencingDetailsController.text.trim()
              : null,
          waterSources: waterSources,
          electricityDetails: electricity,
          farmDocuments: documents,
          geoMarks: List.from(geoMarks),
          managerIds: selectedManagers
              .map((manager) => manager.id)
              .toList(growable: false),
        );

        Get.back(result: true);
        showSuccess('Farm added successfully');
      } else {
        // Edit existing land using new API format
        final waterSources = waterSourceRecords
            .map(
              (r) => {
                'water_source': r['type'] ?? '',
                'motor_details': r['motor'] ?? '',
                'water_source_details': r['details'] ?? '',
              },
            )
            .toList();

        final electricity = electricityRecords
            .map(
              (r) => {
                'electricity_type': r['type'] ?? '',
                'electricity_customer_number': r['customer_no'] ?? '',
                'electricity_payment_details': r['payment'] ?? '',
                'electricity_details': r['details'] ?? '',
              },
            )
            .toList();

        final documents = farmDocumentRecords
            .map(
              (r) => {
                'type': r['type'] ?? '',
                'name': r['name'] ?? '',
                if (r['file_url'] != null && r['file_url']!.isNotEmpty)
                  'file_url': r['file_url']!,
              },
            )
            .toList();

        await _formingRepository.updateFarm(
          farmId: landId.value,
          landName: landIdController.text.trim(),
          totalArea: measurementController.text.trim(),
          cropIds: selectedCropTypes.map((crop) => crop.id).toList(),
          latitude: latController.text.isNotEmpty
              ? latController.text.trim()
              : (latitude.value != 0 ? latitude.value.toString() : null),
          longitude: lngController.text.isNotEmpty
              ? lngController.text.trim()
              : (longitude.value != 0 ? longitude.value.toString() : null),
          state: selectedState.value?.id,
          district: selectedDistrict.value?.id,
          taluk: selectedTaluk.value?.id,
          door: doorController.text.isNotEmpty
              ? doorController.text.trim()
              : null,
          street: streetController.text.isNotEmpty
              ? streetController.text.trim()
              : null,
          pincode: pincodeController.text.isNotEmpty
              ? pincodeController.text.trim()
              : null,
          address: addressController.text.isNotEmpty
              ? addressController.text.trim()
              : null,
          soilType: selectedSoilTypeStr.value,
          soilPh: soilPhController.text.isNotEmpty
              ? soilPhController.text.trim()
              : null,
          irrigationType: selectedIrrigationType.value,
          healthIndicator: selectedHealthIndicator.value,
          notes: notesController.text.isNotEmpty
              ? notesController.text.trim()
              : null,
          farmingType: selectedFarmingType.value,
          organicRegistrationNumber: organicRegNoController.text.isNotEmpty
              ? organicRegNoController.text.trim()
              : null,
          fencingType: selectedFencingType.value,
          fencingMaintenanceSchedule: selectedMaintenanceSchedule.value,
          fencingDetails: fencingDetailsController.text.isNotEmpty
              ? fencingDetailsController.text.trim()
              : null,
          waterSources: waterSources,
          electricityDetails: electricity,
          farmDocuments: documents,
          geoMarks: List.from(geoMarks),
          managerIds: selectedManagers
              .map((manager) => manager.id)
              .toList(growable: false),
        );

        Get.back(result: true);
        showSuccess('Farm updated successfully');
      }
    } catch (e) {
      showError('Error: ${e.toString()}');
    } finally {
      isSubmitting(false);
    }
  }

  // Dynamic record helpers
  void addWaterSourceRecord() {
    if (selectedWaterSourceType.value == null) return;
    waterSourceRecords.add({
      'type': selectedWaterSourceType.value!,
      'motor': waterSourceMotorController.text.trim(),
      'details': waterSourceDetailsController.text.trim(),
    });
    selectedWaterSourceType.value = null;
    waterSourceMotorController.clear();
    waterSourceDetailsController.clear();
  }

  void removeWaterSourceRecord(int index) {
    waterSourceRecords.removeAt(index);
  }

  void addElectricityRecord() {
    if (selectedElectricityType.value == null) return;
    electricityRecords.add({
      'type': selectedElectricityType.value!,
      'customer_no': electricityCustomerNoController.text.trim(),
      'payment': electricityPaymentDetailsController.text.trim(),
      'details': electricityDetailsController.text.trim(),
    });
    selectedElectricityType.value = null;
    electricityCustomerNoController.clear();
    electricityPaymentDetailsController.clear();
    electricityDetailsController.clear();
  }

  void removeElectricityRecord(int index) {
    electricityRecords.removeAt(index);
  }

  Future<void> addFarmDocumentRecord() async {
    if (selectedFarmDocType.value == null &&
        documentNameController.text.trim().isEmpty) {
      return;
    }

    // Pick file
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'doc', 'docx'],
    );

    String? fileUrl;
    String? fileName;

    if (result != null && result.files.single.path != null) {
      try {
        fileUrl = await _formingRepository.uploadFarmDocument(
          File(result.files.single.path!),
        );
        fileName = result.files.single.name;
      } catch (e) {
        showError('Failed to upload document: $e');
        return;
      }
    }

    farmDocumentRecords.add({
      'type': selectedFarmDocType.value ?? 'Document',
      'name': documentNameController.text.trim().isNotEmpty
          ? documentNameController.text.trim()
          : (fileName ?? 'Document'),
      if (fileUrl != null) 'file_url': fileUrl,
    });
    selectedFarmDocType.value = null;
    documentNameController.clear();
  }

  void removeFarmDocumentRecord(int index) {
    farmDocumentRecords.removeAt(index);
  }

  // ── Generic Quick Add ──
  void showQuickAdd({
    required String title,
    required String hint,
    required Future<void> Function(String name) onSubmit,
    List<String> existingNames = const [],
    ValueChanged<String>? onSelectExisting,
  }) {
    final nameCtrl = TextEditingController();
    final availableNames = uniqueQuickAddNames(existingNames);
    var isSubmitting = false;
    String? existingHint;
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: StatefulBuilder(
          builder: (sheetContext, setSheetState) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Quick Add $title',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Add a new $hint',
                style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 20),
              Text(
                '$title Name *',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF475569),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: nameCtrl,
                enabled: !isSubmitting,
                autofocus: true,
                onChanged: (value) {
                  final match = availableNames.firstWhereOrNull(
                    (existing) =>
                        normalizeQuickAddName(existing) ==
                        normalizeQuickAddName(value),
                  );
                  if (match != existingHint) {
                    setSheetState(() => existingHint = match);
                  }
                },
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  hintText: 'e.g. $hint',
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              if (existingHint != null) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      size: 14,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'Already available: "$existingHint" — it will be selected',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: isSubmitting ? null : () => Get.back(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE2E4E8),
                        foregroundColor: const Color(0xFF475569),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        if (isSubmitting) return;
                        final name = nameCtrl.text.trim().replaceAll(
                          RegExp(r'\s+'),
                          ' ',
                        );
                        if (name.isEmpty) {
                          showWarning('Please enter a name');
                          return;
                        }
                        final existing = availableNames.firstWhereOrNull(
                          (value) =>
                              normalizeQuickAddName(value) ==
                              normalizeQuickAddName(name),
                        );
                        if (existing != null) {
                          Get.back();
                          onSelectExisting?.call(existing);
                          showWarning(
                            '$title "$existing" already available. Selected it.',
                          );
                          return;
                        }
                        setSheetState(() => isSubmitting = true);
                        try {
                          await onSubmit(name);
                        } catch (error) {
                          showError('Failed to add $title: $error');
                        } finally {
                          if (sheetContext.mounted) {
                            setSheetState(() => isSubmitting = false);
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              existingHint != null
                                  ? 'Select Existing'
                                  : 'Add $title',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  // Quick Add Crop
  void showQuickAddCrop() => showQuickAdd(
    title: 'Crop',
    hint: 'Tomato, Cotton, Sugarcane',
    existingNames: cropTypes.map((item) => item.name).toList(),
    onSelectExisting: (name) {
      final existing = cropTypes.firstWhereOrNull(
        (item) =>
            normalizeQuickAddName(item.name) == normalizeQuickAddName(name),
      );
      if (existing != null &&
          !selectedCropTypes.any((item) => item.id == existing.id)) {
        selectedCropTypes.add(existing);
      }
    },
    onSubmit: (name) async {
      final data = await _formingRepository.quickAddCrop(name);
      if (data['success'] == true) {
        final crop = AppDropdownItem(
          id: (data['id'] as num?)?.toInt() ?? 0,
          name: data['name']?.toString() ?? name,
        );
        if (!cropTypes.any((item) => item.id == crop.id)) {
          cropTypes.add(crop);
        }
        if (!selectedCropTypes.any((item) => item.id == crop.id)) {
          selectedCropTypes.add(crop);
        }
        Get.back();
        showSuccess('Crop added');
      } else {
        showError(data['error'] ?? 'Failed');
      }
    },
  );

  // Quick Add Soil Type
  void showQuickAddSoilType() => showQuickAdd(
    title: 'Soil Type',
    hint: 'Red Soil, Clay Loam',
    existingNames: soilTypes,
    onSelectExisting: (name) => selectedSoilTypeStr.value = name,
    onSubmit: (name) async {
      final data = await _formingRepository.quickAddSoilType(name);
      if (data['success'] == true) {
        final saved = data['name']?.toString() ?? name;
        if (findQuickAddName(soilTypes, saved) == null) soilTypes.add(saved);
        selectedSoilTypeStr.value = saved;
        Get.back();
        showSuccess('Soil type added');
      } else {
        showError(data['error'] ?? 'Failed');
      }
    },
  );

  // Quick Add Irrigation Type
  void showQuickAddIrrigationType() => showQuickAdd(
    title: 'Irrigation Type',
    hint: 'Drip Irrigation, Sprinkler Irrigation',
    existingNames: irrigationTypes,
    onSelectExisting: (name) => selectedIrrigationType.value = name,
    onSubmit: (name) async {
      final data = await _formingRepository.quickAddIrrigationType(name);
      if (data['success'] == true) {
        final saved = data['name']?.toString() ?? name;
        if (findQuickAddName(irrigationTypes, saved) == null) {
          irrigationTypes.add(saved);
        }
        selectedIrrigationType.value = saved;
        Get.back();
        showSuccess('Irrigation type added');
      } else {
        showError(data['error'] ?? 'Failed');
      }
    },
  );

  // Quick Add Water Source
  void showQuickAddWaterSource() => showQuickAdd(
    title: 'Water Source',
    hint: 'Well, Borewell, Canal',
    existingNames: waterSourceTypes,
    onSelectExisting: (name) => selectedWaterSourceType.value = name,
    onSubmit: (name) async {
      final data = await _formingRepository.quickAddWaterSource(name);
      if (data['success'] == true) {
        final saved = data['name']?.toString() ?? name;
        if (findQuickAddName(waterSourceTypes, saved) == null) {
          waterSourceTypes.add(saved);
        }
        selectedWaterSourceType.value = saved;
        Get.back();
        showSuccess('Water source added');
      } else {
        showError(data['error'] ?? 'Failed');
      }
    },
  );

  // Quick Add Electricity Type
  void showQuickAddElectricityType() => showQuickAdd(
    title: 'Electricity Type',
    hint: 'Free Current, Commercial',
    existingNames: electricityTypes,
    onSelectExisting: (name) => selectedElectricityType.value = name,
    onSubmit: (name) async {
      final data = await _formingRepository.quickAddElectricityType(name);
      if (data['success'] == true) {
        final saved = data['name']?.toString() ?? name;
        if (findQuickAddName(electricityTypes, saved) == null) {
          electricityTypes.add(saved);
        }
        selectedElectricityType.value = saved;
        Get.back();
        showSuccess('Electricity type added');
      } else {
        showError(data['error'] ?? 'Failed');
      }
    },
  );

  // Quick Add Farming Type
  void showQuickAddFarmingType() => showQuickAdd(
    title: 'Farming Type',
    hint: 'Organic, Inorganic, Mixed',
    existingNames: farmingTypes,
    onSelectExisting: (name) => selectedFarmingType.value = name,
    onSubmit: (name) async {
      final data = await _formingRepository.quickAddFarmingType(name);
      if (data['success'] == true) {
        final saved = data['name']?.toString() ?? name;
        if (findQuickAddName(farmingTypes, saved) == null) {
          farmingTypes.add(saved);
        }
        selectedFarmingType.value = saved;
        Get.back();
        showSuccess('Farming type added');
      } else {
        showError(data['error'] ?? 'Failed');
      }
    },
  );

  // Quick Add Fencing Type
  void showQuickAddFencingType() => showQuickAdd(
    title: 'Fencing Type',
    hint: 'Barbed Wire, Chain Link',
    existingNames: fencingTypes,
    onSelectExisting: (name) => selectedFencingType.value = name,
    onSubmit: (name) async {
      final data = await _formingRepository.quickAddFencingType(name);
      if (data['success'] == true) {
        final saved = data['name']?.toString() ?? name;
        if (findQuickAddName(fencingTypes, saved) == null) {
          fencingTypes.add(saved);
        }
        selectedFencingType.value = saved;
        Get.back();
        showSuccess('Fencing type added');
      } else {
        showError(data['error'] ?? 'Failed');
      }
    },
  );

  // Quick Add Maintenance Schedule
  void showQuickAddMaintenanceSchedule() => showQuickAdd(
    title: 'Maintenance Schedule',
    hint: 'Weekly, Monthly',
    existingNames: maintenanceSchedules,
    onSelectExisting: (name) => selectedMaintenanceSchedule.value = name,
    onSubmit: (name) async {
      final data = await _formingRepository.quickAddMaintenanceSchedule(name);
      if (data['success'] == true) {
        final saved = data['name']?.toString() ?? name;
        if (findQuickAddName(maintenanceSchedules, saved) == null) {
          maintenanceSchedules.add(saved);
        }
        selectedMaintenanceSchedule.value = saved;
        Get.back();
        showSuccess('Schedule added');
      } else {
        showError(data['error'] ?? 'Failed');
      }
    },
  );

  // Quick Add Document Type
  void showQuickAddDocumentType() => showQuickAdd(
    title: 'Document Type',
    hint: 'Patta, Sale Deed',
    existingNames: docTypeList,
    onSelectExisting: (name) => selectedFarmDocType.value = name,
    onSubmit: (name) async {
      final data = await _formingRepository.quickAddDocumentType(name);
      if (data['success'] == true) {
        final saved = data['name']?.toString() ?? name;
        if (findQuickAddName(docTypeList, saved) == null) {
          docTypeList.add(saved);
        }
        selectedFarmDocType.value = saved;
        Get.back();
        showSuccess('Document type added');
      } else {
        showError(data['error'] ?? 'Failed');
      }
    },
  );

  // Quick Add Crop Category
  void showQuickAddCropCategory() => showQuickAdd(
    title: 'Crop Category',
    hint: 'Vegetables, Cereals',
    onSubmit: (name) async {
      final data = await _formingRepository.quickAddCropCategory(name);
      if (data['success'] == true) {
        Get.back();
        showSuccess('Crop category added');
      } else {
        showError(data['error'] ?? 'Failed');
      }
    },
  );

  // Quick Add Crop Pattern
  void showQuickAddCropPattern() => showQuickAdd(
    title: 'Crop Pattern',
    hint: 'Monoculture, Intercropping',
    onSubmit: (name) async {
      final data = await _formingRepository.quickAddCropPattern(name);
      if (data['success'] == true) {
        Get.back();
        showSuccess('Crop pattern added');
      } else {
        showError(data['error'] ?? 'Failed');
      }
    },
  );

  // Quick Add Crop Variety
  void showQuickAddCropVariety() => showQuickAdd(
    title: 'Crop Variety',
    hint: 'Hybrid F1, Local Seed',
    onSubmit: (name) async {
      final data = await _formingRepository.quickAddCropVariety(name);
      if (data['success'] == true) {
        Get.back();
        showSuccess('Crop variety added');
      } else {
        showError(data['error'] ?? 'Failed');
      }
    },
  );

  // Quick Add Crop Quality
  void showQuickAddCropQuality() => showQuickAdd(
    title: 'Crop Quality',
    hint: 'Grade A+, Export Grade',
    onSubmit: (name) async {
      final data = await _formingRepository.quickAddCropQuality(name);
      if (data['success'] == true) {
        Get.back();
        showSuccess('Crop quality added');
      } else {
        showError(data['error'] ?? 'Failed');
      }
    },
  );

  @override
  void onClose() {
    landIdController.dispose();
    pattaNoController.dispose();
    measurementController.dispose();
    descriptionController.dispose();
    latController.dispose();
    lngController.dispose();
    soilPhController.dispose();
    doorController.dispose();
    streetController.dispose();
    notesController.dispose();
    organicRegNoController.dispose();
    fencingDetailsController.dispose();
    waterSourceMotorController.dispose();
    waterSourceDetailsController.dispose();
    electricityCustomerNoController.dispose();
    electricityPaymentDetailsController.dispose();
    electricityDetailsController.dispose();
    documentNameController.dispose();
    pincodeController.dispose();
    addressController.dispose();
    locationListController.dispose();
    super.onClose();
  }
}
