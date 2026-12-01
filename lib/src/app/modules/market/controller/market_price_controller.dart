import 'package:get/get.dart';
import '../../forming/repository/forming_repository.dart';
import '../model/market_index_model.dart';
import '../model/daily_price_history_model.dart';
import '../model/depot_model.dart';

class MarketPriceController extends GetxController {
  final FormingRepository _repository = FormingRepository();

  final RxList<MarketPriceIndex> marketPrices = <MarketPriceIndex>[].obs;
  final RxBool isLoading = true.obs;
  final RxString error = ''.obs;

  // Selected crop for detail view
  final Rx<MarketPriceIndex?> selectedCrop = Rx<MarketPriceIndex?>(null);

  // Price history for selected crop
  final RxList<DailyPriceHistory> priceHistory = <DailyPriceHistory>[].obs;
  final RxBool isLoadingHistory = false.obs;

  // Stats
  final RxDouble highestPrice = 0.0.obs;
  final RxDouble lowestPrice = 0.0.obs;
  final RxDouble averagePrice = 0.0.obs;

  // Filter
  final RxString searchQuery = ''.obs;

  // Price analysis filters (website parity: market + from/to dates + Go)
  final RxList<Depot> depots = <Depot>[].obs;
  final RxnInt selectedDepotId = RxnInt();
  final RxString fromDate = ''.obs;
  final RxString toDate = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchMarketPrices();
    loadDepots();
  }

  Future<void> fetchMarketPrices() async {
    try {
      isLoading(true);
      error('');
      final result = await _repository.getMarketPrices();
      marketPrices.value = result.results;
    } catch (e) {
      error(e.toString());
    } finally {
      isLoading(false);
    }
  }

  Future<void> loadDepots() async {
    try {
      final result = await _repository.getDepots(pageSize: 100);
      depots.value = result.results;
    } catch (_) {
      // Depots optional for filtering; keep empty list.
    }
  }

  List<MarketPriceIndex> get filteredPrices {
    if (searchQuery.value.isEmpty) return marketPrices;
    final q = searchQuery.value.toLowerCase();
    return marketPrices.where((p) => p.cropName.toLowerCase().contains(q)).toList();
  }

  Future<void> selectCrop(MarketPriceIndex crop) async {
    selectedCrop.value = crop;
    await fetchPriceHistory(crop.id);
  }

  void clearSelection() {
    selectedCrop.value = null;
    priceHistory.clear();
    resetStats();
    resetAnalysisFilters();
  }

  void resetStats() {
    highestPrice.value = 0.0;
    lowestPrice.value = 0.0;
    averagePrice.value = 0.0;
  }

  void resetAnalysisFilters() {
    selectedDepotId.value = null;
    fromDate.value = '';
    toDate.value = '';
  }

  Future<void> applyPriceFilters() async {
    final crop = selectedCrop.value;
    if (crop == null) return;
    await fetchPriceHistory(crop.id);
  }

  Future<void> fetchPriceHistory(int cropId) async {
    try {
      isLoadingHistory(true);
      resetStats();
      final result = await _repository.getDailyPriceHistory(
        cropId: cropId,
        depotId: selectedDepotId.value,
        fromDate: fromDate.value.isEmpty ? null : fromDate.value,
        toDate: toDate.value.isEmpty ? null : toDate.value,
        pageSize: 30,
      );
      priceHistory.value = result.results;

      if (result.results.isNotEmpty) {
        final prices = result.results.map((h) => h.price).toList();
        highestPrice.value = prices.reduce((a, b) => a > b ? a : b);
        lowestPrice.value = prices.reduce((a, b) => a < b ? a : b);
        averagePrice.value =
            prices.fold(0.0, (s, p) => s + p) / prices.length;
      }
    } catch (_) {
      priceHistory.clear();
      resetStats();
    } finally {
      isLoadingHistory(false);
    }
  }
}
