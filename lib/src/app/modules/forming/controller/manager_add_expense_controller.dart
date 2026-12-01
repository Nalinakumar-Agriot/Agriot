import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:argiot/src/app/modules/expense/model/vendor_model.dart';
import 'package:argiot/src/app/modules/forming/model/land.dart';
import 'package:argiot/src/app/modules/forming/repository/forming_repository.dart';

import '../../../../core/app_colors.dart';
import '../../../../core/quick_add_utils.dart';
import '../../registration/model/dropdown_item.dart';

class ManagerAddExpenseController extends GetxController {
  final FormingRepository _repository = Get.find();
  final RxInt farmId = 0.obs;

  final RxString selectedExpenseType = RxString('');
  final Rx<Vendor?> selectedVendor = Rx<Vendor?>(null);
  final descriptionController = TextEditingController();
  final amountController = TextEditingController();
  final paidAmountController = TextEditingController();
  final balanceAmountController = TextEditingController(text: '0');
  final dateController = TextEditingController();
  final paymentMethodController = TextEditingController();
  final quantityController = TextEditingController(text: '1');
  final unitController = ''.obs;
  final RxBool addToInventory = false.obs;
  final RxBool isLoading = false.obs;
  final RxList<Vendor> vendors = <Vendor>[].obs;
  final RxBool isSubmitting = false.obs;

  final RxList<AppDropdownItem> cropSplits = <AppDropdownItem>[].obs;
  final Rx<AppDropdownItem?> selectedCropSplit = Rx<AppDropdownItem?>(null);
  final RxBool isLoadingCropSplits = false.obs;

  // Crop passed in from the Crop Profile screen
  int initialCropId = 0;

  // Farm selection
  final RxList<Land> farms = <Land>[].obs;
  final Rx<Land?> selectedFarm = Rx<Land?>(null);
  final RxBool isLoadingFarms = false.obs;

  // Expense types from API
  final RxList<Map<String, dynamic>> expenseTypes =
      <Map<String, dynamic>>[].obs;
  final RxBool isLoadingExpenseTypes = false.obs;

  // Expense units from API
  final RxList<Map<String, dynamic>> expenseUnits =
      <Map<String, dynamic>>[].obs;
  final RxBool isLoadingUnits = false.obs;

  // Recurring expense
  final RxBool isRecurring = false.obs;
  final RxString repeatCycle = RxString('Monthly');
  final RxString reminderType = RxString('On Due Date');

  // File attachment
  final Rxn<PlatformFile> attachedFile = Rxn<PlatformFile>();

  bool get showVendorField => true;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map<String, dynamic>) {
      farmId.value = args['farmId'] as int? ?? 0;
      initialCropId = (args['cropId'] ?? args['splitId'] ?? 0) as int? ?? 0;
    } else if (args is int) {
      farmId.value = args;
    }
    dateController.text = DateTime.now().toIso8601String().split('T')[0];
    _loadExpenseDropdown();
    _loadFarms();
    amountController.addListener(_calculateBalance);
    paidAmountController.addListener(_calculateBalance);
  }

  Future<void> _loadExpenseDropdown() async {
    isLoadingExpenseTypes(true);
    isLoadingUnits(true);
    try {
      final data = await _repository.getExpenseDropdown();
      final types =
          (data['expense_types'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e))
              .toList() ??
          [];
      final units =
          (data['expense_units'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e))
              .toList() ??
          [];
      final vendorList =
          (data['vendors'] as List<dynamic>?)
              ?.map(
                (e) => Vendor(
                  id: e['id'],
                  vendorName: e['vendor_name'] ?? '',
                  businessName: e['business_name'] ?? '',
                  mobileNumber: e['mobile_number'] ?? '',
                  state: e['state'] ?? '',
                  district: e['district'] ?? '',
                  pincode: e['pincode'] ?? '',
                  createdAt: e['created_at'] ?? '',
                  farmer: e['farmer'] ?? 0,
                ),
              )
              .toList() ??
          [];
      expenseTypes.assignAll(types);
      expenseUnits.assignAll(units);
      vendors.assignAll(vendorList);
    } catch (_) {
    } finally {
      isLoadingExpenseTypes(false);
      isLoadingUnits(false);
    }
  }

  Future<void> _loadFarms() async {
    isLoadingFarms(true);
    try {
      final result = await _repository.getActiveFarms();
      farms.assignAll(result.results);
    } catch (_) {
    } finally {
      isLoadingFarms(false);
    }

    if (farmId.value <= 0) return;
    if (selectedFarm.value == null) {
      selectedFarm.value = await _resolveFarm(farmId.value);
    }
    if (selectedFarm.value == null) return;

    await _loadCropSplits(farmId.value);
    if (initialCropId > 0 && selectedCropSplit.value == null) {
      selectedCropSplit.value = await _resolveCropSplit(initialCropId);
    }
  }

  /// Returns the item that lives inside [cropSplits] so DropdownButton keeps
  /// an identity match, fetching the crop name when it is not in the list.
  Future<AppDropdownItem> _resolveCropSplit(int cropId) async {
    final existing = cropSplits.firstWhereOrNull((c) => c.id == cropId);
    if (existing != null) return existing;
    var name = '';
    try {
      name = (await _repository.getCropSplitDetails(cropId)).cropName;
    } catch (_) {
      // keep the empty name rather than dropping the selection
    }
    return _ensureItem(cropSplits, cropId, name);
  }

  /// Resolves a farm into an item of [farms], calling the farm detail
  /// endpoint only when the farm is missing from the loaded list, so the
  /// dropdown shows the exact instance it has selected.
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

  /// Returns the item that lives inside [list] so DropdownButton keeps an
  /// identity match, adding it first when the list does not have it yet.
  AppDropdownItem _ensureItem(List<AppDropdownItem> list, int id, String name) {
    final existing = list.firstWhereOrNull((i) => i.id == id);
    if (existing != null) return existing;
    final item = AppDropdownItem(id: id, name: name);
    list.add(item);
    return item;
  }

  void onFarmChanged(Land? farm) {
    selectedFarm.value = farm;
    selectedCropSplit.value = null;
    cropSplits.clear();
    if (farm != null) {
      _loadCropSplits(farm.id);
    }
  }

  Future<void> _loadCropSplits(int farmId) async {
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

  void _calculateBalance() {
    final total = double.tryParse(amountController.text) ?? 0;
    final paid = double.tryParse(paidAmountController.text) ?? 0;
    final balance = (total - paid).clamp(0, double.infinity);
    balanceAmountController.text = balance.toStringAsFixed(2);
  }

  void toggleAddToInventory(bool? val) {
    addToInventory.value = val ?? false;
  }

  Future<void> pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
          'pdf',
          'jpg',
          'jpeg',
          'png',
          'doc',
          'docx',
          'xls',
          'xlsx',
        ],
      );
      if (result != null && result.files.isNotEmpty) {
        attachedFile.value = result.files.first;
      }
    } catch (_) {}
  }

  void removeFile() {
    attachedFile.value = null;
  }

  Future<void> submitExpense() async {
    // Validation: Farm required
    if (selectedFarm.value == null && farmId.value == 0) {
      Get.snackbar(
        'Error',
        'Please select a Farm Land.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
      return;
    }

    // Validation: Expense Type required
    if (selectedExpenseType.value.isEmpty) {
      Get.snackbar(
        'Error',
        'Please select an Expense Type.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
      return;
    }

    // Validation: Description required
    if (descriptionController.text.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter a description for this expense.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
      return;
    }

    // Validation: Amount required and > 0
    if (amountController.text.isEmpty ||
        double.tryParse(amountController.text) == null ||
        double.parse(amountController.text) <= 0) {
      Get.snackbar(
        'Error',
        'Please enter a valid Actual Price.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
      return;
    }

    // Validation: Date required
    if (dateController.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Please select a date.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
      return;
    }

    // Validation: Vendor required if balance > 0 and type is vendor-based
    final balance = double.tryParse(balanceAmountController.text) ?? 0;
    if (showVendorField && selectedVendor.value == null && balance > 0) {
      Get.snackbar(
        'Error',
        'Please select a Vendor to log the outstanding balance!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
      return;
    }

    isSubmitting.value = true;
    try {
      final totalAmount = double.parse(amountController.text);

      final effectiveFarmId = selectedFarm.value?.id ?? farmId.value;

      await _repository.createTransaction(
        farmId: effectiveFarmId,
        description: descriptionController.text.trim(),
        amount: (-totalAmount).toStringAsFixed(2),
        category: selectedExpenseType.value,
        vendor: selectedVendor.value?.id,
        balanceAmount: balance > 0 ? balance.toStringAsFixed(2) : null,
        closeDate: dateController.text,
        paymentMethod: paymentMethodController.text,
        quantity: quantityController.text,
        unit: unitController.value,
        addToInventory: addToInventory.value,
        cropSplitId: selectedCropSplit.value?.id,
        isRecurring: isRecurring.value,
        repeatCycle: isRecurring.value ? repeatCycle.value : null,
        reminderType: isRecurring.value ? reminderType.value : null,
      );

      Get.back(result: true);
      Get.snackbar(
        'Success',
        'Farm expense logged successfully to Ledger!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.primary,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to create expense: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  // Quick Add Expense Type via API
  Future<String> quickAddExpenseType(String name) async {
    final existing = findQuickAddName(
      expenseTypes.map((item) => item['name']?.toString() ?? ''),
      name,
    );
    if (existing != null) {
      selectedExpenseType.value = existing;
      return existing;
    }

    final result = await _repository.quickAddExpenseType(
      name.trim().replaceAll(RegExp(r'\s+'), ' '),
    );
    if (result['success'] != true) {
      throw StateError(
        result['error']?.toString() ?? 'Failed to add expense type',
      );
    }
    final savedName = result['name']?.toString() ?? name;
    final canonical =
        findQuickAddName(
          expenseTypes.map((item) => item['name']?.toString() ?? ''),
          savedName,
        ) ??
        savedName;
    if (findQuickAddName(
          expenseTypes.map((item) => item['name']?.toString() ?? ''),
          canonical,
        ) ==
        null) {
      expenseTypes.add({
        'id': result['id'],
        'name': canonical,
        'is_vendor_based': result['is_vendor_based'] ?? false,
      });
    }
    selectedExpenseType.value = canonical;
    return canonical;
  }

  // Quick Add Expense Unit via API
  Future<String> quickAddExpenseUnit(String name) async {
    final existing = findQuickAddName(
      expenseUnits.map((item) => item['name']?.toString() ?? ''),
      name,
    );
    if (existing != null) {
      unitController.value = existing;
      return existing;
    }

    final result = await _repository.quickAddExpenseUnit(
      name.trim().replaceAll(RegExp(r'\s+'), ' '),
    );
    if (result['success'] != true) {
      throw StateError(result['error']?.toString() ?? 'Failed to add unit');
    }
    final savedName = result['name']?.toString() ?? name;
    final canonical =
        findQuickAddName(
          expenseUnits.map((item) => item['name']?.toString() ?? ''),
          savedName,
        ) ??
        savedName;
    if (findQuickAddName(
          expenseUnits.map((item) => item['name']?.toString() ?? ''),
          canonical,
        ) ==
        null) {
      expenseUnits.add({'id': result['id'], 'name': canonical});
    }
    unitController.value = canonical;
    return canonical;
  }

  // Quick Add Vendor via API
  Future<String> quickAddExpenseVendor({
    required String vendorName,
    String? businessName,
    String? mobileNumber,
  }) async {
    final existing = vendors.firstWhereOrNull(
      (vendor) =>
          normalizeQuickAddName(vendor.vendorName) ==
          normalizeQuickAddName(vendorName),
    );
    if (existing != null) {
      selectedVendor.value = existing;
      return existing.vendorName;
    }

    final result = await _repository.quickAddExpenseVendor(
      vendorName: vendorName.trim().replaceAll(RegExp(r'\s+'), ' '),
      businessName: businessName,
      mobileNumber: mobileNumber,
    );
    if (result['success'] != true) {
      throw StateError(result['error']?.toString() ?? 'Failed to add vendor');
    }
    final savedName = result['vendor_name']?.toString() ?? vendorName;
    final matchingVendor = vendors.firstWhereOrNull(
      (vendor) =>
          normalizeQuickAddName(vendor.vendorName) ==
          normalizeQuickAddName(savedName),
    );
    final selected =
        matchingVendor ??
        Vendor(
          id: (result['id'] as num?)?.toInt() ?? 0,
          vendorName: savedName,
          businessName: businessName ?? '',
          mobileNumber: mobileNumber ?? '',
          state: '',
          district: '',
          pincode: '',
          createdAt: DateTime.now().toIso8601String(),
          farmer: 0,
        );
    if (matchingVendor == null) vendors.add(selected);
    selectedVendor.value = selected;
    return selected.vendorName;
  }

  @override
  void onClose() {
    amountController.removeListener(_calculateBalance);
    paidAmountController.removeListener(_calculateBalance);
    descriptionController.dispose();
    amountController.dispose();
    paidAmountController.dispose();
    balanceAmountController.dispose();
    dateController.dispose();
    paymentMethodController.dispose();
    quantityController.dispose();
    super.onClose();
  }
}
