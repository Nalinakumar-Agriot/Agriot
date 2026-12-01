import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:argiot/src/app/modules/forming/bindings/forming_binding.dart';
import 'package:argiot/src/app/modules/forming/repository/forming_repository.dart';
import 'package:argiot/src/app/modules/profile/controller/profile_controller.dart';
import 'package:argiot/src/app/modules/profile/repository/profile_repository.dart';
import 'package:argiot/src/app/modules/profile/model/profile_model.dart';
import 'package:argiot/src/app/modules/registration/model/dropdown_item.dart';
import 'package:argiot/src/app/modules/registration/view/screen/landpicker.dart';
import 'package:argiot/src/app/service/utils/pop_messages.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../../service/utils/utils.dart';

class ProfileEditController extends GetxController {
  final ProfileRepository _profileRepository = Get.find();

  // Personal Information
  final nameController = TextEditingController();
  final fatherNameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final educationController = TextEditingController();
  final dobController = TextEditingController();
  final RxString farmerType = 'individual'.obs;
  final RxString gender = ''.obs;

  // Company Information
  final companyNameController = TextEditingController();
  final companyMobileController = TextEditingController();

  // Identity Numbers
  final aadhaarController = TextEditingController();
  final panController = TextEditingController();
  final pmKisanController = TextEditingController();
  final msmeController = TextEditingController();

  // Location
  final talukController = TextEditingController();
  final villageController = TextEditingController();
  final pincodeController = TextEditingController();
  final RxString stateName = ''.obs;
  final RxString districtName = ''.obs;
  final RxDouble latitude = 0.0.obs;
  final RxDouble longitude = 0.0.obs;

  // Legacy fields for API compatibility
  final companyController = TextEditingController();
  final taxNoController = TextEditingController();
  final doorNoController = TextEditingController();
  final descriptionController = TextEditingController();
  final locationController = TextEditingController();

  // Dropdown lists (loaded from API)
  final statesList = <AppDropdownItem>[].obs;
  final districtsList = <AppDropdownItem>[].obs;
  final Rxn<AppDropdownItem> selectedState = Rxn<AppDropdownItem>();
  final Rxn<AppDropdownItem> selectedDistrict = Rxn<AppDropdownItem>();

  // Form key
  final formKey = GlobalKey<FormState>();

  // Loading states
  final RxBool isLoading = false.obs;
  final RxBool isSubmitting = false.obs;

  // Image handling
  final RxString imagePath = ''.obs;
  final RxString base64Image = ''.obs;

  // MSME Certificate handling
  final RxString msmeCertificateName = ''.obs;
  final RxString msmeCertificateBase64 = ''.obs;
  final RxString msmeCertificateUrl = ''.obs;

  // Disposables
  final List<StreamSubscription> _subscriptions = [];

  @override
  void onInit() {
    super.onInit();
    _loadInitialData();
  }

  @override
  void onClose() {
    _clearControllers();
    _cancelSubscriptions();
    super.onClose();
  }

  void _cancelSubscriptions() {
    for (var sub in _subscriptions) {
      sub.cancel();
    }
    _subscriptions.clear();
  }

  void _clearControllers() {
    nameController.dispose();
    fatherNameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    educationController.dispose();
    dobController.dispose();
    companyNameController.dispose();
    companyMobileController.dispose();
    aadhaarController.dispose();
    panController.dispose();
    pmKisanController.dispose();
    msmeController.dispose();
    talukController.dispose();
    villageController.dispose();
    pincodeController.dispose();
    companyController.dispose();
    taxNoController.dispose();
    doorNoController.dispose();
    descriptionController.dispose();
    locationController.dispose();
  }

  Future<void> _loadInitialData() async {
    try {
      isLoading(true);
      await _loadStates();
      await _loadProfileData();
    } catch (e) {
      showError('Failed to load initial data');
    } finally {
      isLoading(false);
    }
  }

  Future<void> _loadStates() async {
    try {
      final formingRepo = Get.find<FormingRepository>();
      final states = await formingRepo.getStates();
      statesList.assignAll(states);
    } catch (e) {
      // silent — keep empty
    }
  }

  Future<void> _loadDistricts(int stateId) async {
    try {
      final formingRepo = Get.find<FormingRepository>();
      final districts = await formingRepo.getDistricts(stateId);
      districtsList.assignAll(districts);
    } catch (e) {
      // silent — keep empty
    }
  }

  void onStateChanged(AppDropdownItem? state) {
    selectedState.value = state;
    stateName.value = state?.name ?? '';
    districtName.value = '';
    selectedDistrict.value = null;
    districtsList.clear();
    if (state != null && state.id > 0) {
      _loadDistricts(state.id);
    }
  }

  void onDistrictChanged(AppDropdownItem? district) {
    selectedDistrict.value = district;
    districtName.value = district?.name ?? '';
  }

  Future<void> _loadProfileData() async {
    final profile = await _profileRepository.getProfile();
    _populateForm(profile);
  }

  void _populateForm(ProfileModel profile) {
    nameController.text = profile.name;
    fatherNameController.text = profile.fatherName;
    phoneController.text = profile.mobileNumber;
    emailController.text = profile.email;
    educationController.text = profile.educationalQualification;
    gender.value = const ['Male', 'Female', 'Other'].contains(profile.gender)
        ? profile.gender
        : 'Male';
    farmerType.value = profile.farmerType == 'company'
        ? 'company'
        : 'individual';
    companyNameController.text = profile.companyName;
    companyMobileController.text = profile.companyMobileNumber;
    dobController.text = _displayDate(profile.dateOfBirth);
    aadhaarController.text = profile.aadhaarNumber;
    panController.text = profile.panNumber;
    pmKisanController.text = profile.pmkisanId;
    msmeController.text = profile.msmeNumber;
    talukController.text = profile.taluka;
    villageController.text = profile.village;
    pincodeController.text = profile.pincode;

    if (profile.profile.isNotEmpty) {
      imagePath.value = resolveMediaUrl(profile.profile);
    }
    if (profile.msmeCertificate.isNotEmpty) {
      msmeCertificateName.value = profile.msmeCertificate.split('/').last;
      msmeCertificateUrl.value = resolveMediaUrl(profile.msmeCertificate);
    } else {
      msmeCertificateName.value = '';
      msmeCertificateUrl.value = '';
    }

    stateName.value = profile.stateName;
    districtName.value = profile.districtName;

    // Match state from loaded list
    if (profile.stateName.isNotEmpty && statesList.isNotEmpty) {
      final matchedState = statesList.firstWhereOrNull(
        (s) => s.name.toLowerCase() == profile.stateName.toLowerCase(),
      );
      if (matchedState != null) {
        selectedState.value = matchedState;
        // Load districts for this state
        _loadDistricts(matchedState.id).then((_) {
          // Match district after districts load
          if (profile.districtName.isNotEmpty && districtsList.isNotEmpty) {
            final matchedDistrict = districtsList.firstWhereOrNull(
              (d) => d.name.toLowerCase() == profile.districtName.toLowerCase(),
            );
            if (matchedDistrict != null) {
              selectedDistrict.value = matchedDistrict;
            } else {
              // District not in list — add it so dropdown doesn't crash
              districtsList.add(
                AppDropdownItem(id: 0, name: profile.districtName),
              );
            }
          }
        });
      } else {
        // State not in list — add it so dropdown doesn't crash
        statesList.add(AppDropdownItem(id: 0, name: profile.stateName));
        selectedState.value = statesList.last;
      }
    }
  }

  Future<void> pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: Get.context!,
      initialDate: DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      dobController.text =
          '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
    }
  }

  /// 'yyyy-MM-dd' (API) -> 'dd/MM/yyyy' (display)
  String _displayDate(String apiDate) {
    final parts = apiDate.split('-');
    if (parts.length == 3) {
      return '${parts[2]}/${parts[1]}/${parts[0]}';
    }
    return apiDate;
  }

  /// 'dd/MM/yyyy' (display) -> 'yyyy-MM-dd' (API)
  String _apiDate(String displayDate) {
    final parts = displayDate.split('/');
    if (parts.length == 3) {
      return '${parts[2]}-${parts[1]}-${parts[0]}';
    }
    return displayDate;
  }

  /// Open the MSME certificate in the in-app document preview.
  /// Shows the newly picked (unsaved) file first, otherwise the saved one.
  void viewMsmeCertificate() {
    final pickedBase64 = msmeCertificateBase64.value;
    if (pickedBase64.isNotEmpty) {
      _viewPickedCertificate(pickedBase64);
      return;
    }
    final url = msmeCertificateUrl.value;
    if (url.isEmpty) return;

    openDocument(url);
  }

  Future<void> _viewPickedCertificate(String pickedBase64) async {
    try {
      final ext = extensionFromUrl(msmeCertificateName.value);
      final bytes = base64Decode(pickedBase64);
      final dir = await getTemporaryDirectory();
      final file = File(
        '${dir.path}/msme_preview_${DateTime.now().millisecondsSinceEpoch}$ext',
      );
      await file.writeAsBytes(bytes);

      openDocument(file.path);
    } catch (e) {
      showError('Could not open the selected file');
    }
  }

  Future<void> pickLocation() async {
    try {
      final location = await Get.to(
        const LocationPickerView(),
        binding: LocationViewerBinding(),
        arguments: {"latitude": latitude.value, "longitude": longitude.value},
      );
      if (location != null) {
        latitude.value = location['latitude'];
        longitude.value = location['longitude'];
        locationController.text = '${latitude.value}, ${longitude.value}';
        Map addressFromLatLng = await getAddressFromLatLng(
          latitude: location['latitude'],
          longitude: location['longitude'],
        );
        doorNoController.text = addressFromLatLng['address'] ?? '';
        pincodeController.text = addressFromLatLng['pincode'] ?? '';
      }
    } catch (e) {
      showError('Failed to pick location');
    }
  }

  Future<void> pickImage() async {
    try {
      final source = await Get.bottomSheet<ImageSource>(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () => Get.back(result: ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo),
              title: const Text('Gallery'),
              onTap: () => Get.back(result: ImageSource.gallery),
            ),
            const SizedBox(height: 20),
          ],
        ),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      );

      if (source != null) {
        final pickedFile = await ImagePicker().pickImage(source: source);
        if (pickedFile != null) {
          final bytes = await pickedFile.readAsBytes();
          if (bytes.length > 10 * 1024 * 1024) {
            showError('Image must be 10MB or smaller');
            return;
          }
          imagePath(pickedFile.path);
          base64Image(base64Encode(bytes));
        }
      }
    } catch (e) {
      showError('Failed to pick image');
    }
  }

  Future<void> pickMsmeCertificate() async {
    try {
      final source = await Get.bottomSheet<String>(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 20),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Upload MSME Certificate',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A1A2E),
                ),
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Color(0xFF00855D)),
              title: const Text('Camera'),
              onTap: () => Get.back(result: 'camera'),
            ),
            ListTile(
              leading: const Icon(Icons.photo, color: Color(0xFF00855D)),
              title: const Text('Gallery'),
              onTap: () => Get.back(result: 'gallery'),
            ),
            ListTile(
              leading: const Icon(Icons.attach_file, color: Color(0xFF00855D)),
              title: const Text('File (PDF / JPG / PNG)'),
              onTap: () => Get.back(result: 'file'),
            ),
            const SizedBox(height: 20),
          ],
        ),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      );

      if (source == 'camera' || source == 'gallery') {
        await _pickCertificateImage(
          source == 'camera' ? ImageSource.camera : ImageSource.gallery,
        );
      } else if (source == 'file') {
        await _pickCertificateFile();
      }
    } catch (e) {
      showError('Failed to pick certificate');
    }
  }

  Future<void> _pickCertificateImage(ImageSource source) async {
    try {
      final pickedFile = await ImagePicker().pickImage(source: source);
      if (pickedFile == null) return;
      final bytes = await pickedFile.readAsBytes();
      if (bytes.length > 10 * 1024 * 1024) {
        showError('File must be 10MB or smaller');
        return;
      }
      var name = pickedFile.name;
      if (!name.contains('.')) name = '$name.jpg';
      msmeCertificateName.value = name;
      msmeCertificateBase64.value = base64Encode(bytes);
    } catch (e) {
      showError('Failed to pick image');
    }
  }

  Future<void> _pickCertificateFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
        withData: true,
      );
      if (result != null && result.files.isNotEmpty) {
        final picked = result.files.first;
        Uint8List? bytes = picked.bytes;
        if (bytes == null && picked.path != null && picked.path!.isNotEmpty) {
          bytes = await File(picked.path!).readAsBytes();
        }
        if (bytes == null) {
          showError('Could not read the selected file');
          return;
        }
        if (bytes.length > 10 * 1024 * 1024) {
          showError('File must be 10MB or smaller');
          return;
        }
        msmeCertificateName.value = picked.name;
        msmeCertificateBase64.value = base64Encode(bytes);
      }
    } catch (e) {
      showError('Failed to pick certificate');
    }
  }

  Future<void> submitForm() async {
    if (!formKey.currentState!.validate()) {
      showWarning('fill_in_all_required_fields');
      return;
    }
    try {
      isSubmitting(true);

      final response = await _profileRepository.updateProfile(
        {
          "name": nameController.text.trim(),
          "email": emailController.text.trim(),
          "father_name": fatherNameController.text.trim(),
          "mobile_number": phoneController.text.trim(),
          "gender": gender.value,
          if (dobController.text.trim().isNotEmpty)
            "date_of_birth": _apiDate(dobController.text.trim()),
          "educational_qualification": educationController.text.trim(),
          "farmer_type": farmerType.value,
          "company_name": companyNameController.text.trim(),
          "company_mobile_number": companyMobileController.text.trim(),
          "aadhaar_number": aadhaarController.text.trim(),
          "pan_number": panController.text.trim().toUpperCase(),
          "pmkisan_id": pmKisanController.text.trim(),
          "msme_number": msmeController.text.trim(),
          "state": stateName.value,
          "district": districtName.value,
          "taluka": talukController.text.trim(),
          "village": villageController.text.trim(),
          "pincode": pincodeController.text.trim(),
        },
        imageBase64: base64Image.value.isEmpty ? null : base64Image.value,
        imageFileName: imagePath.value,
        certificateBase64: msmeCertificateBase64.value.isEmpty
            ? null
            : msmeCertificateBase64.value,
        certificateFileName: msmeCertificateName.value,
      );

      if (response) {
        final details = Get.put(ProfileController());
        details.fetchProfile();
        Get.back();
        showSuccess('Profile updated successfully');
      }
    } catch (e) {
      showError(e.toString());
    } finally {
      isSubmitting(false);
    }
  }
}
