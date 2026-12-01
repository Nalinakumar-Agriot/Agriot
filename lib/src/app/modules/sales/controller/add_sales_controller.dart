import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:argiot/src/app/widgets/searchable_dropdown.dart';
import '../../../../core/quick_add_utils.dart';
import '../../forming/model/land.dart';
import '../../forming/repository/forming_repository.dart';
import '../model/sales_transaction_model.dart';
import '../repository/sales_repository.dart';

class AddSalesController extends GetxController {
  final SalesRepository _repository = SalesRepository();
  final ImagePicker _imagePicker = ImagePicker();
  final formKey = GlobalKey<FormState>();

  final Rxn<int> selectedCustomerType = Rxn<int>();
  final Rxn<int> selectedCustomerId = Rxn<int>();
  final Rxn<HarvestedCrop> selectedHarvestedCrop = Rxn<HarvestedCrop>();
  final Rxn<Land> selectedFarm = Rxn<Land>();
  final RxString customItemName = ''.obs;
  final RxBool isCustomItemSelected = false.obs;

  final quantityController = TextEditingController();
  final amountController = TextEditingController();
  final gstRate = '0'.obs;
  final customGstRateController = TextEditingController();
  final discountController = TextEditingController();
  final discountType = 'amount'.obs;
  final commissionController = TextEditingController();
  final commissionType = 'amount'.obs;
  final paymentMethodController = TextEditingController(text: 'Bank Transfer');
  final paidAmountController = TextEditingController();

  final Rx<DateTime?> closeDate = Rx<DateTime?>(null);
  final Rx<DateTime?> paymentDueDate = Rx<DateTime?>(null);

  final RxBool hasSaleExpenses = false.obs;
  final RxList<SaleExpense> saleExpenses = <SaleExpense>[].obs;

  final Rxn<File?> selectedFile = Rxn<File?>();
  final Rxn<SalesTransaction> editingSale = Rxn<SalesTransaction>();
  bool get isEditMode => editingSale.value != null;

  final RxList<Land> farms = <Land>[].obs;
  final RxList<Map<String, dynamic>> buyers = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> customers = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> vendors = <Map<String, dynamic>>[].obs;
  final RxList<HarvestedCrop> harvestedCrops = <HarvestedCrop>[].obs;
  final RxList<CustomerTypeInfo> customerTypes = <CustomerTypeInfo>[].obs;
  final RxList<String> expenseCategories = <String>[].obs;
  final RxList<String> units = <String>[
    'Tons',
    'Kg',
    'Quintal',
    'Bags',
    'Boxes',
    'Liters',
    'Units',
    'Bundles',
    'Bales',
    'Loads',
    'Acres',
    'Hours',
  ].obs;

  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;

  // Computed values
  final RxDouble subtotalValuation = 0.0.obs;
  final RxDouble gstAmountValue = 0.0.obs;
  final RxDouble discountAmountValue = 0.0.obs;
  final RxDouble commissionAmountValue = 0.0.obs;
  final RxDouble netAmount = 0.0.obs;
  final RxDouble balanceDue = 0.0.obs;
  final RxString selectedUnit = 'Tons'.obs;
  int? _initialFarmId;
  int? _initialCropId;
  int? _initialSplitId;
  String? _initialCropName;
  String? _initialGrade;
  String? _initialUnit;
  double? _initialQuantity;

  @override
  void onInit() {
    super.onInit();
    final arguments = Get.arguments;
    if (arguments is Map) {
      _initialFarmId = arguments['farmId'] as int?;
      _initialCropId = arguments['cropId'] as int?;
      _initialSplitId = arguments['splitId'] as int?;
      _initialCropName = arguments['cropName'] as String?;
      _initialGrade = arguments['grade'] as String?;
      _initialUnit = arguments['unit'] as String?;
      _initialQuantity = (arguments['quantity'] as num?)?.toDouble();
    }
    closeDate.value = DateTime.now();
    loadDropdowns();
    amountController.addListener(recalculateTotals);
    quantityController.addListener(_onQuantityChanged);
    discountController.addListener(recalculateTotals);
    commissionController.addListener(recalculateTotals);
    paidAmountController.addListener(_onPaidAmountChanged);
    customGstRateController.addListener(recalculateTotals);
  }

  @override
  void onClose() {
    quantityController.dispose();
    amountController.dispose();
    customGstRateController.dispose();
    discountController.dispose();
    commissionController.dispose();
    paymentMethodController.dispose();
    paidAmountController.dispose();
    super.onClose();
  }

  Future<void> loadDropdowns() async {
    isLoading(true);
    await Future.wait([
      fetchFarms(),
      fetchCustomers(),
      fetchCustomerTypes(),
      fetchHarvestedCrops(),
      fetchVendors(),
      fetchExpenseDropdowns(),
    ]);
    await _applyInitialSelection();
    isLoading(false);
  }

  Future<void> _applyInitialSelection() async {
    if (isEditMode ||
        (_initialFarmId == null &&
            _initialCropId == null &&
            _initialSplitId == null)) {
      return;
    }

    final farm = _initialFarmId == null
        ? null
        : farms.firstWhereOrNull((item) => item.id == _initialFarmId);
    if (farm != null) {
      selectedFarm.value = farm;
      await fetchHarvestedCrops(
        farmId: farm.id,
        splitId: _initialSplitId,
        grade: _initialSplitId == null ? null : _initialGrade,
      );
    } else if (_initialSplitId != null) {
      await fetchHarvestedCrops(splitId: _initialSplitId, grade: _initialGrade);
    }

    final crop = harvestedCrops.firstWhereOrNull((item) {
      final matchesGrade =
          _initialGrade == null ||
          item.grade?.toLowerCase() == _initialGrade!.toLowerCase();
      if (!matchesGrade) return false;
      if (_initialSplitId != null) return item.splitId == _initialSplitId;
      if (_initialCropId != null) return item.cropId == _initialCropId;
      return _initialCropName != null &&
          item.cropName.toLowerCase() == _initialCropName!.toLowerCase();
    });
    if (crop != null) {
      selectedHarvestedCrop.value = crop;
      selectedUnit.value = _normalizeUnit(_initialUnit);
      if (_initialQuantity != null && _initialQuantity! > 0) {
        quantityController.text = _initialQuantity!.toString();
        if (crop.price > 0) {
          amountController.text = (_initialQuantity! * crop.price)
              .toStringAsFixed(2);
        }
      } else if (crop.price > 0) {
        amountController.text = crop.price.toStringAsFixed(2);
      }
    }
  }

  Future<void> fetchFarms() async {
    try {
      final farmResult = await FormingRepository().getActiveFarms();
      farms.assignAll(farmResult.results);
    } catch (_) {
      try {
        final result = await _repository.getDropdowns();
        final farmList = result['farms'] as List<dynamic>? ?? [];
        farms.clear();
        for (var f in farmList) {
          farms.add(
            Land(
              id: f['id'] ?? 0,
              name: f['land_name'] ?? f['name'] ?? '',
              address: f['address'] ?? '',
              measurementValue:
                  double.tryParse(f['total_area']?.toString() ?? '0') ?? 0.0,
              measurementUnit: 'Acres',
              landCropCount: f['crop_count'] ?? 0,
              crops: [],
              latitude: f['latitude']?.toString(),
              longitude: f['longitude']?.toString(),
            ),
          );
        }
      } catch (_) {}
    }
  }

  Future<void> fetchCustomers() async {
    try {
      final data = await _repository.getCustomers();
      customers.assignAll(data);
      buyers.assignAll(data);
    } catch (_) {}
  }

  Future<void> fetchCustomerTypes() async {
    try {
      final data = await _repository.getCustomerTypes();
      customerTypes.assignAll(data);
    } catch (_) {}
  }

  Future<void> fetchHarvestedCrops({
    int? farmId,
    int? splitId,
    String? grade,
  }) async {
    try {
      final data = await _repository.getHarvestedCrops(
        farmId: farmId,
        splitId: splitId,
        grade: grade,
      );
      harvestedCrops.assignAll(data);
    } catch (e) {
      Get.snackbar('Error', 'Unable to load harvested crops: $e');
    }
  }

  Future<void> fetchVendors() async {
    try {
      final data = await _repository.getVendors();
      vendors.assignAll(data);
    } catch (_) {}
  }

  Future<void> fetchExpenseDropdowns() async {
    try {
      final data = await _repository.getExpenseDropdowns();
      final cats = data['expense_types'] as List<dynamic>? ?? [];
      expenseCategories.assignAll(
        cats.map((cat) => cat['name'] as String).cast<String>(),
      );
      if (expenseCategories.isNotEmpty) {
        for (final expense in saleExpenses) {
          if (!expenseCategories.contains(expense.category)) {
            expense.category = expenseCategories.first;
          }
        }
        saleExpenses.refresh();
      }
    } catch (_) {}
  }

  void onFarmChanged(Land? farm) {
    selectedFarm.value = farm;
    selectedHarvestedCrop.value = null;
    isCustomItemSelected.value = false;
    fetchHarvestedCrops(farmId: farm?.id);
  }

  void onCustomItemSelected() {
    selectedHarvestedCrop.value = null;
    isCustomItemSelected.value = true;
  }

  void onHarvestedCropChanged(HarvestedCrop? crop) {
    selectedHarvestedCrop.value = crop;
    isCustomItemSelected.value = false;
    if (crop != null) {
      selectedUnit.value = _normalizeUnit(crop.unit);
      if (selectedFarm.value == null && crop.farmId != null) {
        selectedFarm.value = farms.firstWhereOrNull(
          (farm) => farm.id == crop.farmId,
        );
      }
    }
    if (crop != null && crop.price > 0) {
      final qty = double.tryParse(quantityController.text) ?? 0;
      if (qty > 0 && !_isAmountManuallyEdited) {
        amountController.text = (qty * crop.price).toStringAsFixed(2);
      }
    }
    recalculateTotals();
  }

  bool _isAmountManuallyEdited = false;

  String _normalizeUnit(String? unit) {
    final normalizedUnit = unit?.trim();
    if (normalizedUnit == null || normalizedUnit.isEmpty) return 'Tons';
    if (normalizedUnit.toLowerCase() == 'ton') return 'Tons';
    return units.firstWhere(
      (availableUnit) =>
          availableUnit.toLowerCase() == normalizedUnit.toLowerCase(),
      orElse: () => 'Tons',
    );
  }

  void onAmountChanged() {
    _isAmountManuallyEdited = true;
    recalculateTotals();
  }

  bool _isPaidManuallyEdited = false;
  void _onPaidAmountChanged() {
    _isPaidManuallyEdited = true;
    _updateBalanceFromPaid();
  }

  void _onQuantityChanged() {
    final crop = selectedHarvestedCrop.value;
    if (crop != null && crop.price > 0 && !_isAmountManuallyEdited) {
      final qty = double.tryParse(quantityController.text) ?? 0;
      if (qty > 0) {
        amountController.text = (qty * crop.price).toStringAsFixed(2);
      }
    }
    recalculateTotals();
  }

  void recalculateTotals() {
    final amount = double.tryParse(amountController.text) ?? 0;
    subtotalValuation.value = amount;

    // GST
    double gstPct = 0;
    if (gstRate.value == 'custom') {
      gstPct = double.tryParse(customGstRateController.text) ?? 0;
    } else {
      gstPct = double.tryParse(gstRate.value) ?? 0;
    }
    gstAmountValue.value = (amount * gstPct) / 100.0;

    // Discount
    final discVal = double.tryParse(discountController.text) ?? 0;
    if (discountType.value == 'percent') {
      discountAmountValue.value = (amount * discVal) / 100.0;
    } else {
      discountAmountValue.value = discVal;
    }

    // Commission
    final commVal = double.tryParse(commissionController.text) ?? 0;
    if (commissionType.value == 'percent') {
      commissionAmountValue.value = (amount * commVal) / 100.0;
    } else {
      commissionAmountValue.value = commVal;
    }

    // Net total
    netAmount.value =
        amount +
        gstAmountValue.value -
        discountAmountValue.value -
        commissionAmountValue.value;
    if (netAmount.value < 0) netAmount.value = 0;

    // Auto-fill paid amount if not manually edited
    if (!_isPaidManuallyEdited || paidAmountController.text.isEmpty) {
      paidAmountController.text = netAmount.value.toStringAsFixed(2);
      _isPaidManuallyEdited = false;
    }

    _updateBalanceFromPaid();
  }

  void _updateBalanceFromPaid() {
    final paid = double.tryParse(paidAmountController.text) ?? 0;
    final clampedPaid = paid.clamp(0.0, netAmount.value);
    balanceDue.value = netAmount.value - clampedPaid;
    if (balanceDue.value < 0.01) balanceDue.value = 0;

    // Update payment due date visibility
    if (balanceDue.value > 0 && paymentDueDate.value == null) {
      // Web parity: add_sale.html due_date input defaults to today ({{ today }})
      // and keeps its value if the balance later drops to 0 and rises again.
      final now = DateTime.now();
      paymentDueDate.value = DateTime(now.year, now.month, now.day);
    }
  }

  void setPaidFull() {
    paidAmountController.text = netAmount.value.toStringAsFixed(2);
    _isPaidManuallyEdited = true;
    _updateBalanceFromPaid();
  }

  void setPaidZero() {
    paidAmountController.text = '0.00';
    _isPaidManuallyEdited = true;
    _updateBalanceFromPaid();
  }

  void onGstRateChanged(String? value) {
    gstRate.value = value ?? '0';
    recalculateTotals();
  }

  void onDiscountTypeChanged(String type) {
    discountType.value = type;
    recalculateTotals();
  }

  void onCommissionTypeChanged(String type) {
    commissionType.value = type;
    recalculateTotals();
  }

  // Sale Expenses
  void toggleSaleExpenses(bool value) {
    hasSaleExpenses.value = value;
    if (value && saleExpenses.isEmpty) {
      addExpenseRow();
    }
  }

  void addExpenseRow() {
    saleExpenses.add(
      SaleExpense(
        category: expenseCategories.isNotEmpty
            ? expenseCategories.first
            : 'Transport & Logistics',
      ),
    );
  }

  void removeExpenseRow(int index) {
    saleExpenses.removeAt(index);
  }

  double get totalSaleExpenses =>
      saleExpenses.fold(0.0, (sum, e) => sum + e.amount);

  double get realizedInflow => paidAmountController.text.isNotEmpty
      ? (double.tryParse(paidAmountController.text) ?? 0) -
            (hasSaleExpenses.value ? totalSaleExpenses : 0)
      : 0;

  // Date picker
  Future<void> selectDate(BuildContext context, bool isCloseDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isCloseDate
          ? (closeDate.value ?? DateTime.now())
          : (paymentDueDate.value ?? DateTime.now()),
      firstDate: DateTime(2020),
      lastDate: DateTime(2101),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Color(0xFFF59E0B),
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
        paymentDueDate.value = picked;
      }
    }
  }

  Future<void> save() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    final farm = selectedFarm.value;
    if (farm?.isInactive == true) {
      Get.snackbar(
        'Farm is Inactive',
        "Farm '${farm?.name ?? 'Farm'}' is Inactive (View-Only). "
            'Activate the farm first.',
      );
      return;
    }
    if (_initialSplitId != null &&
        selectedHarvestedCrop.value?.splitId != _initialSplitId) {
      Get.snackbar(
        'Error',
        'The selected harvest stock could not be loaded. Please try again.',
      );
      return;
    }
    if (balanceDue.value > 0 && paymentDueDate.value == null) {
      Get.snackbar(
        'Error',
        'Please select payment due date for outstanding balance',
      );
      return;
    }

    isSaving(true);
    try {
      final buyerName = _getSelectedBuyerName();
      final category = _getCategoryValue();
      final customItem = selectedHarvestedCrop.value == null
          ? customItemName.value
          : null;
      final closeDateStr = DateFormat('yyyy-MM-dd').format(closeDate.value!);
      final dueDateStr = paymentDueDate.value != null
          ? DateFormat('yyyy-MM-dd').format(paymentDueDate.value!)
          : null;
      final paidAmount = double.tryParse(paidAmountController.text) ?? 0;
      final amount = double.tryParse(amountController.text) ?? 0;

      await _repository.createSale(
        description: buyerName,
        category: category,
        customItemName: customItem,
        farmId: selectedFarm.value?.id,
        cropSplitId: selectedHarvestedCrop.value?.splitId,
        grade: selectedHarvestedCrop.value?.grade,
        loadWeight: quantityController.text.isNotEmpty
            ? quantityController.text
            : null,
        unit: selectedUnit.value,
        amount: amount,
        gstRate: gstRate.value,
        customGstRate: double.tryParse(customGstRateController.text) ?? 0,
        discount: double.tryParse(discountController.text) ?? 0,
        discountType: discountType.value,
        commission: double.tryParse(commissionController.text) ?? 0,
        commissionType: commissionType.value,
        paymentMethod: paymentMethodController.text.isNotEmpty
            ? paymentMethodController.text
            : 'Bank Transfer',
        closeDate: closeDateStr,
        paidAmount: paidAmount,
        dueDate: dueDateStr,
        hasSaleExpenses: hasSaleExpenses.value,
        saleExpenses: hasSaleExpenses.value ? saleExpenses.toList() : null,
      );

      Get.back(result: true);
      Get.snackbar('Success', 'Sale added successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to save sale: $e');
    } finally {
      isSaving(false);
    }
  }

  String _getSelectedBuyerName() {
    if (selectedCustomerId.value != null) {
      final customer = customers.firstWhereOrNull(
        (c) => c['id'] == selectedCustomerId.value,
      );
      if (customer != null) {
        // Web parity: add_sale.html posts <option value="{{ customer.name }}">
        return customer['name'] ?? '';
      }
    }
    return '';
  }

  String _getCategoryValue() {
    if (selectedHarvestedCrop.value != null) {
      final crop = selectedHarvestedCrop.value!;
      return crop.grade == null || crop.grade!.isEmpty
          ? crop.cropName
          : '${crop.cropName} (${crop.grade})';
    }
    if (customItemName.value.isNotEmpty) {
      return '__other__';
    }
    return '';
  }

  void loadSaleForEdit(SalesTransaction sale) {
    editingSale.value = sale;
    quantityController.text = sale.quantity ?? '';
    amountController.text = sale.subtotalValuation.toString();
    paymentMethodController.text = sale.paymentMethod;
    selectedUnit.value = _normalizeUnit(sale.unit);

    if (sale.closeDate.isNotEmpty) {
      closeDate.value = DateTime.tryParse(sale.closeDate);
    }
    if (sale.farmName != null) {
      final farm = farms.firstWhereOrNull((f) => f.name == sale.farmName);
      if (farm != null) selectedFarm.value = farm;
    }
    if (sale.buyerName != null) {
      final customer = customers.firstWhereOrNull(
        (c) => c['name'] == sale.buyerName,
      );
      if (customer != null) selectedCustomerId.value = customer['id'];
    }
    if (sale.balanceDue != null) {
      balanceDue.value = sale.balanceDue!;
    }
  }

  // File picker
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

  // Quick Add Customer Type
  void showQuickAddCustomerTypeDialog() {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    var isSubmitting = false;
    String? existingMatch;
    Get.bottomSheet(
      StatefulBuilder(
        builder: (sheetContext, setSheetState) => Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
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
              const Row(
                children: [
                  Icon(
                    Icons.add_circle_outline,
                    color: Color(0xFF3B82F6),
                    size: 22,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Add Customer Type',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Add a new customer type on the fly',
                style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: nameController,
                enabled: !isSubmitting,
                onChanged: (value) => setSheetState(
                  () => existingMatch = findQuickAddName(
                    customerTypes.map((item) => item.name),
                    value,
                  ),
                ),
                decoration: InputDecoration(
                  labelText: 'Type Name *',
                  hintText: 'e.g. Wholesaler, Mandi Trader',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (existingMatch != null) ...[
                const SizedBox(height: 6),
                Text(
                  'Already available: "$existingMatch" — it will be selected',
                  style: const TextStyle(
                    color: Colors.green,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              TextField(
                controller: descController,
                enabled: !isSubmitting,
                decoration: InputDecoration(
                  labelText: 'Description',
                  hintText: 'Optional',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 2,
              ),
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
                        final name = nameController.text.trim().replaceAll(
                          RegExp(r'\s+'),
                          ' ',
                        );
                        if (name.isEmpty) {
                          Get.snackbar('Error', 'Please enter a type name');
                          return;
                        }
                        final existing = customerTypes.firstWhereOrNull(
                          (item) =>
                              normalizeQuickAddName(item.name) ==
                              normalizeQuickAddName(name),
                        );
                        if (existing != null) {
                          selectedCustomerType.value = existing.id;
                          Get.back();
                          Get.snackbar(
                            'Success',
                            'Customer type "${existing.name}" already available. Selected it.',
                          );
                          return;
                        }
                        setSheetState(() => isSubmitting = true);
                        try {
                          final result = await _repository.createCustomerType(
                            name: name,
                            description: descController.text.trim(),
                          );
                          if (result['error'] != null) {
                            throw StateError(result['error'].toString());
                          }
                          final savedName = result['name']?.toString() ?? name;
                          final existing = customerTypes.firstWhereOrNull(
                            (item) =>
                                normalizeQuickAddName(item.name) ==
                                normalizeQuickAddName(savedName),
                          );
                          final id = int.tryParse(
                            result['id']?.toString() ?? '',
                          );
                          final selected =
                              existing ??
                              (id == null || id <= 0
                                  ? null
                                  : CustomerTypeInfo(
                                      id: id,
                                      name: savedName,
                                      description: result['description']
                                          ?.toString(),
                                    ));
                          if (selected == null) {
                            throw StateError(
                              'Customer type was saved, but its ID was invalid.',
                            );
                          }
                          if (!customerTypes.any(
                            (item) => item.id == selected.id,
                          )) {
                            customerTypes.add(selected);
                          }
                          selectedCustomerType.value = selected.id;
                          Get.back();
                          Get.snackbar('Success', 'Customer type added');
                        } catch (e) {
                          Get.snackbar('Error', 'Failed: $e');
                        } finally {
                          if (sheetContext.mounted) {
                            setSheetState(() => isSubmitting = false);
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3B82F6),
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
                              existingMatch == null
                                  ? 'Save'
                                  : 'Select Existing',
                              style: TextStyle(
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

  // Quick Add Customer
  void showQuickAddCustomerDialog() {
    final nameController = TextEditingController();
    final companyController = TextEditingController();
    final mobileController = TextEditingController();
    final Rx<int?> quickCustomerType = Rx<int?>(null);
    var isSubmitting = false;
    Map<String, dynamic>? duplicateCustomer;
    Map<String, dynamic>? findDuplicateCustomer(String name, String phone) {
      final normalizedPhone = normalizeQuickAddPhone(phone);
      if (normalizedPhone.isEmpty) return null;
      return customers.firstWhereOrNull((customer) {
        final customerPhone = normalizeQuickAddPhone(
          customer['contact_number']?.toString() ?? '',
        );
        return customerPhone == normalizedPhone &&
            normalizeQuickAddName(customer['name']?.toString() ?? '') ==
                normalizeQuickAddName(name);
      });
    }

    Get.bottomSheet(
      StatefulBuilder(
        builder: (sheetContext, setSheetState) => Container(
          height: Get.height * 0.7,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SingleChildScrollView(
            child: Column(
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
                const Row(
                  children: [
                    Icon(
                      Icons.person_add_outlined,
                      color: Color(0xFF3B82F6),
                      size: 22,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Quick Add Customer',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Add a new customer on the fly',
                  style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: nameController,
                  enabled: !isSubmitting,
                  onChanged: (value) => setSheetState(
                    () => duplicateCustomer = findDuplicateCustomer(
                      value,
                      mobileController.text,
                    ),
                  ),
                  decoration: InputDecoration(
                    labelText: 'Customer Name *',
                    hintText: 'e.g. Ramesh Kumar',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: companyController,
                  enabled: !isSubmitting,
                  decoration: InputDecoration(
                    labelText: 'Business / Company Name',
                    hintText: 'e.g. RK Agro Traders',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: mobileController,
                  enabled: !isSubmitting,
                  keyboardType: TextInputType.phone,
                  onChanged: (value) => setSheetState(
                    () => duplicateCustomer = findDuplicateCustomer(
                      nameController.text,
                      value,
                    ),
                  ),
                  decoration: InputDecoration(
                    labelText: 'Mobile Number',
                    hintText: 'e.g. 9876543210',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (duplicateCustomer != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Already available: "${duplicateCustomer!['name']}" — it will be selected',
                    style: const TextStyle(
                      color: Colors.green,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Obx(
                  () => SearchableDropdown<int>(
                    value: quickCustomerType.value,
                    hint: const Text(
                      'Select Type (Optional)',
                      style: TextStyle(fontSize: 13),
                    ),
                    decoration: InputDecoration(
                      labelText: 'Customer Type',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                    items: customerTypes
                        .map(
                          (ct) => DropdownMenuItem(
                            value: ct.id,
                            child: Text(
                              ct.name,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        )
                        .toList(),
                    displayItem: (v) =>
                        customerTypes
                            .firstWhereOrNull((ct) => ct.id == v)
                            ?.name ??
                        '',
                    onChanged: isSubmitting
                        ? null
                        : (val) => quickCustomerType.value = val,
                  ),
                ),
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
                          final name = nameController.text.trim().replaceAll(
                            RegExp(r'\s+'),
                            ' ',
                          );
                          if (name.isEmpty) {
                            Get.snackbar(
                              'Error',
                              'Please enter a customer name',
                            );
                            return;
                          }
                          final existing = findDuplicateCustomer(
                            name,
                            mobileController.text,
                          );
                          if (existing != null) {
                            selectedCustomerId.value = int.tryParse(
                              existing['id']?.toString() ?? '',
                            );
                            Get.back();
                            Get.snackbar(
                              'Success',
                              'Customer "${existing['name']}" already available. Selected it.',
                            );
                            return;
                          }
                          setSheetState(() => isSubmitting = true);
                          try {
                            final result = await _repository
                                .createCustomerQuick(
                                  name: name,
                                  companyName: companyController.text
                                      .trim()
                                      .replaceAll(RegExp(r'\s+'), ' '),
                                  contactNumber: mobileController.text.trim(),
                                  customerTypeId: quickCustomerType.value,
                                );
                            final savedName =
                                result['name']?.toString() ?? name;
                            final savedPhone =
                                result['contact_number']?.toString() ??
                                mobileController.text.trim();
                            final savedCustomer = findDuplicateCustomer(
                              savedName,
                              savedPhone,
                            );
                            if (savedCustomer == null) customers.add(result);
                            selectedCustomerId.value = int.tryParse(
                              (savedCustomer ?? result)['id']?.toString() ?? '',
                            );
                            Get.back();
                            Get.snackbar('Success', 'Customer added');
                          } catch (e) {
                            Get.snackbar('Error', 'Failed: $e');
                          } finally {
                            if (sheetContext.mounted) {
                              setSheetState(() => isSubmitting = false);
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3B82F6),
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
                                duplicateCustomer == null
                                    ? 'Save Customer'
                                    : 'Select Existing',
                                style: TextStyle(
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
      ),
      isScrollControlled: true,
    );
  }
}
