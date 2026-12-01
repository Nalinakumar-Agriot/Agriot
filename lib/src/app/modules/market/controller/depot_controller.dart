import 'package:get/get.dart';
import '../../forming/repository/forming_repository.dart';
import '../model/depot_model.dart';

class DepotController extends GetxController {
  final FormingRepository _repository = FormingRepository();

  final RxList<Depot> depots = <Depot>[].obs;
  final RxInt totalCount = 0.obs;
  final RxBool isLoading = true.obs;
  final RxBool isLoadingMore = false.obs;
  final RxString error = ''.obs;
  final RxString searchQuery = ''.obs;
  final RxString selectedCrop = 'All'.obs;
  final RxString selectedDemand = 'All'.obs;

  int? _nextPage;

  @override
  void onInit() {
    super.onInit();
    fetchDepots();
  }

  bool get hasMore => _nextPage != null;

  Future<void> fetchDepots() async {
    try {
      isLoading(true);
      error('');
      _nextPage = null;
      final result = await _repository.getDepots();
      depots.value = result.results;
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
      final result = await _repository.getDepots(page: _nextPage!);
      depots.addAll(result.results);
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

  List<Depot> get filteredDepots {
    List<Depot> result = depots;
    if (searchQuery.value.isNotEmpty) {
      final q = searchQuery.value.toLowerCase();
      result = result.where((d) {
        final cropMatch = d.availableCrops.any((c) => c.toLowerCase().contains(q));
        return d.name.toLowerCase().contains(q) ||
            d.location.toLowerCase().contains(q) ||
            d.contactPerson.toLowerCase().contains(q) ||
            cropMatch;
      }).toList();
    }
    if (selectedDemand.value != 'All') {
      result = result
          .where((d) => d.demandLevel == selectedDemand.value)
          .toList();
    }
    if (selectedCrop.value != 'All') {
      result = result
          .where((d) => d.availableCrops.contains(selectedCrop.value))
          .toList();
    }
    return result;
  }

  List<String> get uniqueDemands =>
      ['All', ...depots.map((d) => d.demandLevel).toSet().toList()..sort()];

  List<String> get uniqueCrops {
    final crops = <String>{};
    for (final d in depots) {
      crops.addAll(d.availableCrops);
    }
    final sorted = crops.toList()..sort();
    return ['All', ...sorted];
  }
}
