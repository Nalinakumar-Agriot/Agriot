import 'package:get/get.dart';
import '../../forming/repository/forming_repository.dart';
import '../model/labour_model.dart';

class LabourController extends GetxController {
  final FormingRepository _repository = FormingRepository();

  final RxList<Labour> workers = <Labour>[].obs;
  final RxInt totalCount = 0.obs;
  final RxBool isLoading = true.obs;
  final RxBool isLoadingMore = false.obs;
  final RxString error = ''.obs;
  final RxString searchQuery = ''.obs;
  final RxString selectedStatus = 'All'.obs;
  final RxString selectedClass = 'All'.obs;

  int? _nextPage;

  @override
  void onInit() {
    super.onInit();
    fetchWorkers();
  }

  bool get hasMore => _nextPage != null;

  Future<void> fetchWorkers() async {
    try {
      isLoading(true);
      error('');
      _nextPage = null;
      final result = await _repository.getLabours();
      workers.value = result.results;
      totalCount.value = result.count;
      _nextPage = _extractPage(result.next);
    } catch (e) {
      error(e.toString());
    } finally {
      isLoading(false);
    }
  }

  Future<void> loadMore() async {
    if (isLoadingMore.value || !hasMore) return;
    isLoadingMore(true);
    try {
      final result = await _repository.getLabours(page: _nextPage!);
      workers.addAll(result.results);
      totalCount.value = result.count;
      _nextPage = _extractPage(result.next);
    } catch (_) {
    } finally {
      isLoadingMore(false);
    }
  }

  int? _extractPage(String? url) {
    if (url == null) return null;
    final uri = Uri.parse(url);
    return int.tryParse(uri.queryParameters['page'] ?? '');
  }

  /// Create worker — website parity (create_worker view action):
  /// workforce_class mirrors designation when designation is set.
  Future<bool> addLabour(Map<String, dynamic> data) async {
    try {
      final payload = Map<String, dynamic>.from(data);
      final designation = (payload['designation'] ?? '').toString().trim();
      payload['workforce_class'] =
          designation.isNotEmpty ? designation : (payload['workforce_class'] ?? '');
      final worker = await _repository.createLabour(payload);
      workers.insert(0, worker);
      totalCount.value += 1;
      Get.back();
      Get.snackbar(
        'Worker Added',
        '${worker.name} registered successfully',
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to add worker: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  Future<bool> updateLabour(int id, Map<String, dynamic> data) async {
    try {
      final payload = Map<String, dynamic>.from(data);
      final designation = (payload['designation'] ?? '').toString().trim();
      payload['workforce_class'] =
          designation.isNotEmpty ? designation : (payload['workforce_class'] ?? '');
      final worker = await _repository.updateLabour(id, payload);
      final index = workers.indexWhere((w) => w.id == id);
      if (index != -1) workers[index] = worker;
      Get.back();
      Get.snackbar(
        'Worker Updated',
        '${worker.name} profile updated',
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update worker: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  Future<bool> deleteLabour(int id) async {
    try {
      await _repository.deleteLabour(id);
      final index = workers.indexWhere((w) => w.id == id);
      if (index != -1) {
        final name = workers[index].name;
        workers.removeAt(index);
        totalCount.value = (totalCount.value - 1).clamp(0, 1 << 31);
        Get.snackbar(
          'Worker Removed',
          '$name removed',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
      return true;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to delete worker: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  /// Inline status change (website parity: worker status update action).
  Future<bool> setStatus(Labour worker, String status) async {
    if (worker.status == status) return true;
    try {
      final updated = await _repository.updateLabour(worker.id, {'status': status});
      final index = workers.indexWhere((w) => w.id == worker.id);
      if (index != -1) workers[index] = updated;
      return true;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update status: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  List<Labour> get filteredWorkers {
    List<Labour> result = workers;
    if (searchQuery.value.isNotEmpty) {
      final q = searchQuery.value.toLowerCase();
      result = result.where((w) => w.name.toLowerCase().contains(q) ||
            w.specialtySkill.toLowerCase().contains(q) ||
            w.designation.toLowerCase().contains(q)).toList();
    }
    if (selectedStatus.value != 'All') {
      result = result.where((w) => w.status == selectedStatus.value).toList();
    }
    if (selectedClass.value != 'All') {
      result = result
          .where((w) => w.workforceClass == selectedClass.value)
          .toList();
    }
    return result;
  }

  List<String> get uniqueStatuses =>
      ['All', ...workers.map((w) => w.status).toSet().toList()..sort()];

  List<String> get uniqueClasses =>
      ['All', ...workers.map((w) => w.designation.isNotEmpty ? w.designation : w.workforceClass).toSet().toList()..sort()];

  void setSearch(String query) => searchQuery.value = query;
}
