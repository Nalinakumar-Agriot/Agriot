import 'package:argiot/src/app/modules/dashboad/model/dashboard_data.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../home/controller/bottombar_controller.dart';
import '../repository/dashboard_repository.dart';

class DashboardController extends GetxController {
  final BottomBarContoller bottomBarContoller = Get.find();
  final DashboardRepository _repository = Get.find();
  final GetStorage _storage = GetStorage();

  final Rx<DashboardData?> dashboardData = Rx<DashboardData?>(null);
  final RxString timeline = 'This Week'.obs;
  final RxMap<String, bool> visibleSections = <String, bool>{}.obs;

  /// Per-section loading state: each backend group renders as soon as it lands.
  final RxMap<String, bool> loadingGroups = <String, bool>{}.obs;
  final RxMap<String, bool> loadedGroups = <String, bool>{}.obs;
  final Map<String, dynamic> _mergedSections = <String, dynamic>{};

  /// Backend groups (one API call each, fetched in parallel).
  static const List<String> groups = [
    'overview',
    'analytics',
    'operations',
    'market',
  ];

  /// Which backend group feeds each visible dashboard section.
  static const Map<String, String> sectionGroup = {
    'hero': 'overview',
    'kpi_cards': 'overview',
    'secondary_kpi_cards': 'overview',
    'weather': 'overview',
    'sales_analytics': 'analytics',
    'expense_analytics': 'analytics',
    'task_analytics': 'analytics',
    'market_prices': 'market',
    'inventory_machinery': 'operations',
    'workforce': 'operations',
    'financials': 'operations',
  };

  static const Map<String, String> sectionLabels = {
    'hero': 'Business Overview',
    'kpi_cards': 'Farm & Crop Summary',
    'secondary_kpi_cards': 'Additional Summary Cards',
    'weather': 'Weather Forecast & Analytics',
    'sales_analytics': 'Sales Analytics',
    'expense_analytics': 'Expense Analytics',
    'task_analytics': 'Task Analytics',
    'market_prices': 'Nearby Market Prices',
    'inventory_machinery': 'Inventory & Machinery',
    'workforce': 'Workforce Snapshot',
    'financials': 'Financials',
  };

  static const String _visibilityStorageKey = 'dashboard_visible_sections';

  @override
  void onInit() {
    _loadSectionVisibility();
    loadInitialData();
    super.onInit();
  }

  void _loadSectionVisibility() {
    final visibility = {
      for (final section in sectionLabels.keys) section: true,
    };
    final stored = _storage.read<dynamic>(_visibilityStorageKey);

    if (stored is Map) {
      for (final section in sectionLabels.keys) {
        final value = stored[section];
        if (value is bool) {
          visibility[section] = value;
        }
      }
    }

    visibleSections.assignAll(visibility);
  }

  bool isSectionVisible(String section) => visibleSections[section] ?? true;

  Future<void> setSectionVisibility(String section, bool isVisible) async {
    visibleSections[section] = isVisible;
    await _storage.write(
      _visibilityStorageKey,
      Map<String, bool>.from(visibleSections),
    );
  }

  DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  ({DateTime start, DateTime end}) get timelineRange {
    final today = _today;
    switch (timeline.value) {
      case 'This Month':
        return (start: DateTime(today.year, today.month, 1), end: today);
      case 'This Year':
        return (start: DateTime(today.year, 1, 1), end: today);
      case 'This Week':
      default:
        final monday = today.subtract(Duration(days: today.weekday - 1));
        return (start: monday, end: today);
    }
  }

  Future<void> setTimeline(String value) async {
    if (timeline.value == value) return;
    timeline.value = value;
    _mergedSections.clear();
    loadingGroups.clear();
    loadedGroups.clear();
    dashboardData.value = null;
    await loadInitialData();
  }

  bool isGroupLoading(String group) => loadingGroups[group] ?? false;

  bool isGroupLoaded(String group) => loadedGroups[group] ?? false;

  /// Fetch every group in parallel; each lands independently so sections
  /// can render progressively instead of waiting for one slow endpoint.
  Future<void> loadInitialData() =>
      Future.wait(groups.map(_fetchGroup)).then((_) {});

  Future<void> _fetchGroup(String group) async {
    loadingGroups[group] = true;
    try {
      final sectionJson = await _fetchGroupJson(group);
      _mergedSections.addAll(sectionJson);
    } catch (e) {
      // Keep prior data; the section resolves with defaults instead of a spinner.
    }
    dashboardData.value = DashboardData.fromJson(_mergedSections);
    loadingGroups.remove(group);
    loadedGroups[group] = true;
  }

  Future<Map<String, dynamic>> _fetchGroupJson(String group) {
    final range = timelineRange;
    switch (group) {
      case 'overview':
        return _repository.getOverview(
          startDate: range.start,
          endDate: range.end,
        );
      case 'analytics':
        return _repository.getAnalytics(
          startDate: range.start,
          endDate: range.end,
        );
      case 'operations':
        return _repository.getOperations(
          startDate: range.start,
          endDate: range.end,
        );
      case 'market':
        return _repository.getMarket(
          startDate: range.start,
          endDate: range.end,
        );
    }
    return Future.value(<String, dynamic>{});
  }

  /// Pull-to-refresh: reuses every group already shown (no skeleton flash).
  Future<void> refreshData() => loadInitialData();
}
