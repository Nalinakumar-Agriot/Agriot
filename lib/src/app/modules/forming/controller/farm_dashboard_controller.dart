import 'package:get/get.dart';

import '../repository/forming_repository.dart';

class FarmDashboardController extends GetxController {
  final FormingRepository _repository = Get.find();
  final isLoading = true.obs;
  final error = ''.obs;
  final dashboard = Rxn<Map<String, dynamic>>();

  @override
  void onInit() {
    super.onInit();
    final farmId = Get.arguments as int;
    loadDashboard(farmId);
  }

  Future<void> loadDashboard(int farmId) async {
    try {
      isLoading(true);
      error('');
      final result = await _repository.getFarmDashboard(farmId);
      dashboard.value = result;
    } catch (e) {
      error(e.toString());
    } finally {
      isLoading(false);
    }
  }
}
