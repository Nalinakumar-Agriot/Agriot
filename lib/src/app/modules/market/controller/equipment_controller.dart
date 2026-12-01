import 'package:get/get.dart';
import '../../forming/repository/forming_repository.dart';
import '../model/equipment_model.dart';

class EquipmentController extends GetxController {
  final FormingRepository _repository = FormingRepository();

  final RxList<Equipment> equipmentList = <Equipment>[].obs;
  final RxInt totalCount = 0.obs;
  final RxBool isLoading = true.obs;
  final RxBool isLoadingMore = false.obs;
  final RxString error = ''.obs;
  final RxString searchQuery = ''.obs;
  final RxString selectedHardware = 'All'.obs;

  int? _nextPage;

  @override
  void onInit() {
    super.onInit();
    fetchEquipment();
  }

  bool get hasMore => _nextPage != null;

  Future<void> fetchEquipment() async {
    try {
      isLoading(true);
      error('');
      _nextPage = null;
      final result = await _repository.getEquipment();
      equipmentList.value = result.results;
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
      final result = await _repository.getEquipment(page: _nextPage!);
      equipmentList.addAll(result.results);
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

  List<Equipment> get filteredEquipment {
    List<Equipment> result = equipmentList;
    if (searchQuery.value.isNotEmpty) {
      final q = searchQuery.value.toLowerCase();
      result = result.where((e) => e.equipmentName.toLowerCase().contains(q) ||
            e.ownerName.toLowerCase().contains(q) ||
            e.hardwareClass.toLowerCase().contains(q)).toList();
    }
    if (selectedHardware.value != 'All') {
      result = result
          .where((e) => e.hardwareClass == selectedHardware.value)
          .toList();
    }
    return result;
  }

  List<String> get uniqueHardwareClasses =>
      ['All', ...equipmentList.map((e) => e.hardwareClass).toSet().toList()..sort()];

  void setSearch(String query) => searchQuery.value = query;
}
