import 'dart:ui';

import 'package:get/get.dart';

import '../repository/forming_repository.dart';
import '../model/land.dart';

class AddActivityController extends GetxController {
  final isLoading = false.obs;
  final isSubmitting = false.obs;
  final farms = <Land>[].obs;
  final users = <Map<String, dynamic>>[].obs;

  late final FormingRepository _repository;

  @override
  void onInit() {
    super.onInit();
    _repository = FormingRepository();
    loadFarms();
    loadUsers();
  }

  Future<void> loadFarms() async {
    isLoading(true);
    try {
      final response = await _repository.getActiveFarms();
      farms.assignAll(response.results);
    } catch (_) {
      farms.value = [];
    } finally {
      isLoading(false);
    }
  }

  Future<void> loadUsers() async {
    try {
      users.value = await _repository.getUsers();
    } catch (_) {
      users.value = [];
    }
  }

  List<String> get farmNames => farms.map((f) => f.name).toList();

  List<String> get userNames =>
      users.map((u) => u['name']?.toString() ?? '').toList();

  int? getFarmId(String name) {
    final farm = farms.firstWhereOrNull((f) => f.name == name);
    return farm?.id;
  }

  Future<bool> submitActivity({
    required int farmId,
    required String activityType,
    required String assetName,
    required String quantityMetric,
    required String operatorName,
    String? notes,
  }) async {
    isSubmitting(true);
    try {
      await _repository.createActivity(
        farmId: farmId,
        activityType: activityType,
        assetName: assetName,
        quantityMetric: quantityMetric,
        operatorName: operatorName,
        notes: notes,
      );
      return true;
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString().replaceFirst('Exception: ', ''),
        backgroundColor: const Color(0xFFE53935),
        colorText: const Color(0xFFFFFFFF),
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isSubmitting(false);
    }
  }
}
