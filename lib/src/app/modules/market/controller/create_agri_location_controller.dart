import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/quick_add_utils.dart';
import '../../forming/repository/forming_repository.dart';

class CreateAgriLocationController extends GetxController {
  final FormingRepository _repository = FormingRepository();

  static const List<String> classFallbacks = [
    'Agri Office',
    'Fishery Office',
    'Fertilizer Shop',
    'Organic Shop',
    'Soil Testing Lab',
    'Cold Storage',
    'Warehouse',
    'Seed Processing Center',
  ];

  // Form state (skill rule: dispose every controller in onClose)
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final contactPersonController = TextEditingController();
  final designationController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final websiteController = TextEditingController();
  final addressController = TextEditingController();
  final notesController = TextEditingController();

  final RxString serviceClass = ''.obs;
  final RxBool isSaving = false.obs;
  final RxList<Map<String, dynamic>> serviceClasses =
      <Map<String, dynamic>>[].obs;

  List<String> get classOptions {
    final names = serviceClasses.map((c) => c['name'].toString()).toList();
    if (names.isEmpty) return classFallbacks;
    if (serviceClass.value.isNotEmpty && !names.contains(serviceClass.value)) {
      names.insert(0, serviceClass.value);
    }
    return names;
  }

  @override
  void onInit() {
    fetchServiceClasses();
    super.onInit();
  }

  @override
  void onClose() {
    nameController.dispose();
    contactPersonController.dispose();
    designationController.dispose();
    phoneController.dispose();
    emailController.dispose();
    websiteController.dispose();
    addressController.dispose();
    notesController.dispose();
    super.onClose();
  }

  Future<void> fetchServiceClasses() async {
    try {
      final result = await _repository.getServiceClasses();
      serviceClasses.assignAll(result);
    } catch (_) {
      // Form falls back to the static class list.
    }
  }

  Future<String> quickAddServiceClass(String name) async {
    final normalizedName = name.trim().replaceAll(RegExp(r'\s+'), ' ');
    final existing = findQuickAddName(classOptions, normalizedName);
    if (existing != null) return existing;

    final data = await _repository.quickAddServiceClass(normalizedName);
    final savedName = data['name']?.toString();
    if (savedName == null || savedName.isEmpty) {
      throw StateError(
        data['error']?.toString() ?? 'Failed to add location type',
      );
    }
    final canonical = findQuickAddName(classOptions, savedName) ?? savedName;
    if (findQuickAddName(
          serviceClasses.map((item) => item['name']?.toString() ?? ''),
          canonical,
        ) ==
        null) {
      serviceClasses.add({'id': data['id'], 'name': canonical});
    }
    return canonical;
  }

  /// Create location — website parity (create_nearby_location view action).
  /// Pops the screen with the created location as the route result.
  Future<void> save() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    isSaving(true);
    try {
      // Website parity: form 'phone' maps to contact_number.
      final location = await _repository.createLocation({
        'name': nameController.text.trim(),
        'service_class': serviceClass.value,
        'contact_person': contactPersonController.text.trim(),
        'designation': designationController.text.trim(),
        'contact_number': phoneController.text.trim(),
        'email': emailController.text.trim(),
        'website': websiteController.text.trim(),
        'address': addressController.text.trim(),
        'notes': notesController.text.trim(),
      });
      Get.back(result: location);
      Get.snackbar(
        'Location Registered',
        '${location.name} added successfully',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to add location: ${e.toString().replaceFirst('Exception: ', '')}',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSaving(false);
    }
  }
}
