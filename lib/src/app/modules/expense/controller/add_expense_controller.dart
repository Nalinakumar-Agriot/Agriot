import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import '../../expense/model/vendor_model.dart';
import '../../forming/model/crop_split_model.dart';
import '../../forming/model/land.dart';
import '../../forming/model/transaction_model.dart';
import '../../forming/repository/forming_repository.dart';

class AddExpenseController extends GetxController {
  final FormingRepository _repository = FormingRepository();
  final ImagePicker _imagePicker = ImagePicker();

  final Rx<String?> selectedCategory = Rx<String?>(null);
  final Rx<String?> selectedFarm = Rx<String?>(null);
  final Rxn<Vendor> selectedVendor = Rxn<Vendor>();
  final Rx<String?> selectedCropSplit = Rx<String?>(null);
  final Rx<String?> selectedUnit = Rx<String?>(null);

  final descriptionController = TextEditingController();
  final amountController = TextEditingController();
  final paidAmountController = TextEditingController();
  final balanceController = TextEditingController();
  final channelController = TextEditingController();
  final quantityController = TextEditingController();

  final Rx<DateTime?> closeDate = Rx<DateTime?>(null);
  final RxBool isRecurring = false.obs;
  final RxString repeatCycle = 'Monthly'.obs;
  final RxString reminderType = 'On Due Date'.obs;
  final Rx<DateTime?> reminderCustomDate = Rx<DateTime?>(null);

  final RxBool addToInventory = false.obs;
  final Rx<String?> selectedDocumentType = Rx<String?>(null);
  final Rx<File?> selectedFile = Rx<File?>(null);

  final RxList<Land> farms = <Land>[].obs;
  final RxList<Vendor> vendors = <Vendor>[].obs;
  final RxList<CropSplitModel> cropSplits = <CropSplitModel>[].obs;
  final RxList<Map<String, dynamic>> categories = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> units = <Map<String, dynamic>>[].obs;

  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;

  final Rxn<Transaction> editingExpense = Rxn<Transaction>();
  bool get isEditMode => editingExpense.value != null;

  @override
  void onInit() {
    super.onInit();
    closeDate.value = DateTime.now();
    final arguments = Get.arguments;
    if (arguments is Transaction) {
      editingExpense.value = arguments;
    }
    loadDropdowns().then((_) async {
      if (arguments is Transaction) {
        await loadExpenseForEdit(arguments);
      } else if (arguments is Map) {
        await _applyFarmCropArguments(arguments);
      }
    });
  }

  @override
  void onClose() {
    descriptionController.dispose();
    amountController.dispose();
    paidAmountController.dispose();
    balanceController.dispose();
    channelController.dispose();
    quantityController.dispose();
    super.onClose();
  }

  Future<void> loadDropdowns() async {
    isLoading(true);
    await Future.wait([
      fetchFarms(),
      fetchVendors(),
      fetchCategories(),
      fetchUnits(),
    ]);
    isLoading(false);
  }

  Future<void> fetchFarms() async {
    try {
      final result = await _repository.getActiveFarms();
      farms.assignAll(result.results);
    } catch (_) {}
  }

  Future<void> fetchVendors() async {
    try {
      final data = await _repository.getExpenseDropdown();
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
      vendors.assignAll(vendorList);
    } catch (_) {}
  }

  Future<void> fetchCategories() async {
    try {
      final data = await _repository.getExpenseDropdown();
      final types =
          (data['expense_types'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e))
              .toList() ??
          [];
      categories.assignAll(types);
    } catch (_) {}
  }

  Future<void> fetchUnits() async {
    try {
      final data = await _repository.getExpenseDropdown();
      final unitsData =
          (data['expense_units'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e))
              .toList() ??
          [];
      units.assignAll(unitsData);
    } catch (_) {}
  }

  Future<void> fetchCropSplits(int farmId) async {
    try {
      final result = await _repository.getCropSplits(
        farmId: farmId,
        pageSize: 50,
        isActive: true,
      );
      cropSplits.assignAll(result.results);
    } catch (_) {
      cropSplits.clear();
    }
  }

  Future<void> _applyFarmCropArguments(Map arguments) async {
    final farmId = int.tryParse(
      (arguments['farmId'] ?? arguments['farm_id'] ?? '').toString(),
    );
    final cropId = int.tryParse(
      (arguments['cropId'] ?? arguments['crop_split_id'] ?? '').toString(),
    );
    if (farmId == null) return;

    final farm = farms.firstWhereOrNull((item) => item.id == farmId);
    if (farm != null) selectedFarm.value = farm.name;
    await fetchCropSplits(farmId);
    if (cropId != null &&
        cropSplits.any((split) => split.id == cropId)) {
      selectedCropSplit.value = cropId.toString();
    }
  }

  void onFarmChanged(String? farmName) {
    selectedFarm.value = farmName;
    selectedCropSplit.value = null;
    final farm = farms.firstWhereOrNull((f) => f.name == farmName);
    if (farm != null) {
      fetchCropSplits(farm.id);
    } else {
      cropSplits.clear();
    }
  }

  void onAmountChanged() {
    final actual = double.tryParse(amountController.text) ?? 0;
    final paid = double.tryParse(paidAmountController.text) ?? 0;
    final balance = (actual - paid).clamp(0.0, actual);
    balanceController.text = balance > 0 ? balance.toStringAsFixed(2) : '';
  }

  void onPaidAmountChanged() {
    final actual = double.tryParse(amountController.text) ?? 0;
    final paid = double.tryParse(paidAmountController.text) ?? 0;
    final balance = (actual - paid).clamp(0.0, actual);
    balanceController.text = balance > 0 ? balance.toStringAsFixed(2) : '';
  }

  Future<void> selectDate(BuildContext context, bool isCloseDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2101),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Color(0xFF009B65),
            onPrimary: Colors.white,
            onSurface: Color(0xFF1F2937),
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      if (isCloseDate) {
        closeDate.value = picked;
      } else {
        reminderCustomDate.value = picked;
      }
    }
  }

  Future<void> save() async {
    if (!isEditMode &&
        (selectedFarm.value == null || selectedFarm.value!.isEmpty)) {
      Get.snackbar('Error', 'Please select a farm');
      return;
    }
    if (selectedCategory.value == null || selectedCategory.value!.isEmpty) {
      Get.snackbar('Error', 'Please select an expense type');
      return;
    }
    if (descriptionController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Please enter a description');
      return;
    }
    final amount = double.tryParse(amountController.text) ?? 0;
    if (amount <= 0) {
      Get.snackbar('Error', 'Please enter a valid amount');
      return;
    }
    // Validation: Vendor required if balance > 0 and type is vendor-based
    final balance = double.tryParse(balanceController.text) ?? 0;
    if (selectedVendor.value == null && balance > 0) {
      Get.snackbar(
        'Error',
        'Please select a Vendor to log the outstanding balance!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
      return;
    }

    isSaving(true);
    try {
      final farm = farms.firstWhereOrNull((f) => f.name == selectedFarm.value);
      if (!isEditMode && farm == null) {
        Get.snackbar('Error', 'Please select a valid farm');
        return;
      }
      final farmId = farm?.id ??
          (editingExpense.value?.farm == 0
              ? null
              : editingExpense.value?.farm);
      final paidAmount = double.tryParse(paidAmountController.text) ?? 0;
      final balanceAmount = (amount - paidAmount).clamp(0.0, amount);
      final closeDateStr = closeDate.value != null
          ? DateFormat('yyyy-MM-dd').format(closeDate.value!)
          : DateTime.now().toIso8601String().split('T')[0];

      final body = <String, dynamic>{
        'description': descriptionController.text.trim(),
        'amount': (-amount),
        'category': selectedCategory.value,
        'category_color': '#f69c55',
        'tags': isEditMode
            ? editingExpense.value?.tags ?? 'Outflow'
            : 'Outflow',
        'status': 'Cost',
        'close_date': closeDateStr,
      };
      if (farmId != null) body['farm_id'] = farmId;
      if (selectedVendor.value != null) {
        body['vendor_name_text'] = selectedVendor.value!.vendorName;
      }
      if (balanceAmount > 0) {
        body['balance_amount'] = balanceAmount;
      }
      if (channelController.text.isNotEmpty) {
        body['payment_method'] = channelController.text.trim();
      }
      if (quantityController.text.isNotEmpty) {
        body['quantity'] = quantityController.text.trim();
      }
      if (selectedUnit.value != null) {
        body['unit'] = selectedUnit.value;
      }
      if (selectedCropSplit.value != null) {
        final splitId = int.tryParse(selectedCropSplit.value!);
        if (splitId != null) body['crop_split_id'] = splitId;
      }
      if (addToInventory.value) {
        body['add_to_inventory'] = 'true';
      }

      if (isEditMode) {
        final cropSplitId = selectedCropSplit.value != null
            ? int.tryParse(selectedCropSplit.value!)
            : null;
        if (cropSplitId != null) body['crop_split_id'] = cropSplitId;
        await _repository.updateExpense(
          expenseId: editingExpense.value!.id,
          data: body,
        );
        Get.back(result: true);
        Get.snackbar('Success', 'Expense updated successfully');
      } else {
        await _repository.createTransaction(
          farmId: farmId!,
          description: descriptionController.text.trim(),
          amount: (-amount).toStringAsFixed(2),
          category: selectedCategory.value ?? '',
          vendor: selectedVendor.value?.id,
          balanceAmount: balanceAmount > 0
              ? balanceAmount.toStringAsFixed(2)
              : null,
          closeDate: closeDateStr,
          paymentMethod: channelController.text.isNotEmpty
              ? channelController.text.trim()
              : null,
          quantity: quantityController.text.isNotEmpty
              ? quantityController.text.trim()
              : null,
          unit: selectedUnit.value,
          addToInventory: addToInventory.value,
          cropSplitId: selectedCropSplit.value != null
              ? int.tryParse(selectedCropSplit.value!)
              : null,
          isRecurring: isRecurring.value,
          repeatCycle: isRecurring.value ? repeatCycle.value : null,
          reminderType: isRecurring.value ? reminderType.value : null,
          reminderCustomDate:
              isRecurring.value &&
                  reminderType.value == 'Custom' &&
                  reminderCustomDate.value != null
              ? DateFormat('yyyy-MM-dd').format(reminderCustomDate.value!)
              : null,
          documentFile: selectedFile.value,
          documentType: selectedDocumentType.value,
        );
        Get.back(result: true);
        Get.snackbar('Success', 'Expense added successfully');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to save expense: $e');
    } finally {
      isSaving(false);
    }
  }

  Future<void> loadExpenseForEdit(Transaction expense) async {
    editingExpense.value = expense;
    selectedCategory.value = expense.category;
    descriptionController.text = expense.description;
    amountController.text = expense.amountValue.abs().toString();
    paidAmountController.text = expense.paidAmount.toString();
    balanceController.text = (expense.balanceDue ?? 0).toString();
    channelController.text = expense.paymentMethod;
    quantityController.text = expense.quantity ?? '';
    selectedUnit.value = expense.unit;

    if (expense.closeDate.isNotEmpty) {
      closeDate.value = DateTime.tryParse(expense.closeDate);
    }

    final farm = farms.firstWhereOrNull(
      (item) => item.id == expense.farm || item.name == expense.farmName,
    );
    if (farm != null) {
      selectedFarm.value = farm.name;
    } else if (expense.farmName != null) {
      selectedFarm.value = expense.farmName;
    }

    if (expense.farm > 0) {
      await fetchCropSplits(expense.farm);
      final splitId = expense.cropSplitId;
      if (splitId != null &&
          cropSplits.any((split) => split.id == splitId)) {
        selectedCropSplit.value = splitId.toString();
      }
    }

    if (expense.vendorName != null) {
      final match = vendors.firstWhereOrNull(
        (v) => v.vendorName == expense.vendorName,
      );
      if (match != null) selectedVendor.value = match;
    }
    isRecurring.value = expense.isRecurring;
    if (expense.repeatCycle != null) {
      repeatCycle.value = expense.repeatCycle!;
    }
    if (expense.reminderType != null) {
      reminderType.value = expense.reminderType!;
    }
    if (expense.reminderCustomDate != null) {
      reminderCustomDate.value = DateTime.tryParse(expense.reminderCustomDate!);
    }
  }

  Future<void> pickFile({required bool fromCamera}) async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
        imageQuality: 80,
      );
      if (pickedFile != null) {
        selectedFile.value = File(pickedFile.path);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to pick file: $e');
    }
  }

  Future<void> pickFileFromDocuments() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
          'pdf',
          'doc',
          'docx',
          'xls',
          'xlsx',
          'jpg',
          'jpeg',
          'png',
        ],
      );
      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        if (file.size > 10 * 1024 * 1024) {
          Get.snackbar('Error', 'File size must be less than 10MB');
          return;
        }
        selectedFile.value = File(file.path!);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to pick file: $e');
    }
  }

  void cancel() {
    Get.back();
  }

  Future<Map<String, dynamic>> quickAddVendor({
    required String vendorName,
    String? businessName,
    String? mobileNumber,
  }) async => _repository.quickAddExpenseVendor(
    vendorName: vendorName,
    businessName: businessName,
    mobileNumber: mobileNumber,
  );

  Future<Map<String, dynamic>> quickAddUnit(String name) async =>
      _repository.quickAddExpenseUnit(name);

  Future<Map<String, dynamic>> quickAddExpenseType(String name) async =>
      _repository.quickAddExpenseType(name);
}
