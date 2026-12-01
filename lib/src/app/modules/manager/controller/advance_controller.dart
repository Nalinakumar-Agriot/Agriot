import 'package:get/get.dart';
import '../model/advance_model.dart';
import '../model/staff_model.dart';
import '../repository/advance_repository.dart';
import '../repository/staff_repository.dart';

class AdvanceController extends GetxController {
  final AdvanceRepository _repository = AdvanceRepository();
  final StaffRepository _staffRepository = StaffRepository();

  final advances = <AdvanceRecord>[].obs;
  final staffList = <StaffModel>[].obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  // Pagination
  final currentPage = 1.obs;
  final pageSize = 20.obs;
  final totalCount = 0.obs;
  final hasNextPage = false.obs;
  final hasPreviousPage = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchAdvances();
    fetchStaff();
  }

  Future<void> fetchStaff() async {
    try {
      final response = await _staffRepository.getStaff(pageSize: 100);
      staffList.value = response.results;
    } catch (e) {
      Get.snackbar(
        'Unable to load employees',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> fetchAdvances({int? page}) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final targetPage = page ?? currentPage.value;
      final response = await _repository.getAdvances(
        page: targetPage,
        pageSize: pageSize.value,
      );

      advances.value = response.results;
      totalCount.value = response.count;
      hasNextPage.value = response.next != null;
      hasPreviousPage.value = response.previous != null;
      currentPage.value = targetPage;
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadNextPage() async {
    if (hasNextPage.value && !isLoading.value) {
      await fetchAdvances(page: currentPage.value + 1);
    }
  }

  Future<void> loadPreviousPage() async {
    if (hasPreviousPage.value && !isLoading.value) {
      await fetchAdvances(page: currentPage.value - 1);
    }
  }

  Future<void> refreshAdvances() async {
    await fetchAdvances(page: 1);
  }

  Future<void> createAdvance({
    required int staff,
    required String amount,
    required String paymentMethod,
    required DateTime date,
    String description = '',
    String? documentFilePath,
  }) async {
    try {
      await _repository.createAdvance(
        staff: staff,
        amount: amount,
        paymentMethod: paymentMethod,
        date: date,
        description: description,
        documentFilePath: documentFilePath,
      );
      await fetchAdvances(page: 1);
    } catch (e) {
      rethrow;
    }
  }

  Future<AdvanceRecord> updateAdvance({
    required int advanceId,
    required String amount,
    required String paymentMethod,
    required DateTime date,
    required String description,
    String? documentFilePath,
    bool clearDocument = false,
  }) async {
    final updatedAdvance = await _repository.updateAdvance(
      advanceId: advanceId,
      amount: amount,
      paymentMethod: paymentMethod,
      date: date,
      description: description,
      documentFilePath: documentFilePath,
      clearDocument: clearDocument,
    );

    final index = advances.indexWhere((advance) => advance.id == advanceId);
    if (index >= 0) {
      advances[index] = updatedAdvance;
      advances.sort((first, second) {
        final dateOrder = second.date.compareTo(first.date);
        return dateOrder != 0 ? dateOrder : second.id.compareTo(first.id);
      });
    } else {
      await fetchAdvances(page: currentPage.value);
    }
    return updatedAdvance;
  }
}
