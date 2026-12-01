import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../forming/repository/forming_repository.dart';
import '../../registration/model/dropdown_item.dart';
import '../model/vendor_model.dart';
import '../repository/vendor_repository.dart';

class VendorFormController extends GetxController {
  final VendorRepository _repository = VendorRepository();
  final FormingRepository _formingRepository = FormingRepository();

  // Website parity: vendor.html document_type select (value -> label).
  static const Map<String, String> documentTypes = {
    'GST Certificate': 'GST Certificate',
    'ID Proof': 'ID Proof (Aadhaar / PAN)',
    'Trade License': 'Trade License',
    'Business Card': 'Business Card',
    'Agreement': 'Agreement / Contract',
    'Other': 'Other Document',
  };

  final formKey = GlobalKey<FormState>();

  final vendorNameController = TextEditingController();
  final businessNameController = TextEditingController();
  final mobileController = TextEditingController();
  final shopNameController = TextEditingController();
  final pincodeController = TextEditingController();
  final gstController = TextEditingController();
  final addressController = TextEditingController();

  final Rx<AppDropdownItem?> selectedState = Rx<AppDropdownItem?>(null);
  final Rx<AppDropdownItem?> selectedDistrict = Rx<AppDropdownItem?>(null);
  final RxString selectedDocumentType = 'Other'.obs;

  final RxList<AppDropdownItem> stateList = <AppDropdownItem>[].obs;
  final RxList<AppDropdownItem> districtList = <AppDropdownItem>[].obs;

  final RxBool isSubmitting = false.obs;
  final RxBool isLoadingData = true.obs;
  final RxBool isEditMode = false.obs;
  final RxString pickedFilePath = ''.obs;
  final RxString existingDocumentName = ''.obs;
  final RxString existingDocumentUrl = ''.obs;

  Vendor? _existingVendor;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Vendor) {
      _existingVendor = args;
      isEditMode.value = true;
      _populateFields(args);
    }
    _loadStates();
  }

  @override
  void onClose() {
    vendorNameController.dispose();
    businessNameController.dispose();
    mobileController.dispose();
    shopNameController.dispose();
    pincodeController.dispose();
    gstController.dispose();
    addressController.dispose();
    super.onClose();
  }

  void _populateFields(Vendor vendor) {
    vendorNameController.text = vendor.vendorName;
    businessNameController.text = vendor.businessName;
    mobileController.text = vendor.mobileNumber;
    shopNameController.text = vendor.shopName;
    pincodeController.text = vendor.pincode;
    gstController.text = vendor.gstNumber;
    addressController.text = vendor.address;
    // Website parity: document type prefilled from the uploaded document's
    // category; defaults to "Other" when there is no document.
    if (documentTypes.containsKey(vendor.documentType)) {
      selectedDocumentType.value = vendor.documentType;
    } else {
      selectedDocumentType.value = 'Other';
    }
    existingDocumentName.value = _fileName(vendor.documentFile);
    existingDocumentUrl.value = vendor.documentFile ?? '';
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
      if (_existingVendor != null) {
        _findAndSetState();
      }
    } catch (_) {
    } finally {
      isLoadingData(false);
    }
  }

  void _findAndSetState() {
    if (_existingVendor == null) return;
    for (final s in stateList) {
      if (s.name == _existingVendor!.state) {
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
      if (_existingVendor != null) {
        final stored = _existingVendor!.district;
        for (final d in districtList) {
          if (d.name == stored) {
            selectedDistrict.value = d;
            break;
          }
        }
        // Website parity: vendor.html always posts the stored district value
        // (literal selected option), so never lose it on unmatched names.
        if (selectedDistrict.value == null && stored.isNotEmpty) {
          final item = AppDropdownItem(id: 0, name: stored);
          districtList.add(item);
          selectedDistrict.value = item;
        }
      }
    } catch (_) {}
  }

  void onDistrictChanged(AppDropdownItem? district) {
    selectedDistrict.value = district;
  }

  Future<void> submitForm() async {
    if (!formKey.currentState!.validate()) return;
    try {
      isSubmitting(true);
      final vendor = Vendor(
        id: _existingVendor?.id ?? 0,
        vendorName: vendorNameController.text.trim(),
        businessName: businessNameController.text.trim(),
        mobileNumber: mobileController.text.trim(),
        shopName: shopNameController.text.trim(),
        state: selectedState.value?.name ?? '',
        district: selectedDistrict.value?.name ?? '',
        pincode: pincodeController.text.trim(),
        gstNumber: gstController.text.trim(),
        documentType: selectedDocumentType.value,
        address: addressController.text.trim(),
        createdAt: _existingVendor?.createdAt ?? '',
        farmer: _existingVendor?.farmer ?? 0,
      );

      final filePath = pickedFilePath.value.isNotEmpty ? pickedFilePath.value : null;

      if (isEditMode.value) {
        await _repository.updateVendor(_existingVendor!.id, vendor, filePath: filePath);
        Get.back();
        Get.snackbar('Success', 'Vendor updated successfully',
            snackPosition: SnackPosition.BOTTOM);
      } else {
        await _repository.createVendor(vendor, filePath: filePath);
        Get.back();
        Get.snackbar('Success', 'Vendor created successfully',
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
