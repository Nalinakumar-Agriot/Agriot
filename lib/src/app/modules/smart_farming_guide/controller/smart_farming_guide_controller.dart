import 'package:get/get.dart';
import '../../forming/repository/forming_repository.dart';
import '../model/guideline_model.dart';

class SmartFarmingGuideController extends GetxController {
  final FormingRepository _repository = FormingRepository();

  final RxList<GuidelineCategory> categories = <GuidelineCategory>[].obs;
  final RxList<Guideline> guidelines = <Guideline>[].obs;
  final RxBool isLoadingCategories = true.obs;
  final RxBool isLoadingGuidelines = true.obs;
  final RxBool isLoadingMore = false.obs;
  final RxInt selectedCategoryId = 0.obs;
  final RxString selectedCategoryName = 'All'.obs;
  final RxString searchQuery = ''.obs;

  int? _nextPage;

  @override
  void onInit() {
    super.onInit();
    fetchCategories();
    fetchGuidelines(reset: true);
  }

  Future<void> fetchCategories() async {
    try {
      isLoadingCategories(true);
      final result = await _repository.getGuidelineCategories();
      categories.value = result.results;
    } catch (_) {
      categories.value = [];
    } finally {
      isLoadingCategories(false);
    }
  }

  Future<void> fetchGuidelines({bool reset = true}) async {
    try {
      if (reset) isLoadingGuidelines.value = true;
      _nextPage = null;
      final result = await _repository.getGuidelines(
        categoryId: selectedCategoryId.value > 0
            ? selectedCategoryId.value
            : null,
      );
      guidelines.value = result.results;
      _nextPage = _getNextPage(result.next);
    } catch (_) {
      if (reset) guidelines.value = [];
    } finally {
      if (reset) isLoadingGuidelines.value = false;
    }
  }

  Future<void> loadMore() async {
    if (isLoadingMore.value || _nextPage == null) return;
    isLoadingMore(true);
    try {
      final result = await _repository.getGuidelines(
        categoryId: selectedCategoryId.value > 0
            ? selectedCategoryId.value
            : null,
        page: _nextPage!,
      );
      guidelines.addAll(result.results);
      _nextPage = _getNextPage(result.next);
    } catch (_) {
    } finally {
      isLoadingMore(false);
    }
  }

  int? _getNextPage(String? url) {
    if (url == null) return null;
    final uri = Uri.parse(url);
    return int.tryParse(uri.queryParameters['page'] ?? '');
  }

  void selectCategory(int id, String name) {
    selectedCategoryId.value = id;
    selectedCategoryName.value = name;
    fetchGuidelines();
  }

  bool get hasMore => _nextPage != null;

  /// Client-side guideline search (website parity: guidelines search box).
  List<Guideline> get filteredGuidelines {
    if (searchQuery.value.isEmpty) return guidelines;
    final q = searchQuery.value.toLowerCase();
    return guidelines
        .where((g) =>
            g.title.toLowerCase().contains(q) ||
            g.detailedContent.toLowerCase().contains(q))
        .toList();
  }

  List<String> get categoryDropdownItems => [
    'All',
    ...categories.map((c) => c.name),
  ];
}
