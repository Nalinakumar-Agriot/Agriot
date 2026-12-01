import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../forming/repository/forming_repository.dart';
import '../../registration/model/dropdown_item.dart';
import '../model/trade_customer_model.dart';
import '../repository/trade_sales_ledger_repository.dart';

class CustomerFormController extends GetxController {
  final TradeSalesLedgerRepository _repository = TradeSalesLedgerRepository();
  final FormingRepository _formingRepository = FormingRepository();

  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final companyController = TextEditingController();
  final contactController = TextEditingController();
  final emailController = TextEditingController();
  final pincodeController = TextEditingController();
  final gstController = TextEditingController();
  final addressController = TextEditingController();

  final Rx<AppDropdownItem?> selectedState = Rx<AppDropdownItem?>(null);
  final Rx<AppDropdownItem?> selectedDistrict = Rx<AppDropdownItem?>(null);

  // Website parity: same options/values as customer.html document_type select
  // (values are what gets stored as Document.category).
  static const List<Map<String, String>> documentTypes = [
    {'value': 'GST Certificate', 'label': 'GST Certificate'},
    {'value': 'ID Proof', 'label': 'ID Proof (Aadhaar / PAN)'},
    {'value': 'Trade License', 'label': 'Trade License'},
    {'value': 'Business Card', 'label': 'Business Card'},
    {'value': 'Agreement', 'label': 'Agreement / Contract'},
    {'value': 'Other', 'label': 'Other Document'},
  ];

  final RxString selectedDocumentType = 'Other'.obs;
  final RxString existingDocumentName = ''.obs;
  final RxString existingDocumentUrl = ''.obs;

  final RxList<AppDropdownItem> stateList = <AppDropdownItem>[].obs;
  final RxList<AppDropdownItem> districtList = <AppDropdownItem>[].obs;

  final RxBool isSubmitting = false.obs;
  final RxBool isLoadingData = true.obs;
  final RxBool isEditMode = false.obs;
  final RxString pickedFilePath = ''.obs;

  TradeCustomer? _existingCustomer;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is TradeCustomer) {
      _existingCustomer = args;
      isEditMode.value = true;
      _populateFields(args);
    }
    _loadStates();
  }

  @override
  void onClose() {
    nameController.dispose();
    companyController.dispose();
    contactController.dispose();
    emailController.dispose();
    pincodeController.dispose();
    gstController.dispose();
    addressController.dispose();
    super.onClose();
  }

  void _populateFields(TradeCustomer customer) {
    nameController.text = customer.name;
    companyController.text = customer.companyName;
    contactController.text = customer.contactNumber;
    emailController.text = customer.email ?? '';
    pincodeController.text = customer.pincode;
    gstController.text = customer.gstNumber;
    // Website parity: pipe-format address (state|district|pincode) is never
    // shown in the free-text address textarea (customer.html edit form).
    if (!customer.address.contains('|')) {
      addressController.text = customer.address;
    }
    // Website parity: document type prefilled from the uploaded document's
    // category; defaults to "Other" when there is no document.
    if (documentTypes.any((d) => d['value'] == customer.documentType)) {
      selectedDocumentType.value = customer.documentType;
    } else {
      selectedDocumentType.value = 'Other';
    }
    existingDocumentName.value = _fileName(customer.documentFile);
    existingDocumentUrl.value = customer.documentFile ?? '';
  }

  static String _fileName(String? path) {
    if (path == null || path.isEmpty) return '';
    final parts = path.split(RegExp(r'[/\\]'));
    return parts.isNotEmpty ? parts.last : path;
  }

  Future<void> _loadStates() async {
    try {
      isLoadingData(true);
      final result = await _formingRepository.getStates();
      stateList.assignAll(result);
      if (_existingCustomer != null) {
        _findAndSetState();
      }
    } catch (_) {
    } finally {
      isLoadingData(false);
    }
  }

  void _findAndSetState() {
    if (_existingCustomer == null) return;
    final stored = _existingCustomer!.state;
    for (final s in stateList) {
      // API stores the state ID (website add_customer writes State.id);
      // legacy rows may hold the name instead.
      if (s.id.toString() == stored || s.name == stored) {
        selectedState.value = s;
        _loadDistricts(s.id);
        break;
      }
    }
  }

  Future<void> onStateChanged(AppDropdownItem? state) async {
    selectedState.value = state;
    selectedDistrict.value = null;
    districtList.clear();
    if (state != null) {
      await _loadDistricts(state.id);
    }
  }

  Future<void> _loadDistricts(int stateId) async {
    try {
      final result = await _formingRepository.getDistricts(stateId);
      districtList.assignAll(result);
      if (_existingCustomer != null) {
        final stored = _existingCustomer!.district;
        for (final d in districtList) {
          if (d.id.toString() == stored || d.name == stored) {
            selectedDistrict.value = d;
            break;
          }
        }
      }
    } catch (_) {}
  }

  void onDistrictChanged(AppDropdownItem? district) {
    selectedDistrict.value = district;
  }

  Future<int?> _uploadDocument(String customerName) async {
    final path = pickedFilePath.value;
    if (path.isEmpty) return null;
    final title =
        'Customer Document - ${customerName.length > 50 ? customerName.substring(0, 50) : customerName}';
    final type = selectedDocumentType.value;
    return _repository.uploadCustomerDocument(
      filePath: path,
      title: title,
      category: type,
      description: "Uploaded document ($type) for customer '$customerName'.",
    );
  }

  Future<void> submitForm() async {
    if (!formKey.currentState!.validate()) return;
    try {
      isSubmitting(true);
      final name = nameController.text.trim();
      final int? uploadedDocumentId = await _uploadDocument(name);

      final customer = TradeCustomer(
        id: _existingCustomer?.id ?? 0,
        name: name,
        companyName: companyController.text.trim(),
        contactNumber: contactController.text.trim(),
        email: emailController.text.trim().isEmpty ? null : emailController.text.trim(),
        // Website parity: add_customer posts State.id / City.id, not names.
        state: selectedState.value?.id.toString() ?? '',
        district: selectedDistrict.value?.id.toString() ?? '',
        pincode: pincodeController.text.trim(),
        gstNumber: gstController.text.trim(),
        documentType: selectedDocumentType.value,
        address: addressController.text.trim(),
        status: _existingCustomer?.status ?? 'Active',
        market: _existingCustomer?.market ?? '',
        outstanding: _existingCustomer?.outstanding ?? 0,
        documentId: uploadedDocumentId ?? _existingCustomer?.documentId,
      );

      if (isEditMode.value) {
        await _repository.updateCustomer(_existingCustomer!.id, customer);
        Get.back();
        Get.snackbar('Success', 'Customer updated successfully',
            snackPosition: SnackPosition.BOTTOM);
      } else {
        await _repository.createCustomer(customer);
        Get.back();
        Get.snackbar('Success', 'Customer created successfully',
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('Error', e.toString().replaceFirst('Exception: ', ''),
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isSubmitting(false);
    }
  }
}
