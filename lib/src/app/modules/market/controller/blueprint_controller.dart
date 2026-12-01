import 'package:get/get.dart';
import '../../forming/repository/forming_repository.dart';
import '../model/blueprint_model.dart';

class BlueprintController extends GetxController {
  final FormingRepository _repository = FormingRepository();

  final RxList<Blueprint> blueprints = <Blueprint>[].obs;
  final RxInt totalCount = 0.obs;
  final RxBool isLoading = true.obs;
  final RxBool isLoadingMore = false.obs;
  final RxString error = ''.obs;
  final RxInt selectedIndex = 0.obs;

  // Sub-tabs (website parity: Crop Blueprints & Scheduler | Smart Farming Guide)
  final RxInt subTab = 0.obs;
  // Blueprint search + stage priority filter (website parity: scheduler tab controls)
  final RxString searchQuery = ''.obs;
  final RxString selectedPriority = 'All'.obs;

  int? _nextPage;

  @override
  void onInit() {
    super.onInit();
    fetchBlueprints();
  }

  bool get hasMore => _nextPage != null;

  Blueprint get selectedBlueprint => blueprints.isNotEmpty
      ? blueprints[selectedIndex.value.clamp(0, blueprints.length - 1)]
      : Blueprint(id: 0);

  Future<void> fetchBlueprints() async {
    try {
      isLoading(true);
      error('');
      _nextPage = null;
      final result = await _repository.getBlueprints();
      blueprints.value = result.results;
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
      final result = await _repository.getBlueprints(page: _nextPage!);
      blueprints.addAll(result.results);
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

  void selectCrop(int index) => selectedIndex.value = index;

  /// Select blueprint by identity — keeps index correct under client-side search.
  void selectBlueprint(Blueprint bp) {
    final index = blueprints.indexWhere((b) => b.id == bp.id);
    if (index != -1) selectedIndex.value = index;
  }

  /// Client-side crop search over blueprint list (website parity: search box).
  List<Blueprint> get filteredBlueprints {
    if (searchQuery.value.isEmpty) return blueprints;
    final q = searchQuery.value.toLowerCase();
    return blueprints
        .where((b) => b.cropName.toLowerCase().contains(q))
        .toList();
  }

  /// Stage list of selected blueprint filtered by priority
  /// (website parity: priority dropdown on the scheduler tab).
  List<Stage> get filteredStages {
    final stages = selectedBlueprint.stages;
    if (selectedPriority.value == 'All') return stages;
    return stages
        .where((s) =>
            s.priorityLevel.toLowerCase() ==
            selectedPriority.value.toLowerCase())
        .toList();
  }
}
