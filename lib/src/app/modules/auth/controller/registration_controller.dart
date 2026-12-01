import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../routes/app_routes.dart';
import '../../../service/utils/pop_messages.dart';
import '../../registration/model/dropdown_item.dart';
import 'auth_controller.dart';
import '../repository/auth_repository.dart';
 


class RegistrationController extends GetxController {
  final AuthRepository _authRepository = Get.find();

  final formKey = GlobalKey<FormState>();
  final isSubmitting = false.obs;

  // Stepper: 0 = personal details, 1 = location details
  final currentStep = 0.obs;

  // Personal details
  final farmerNameController = TextEditingController();
  final mobileController = TextEditingController();
  final emailController = TextEditingController();

  // Farmer category
  final selectedGender = ''.obs;
  final farmerType = 'individual'.obs;
  final companyController = TextEditingController();

  // Location
  final states = <AppDropdownItem>[].obs;
  final districts = <AppDropdownItem>[].obs;
  final taluks = <AppDropdownItem>[].obs;
  final selectedState = Rxn<AppDropdownItem>();
  final selectedDistrict = Rxn<AppDropdownItem>();
  final selectedTaluk = Rxn<AppDropdownItem>();
  final isLoadingLocations = false.obs;

  // Address
  final villageController = TextEditingController();
  final pincodeController = TextEditingController();
  final addressController = TextEditingController();

  static const genders = ['Male', 'Female', 'Other'];

  @override
  void onInit() {
    fetchStates();
    super.onInit();
  }

  Future<void> fetchStates() async {
    isLoadingLocations.value = true;
    try {
      final result = await _authRepository.getRegistrationStates();
      states.assignAll(result);
    } catch (e) {
      showError(e.toString());
    } finally {
      isLoadingLocations.value = false;
    }
  }

  Future<void> onStateChanged(AppDropdownItem? state) async {
    selectedState.value = state;
    selectedDistrict.value = null;
    selectedTaluk.value = null;
    districts.clear();
    taluks.clear();
    if (state == null) return;
    isLoadingLocations.value = true;
    try {
      final result = await _authRepository.getRegistrationDistricts(state.id);
      districts.assignAll(result);
    } catch (e) {
      showError(e.toString());
    } finally {
      isLoadingLocations.value = false;
    }
  }

  Future<void> onDistrictChanged(AppDropdownItem? district) async {
    selectedDistrict.value = district;
    selectedTaluk.value = null;
    taluks.clear();
    if (district == null) return;
    isLoadingLocations.value = true;
    try {
      final result = await _authRepository.getRegistrationTaluks(district.id);
      taluks.assignAll(result);
    } catch (e) {
      showError(e.toString());
    } finally {
      isLoadingLocations.value = false;
    }
  }

  void onTalukChanged(AppDropdownItem? taluk) {
    selectedTaluk.value = taluk;
  }


  bool validateStep() => formKey.currentState?.validate() == true;

  void nextStep() {
    if (!validateStep()) return;
    currentStep.value = 1;
  }

  void previousStep() {
    currentStep.value = 0;
  }

  Map<String, String> buildRegistrationDetails() => {
    'name': farmerNameController.text.trim(),
    'mobile': mobileController.text.trim(),
    'gender': selectedGender.value,
    'email': emailController.text.trim(),
    'farmer_type': farmerType.value,
    'company_name': farmerType.value == 'company'
        ? companyController.text.trim()
        : '',
    'state_id': selectedState.value?.id.toString() ?? '',
    'district_id': selectedDistrict.value?.id.toString() ?? '',
    'taluk': selectedTaluk.value?.id.toString() ?? '',
    'village': villageController.text.trim(),
    'pincode': pincodeController.text.trim(),
    'address': addressController.text.trim(),
  };

  Future<void> submitForm() async {
    if (isSubmitting.value || formKey.currentState?.validate() != true) {
      return;
    }
    isSubmitting.value = true;
    try {
      final details = buildRegistrationDetails();
      final mobile = details['mobile']!;
      final message = await _authRepository.sendRegistrationOtp(details);
      final authController = Get.isRegistered<AuthController>()
          ? Get.find<AuthController>()
          : Get.put(AuthController());
      authController.userName.value = details['name']!;
      authController.registrationDetails.assignAll(details);
      authController.beginRegistration(mobile);
      showSuccess(message);
      Get.toNamed(
        Routes.otp,
        arguments: {'registration': true, 'mobile': mobile},
      );
    } catch (e) {
      showError(e.toString());
    } finally {
      isSubmitting.value = false;
    }
  }

  @override
  void onClose() {
    farmerNameController.dispose();
    mobileController.dispose();
    emailController.dispose();
    companyController.dispose();
    villageController.dispose();
    pincodeController.dispose();
    addressController.dispose();
    super.onClose();
  }
}
