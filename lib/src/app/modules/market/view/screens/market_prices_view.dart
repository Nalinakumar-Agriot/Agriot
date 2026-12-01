import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/app_colors.dart';
import '../../../../widgets/searchable_dropdown.dart';
import '../../controller/market_price_controller.dart';
import '../../model/market_index_model.dart';
import '../../model/daily_price_history_model.dart';
import '../../../../widgets/custom_app_bar.dart';

class MarketPricesView extends GetView<MarketPriceController> {
  const MarketPricesView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: const CustomAppBar(
      titleText: 'Market Prices',
      showBackButton: true,
    ),
    body: Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      if (controller.error.isNotEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                controller.error.value,
                style: const TextStyle(color: Color(0xFFEF4444)),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => controller.fetchMarketPrices(),
                child: const Text('Retry'),
              ),
            ],
          ),
        );
      }
      if (controller.selectedCrop.value != null) {
        return _buildCropDetailView();
      }
      return _buildListView();
    }),
  );

  Widget _buildListView() => SafeArea(
    child: Column(
      children: [
        _buildSearchBar(),
        const SizedBox(height: 8),
        Expanded(
          child: controller.filteredPrices.isEmpty
              ? const Center(
                  child: Text(
                    'No market prices found.',
                    style: TextStyle(color: Color(0xFF6B7280), fontSize: 14),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  itemCount: controller.filteredPrices.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) =>
                      _buildCropCard(controller.filteredPrices[i]),
                ),
        ),
      ],
    ),
  );

  Widget _buildSearchBar() => Container(
    margin: const EdgeInsets.fromLTRB(16, 5, 16, 0),
    child: TextField(
      onChanged: (val) => controller.searchQuery.value = val,
      style: const TextStyle(fontSize: 13, color: Color(0xFF1F2937)),
      decoration: InputDecoration(
        hintText: 'Search crop...',
        hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
        prefixIcon: const Icon(
          Icons.search,
          color: Color(0xFF9CA3AF),
          size: 20,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 10,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    ),
  );

  Widget _buildCropCard(MarketPriceIndex crop) {
    final isUp = crop.trendDirection == 'up';
    final trendColor = isUp ? const Color(0xFF16A34A) : const Color(0xFFEF4444);
    final trendIcon = isUp ? Icons.trending_up : Icons.trending_down;

    return GestureDetector(
      onTap: () => controller.selectCrop(crop),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.eco, size: 22, color: AppColors.primary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    crop.cropName,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Per ${crop.unit}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '₹${crop.basePrice.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(trendIcon, size: 14, color: trendColor),
                    const SizedBox(width: 2),
                    Text(
                      '${crop.trendPercentage.toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: trendColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, size: 18, color: Color(0xFFD1D5DB)),
          ],
        ),
      ),
    );
  }

  Widget _buildCropDetailView() {
    final crop = controller.selectedCrop.value!;
    return SafeArea(
      child: Column(
        children: [
          _buildDetailHeader(crop),
          Expanded(child: _buildDetailContent(crop)),
        ],
      ),
    );
  }

  Widget _buildDetailHeader(MarketPriceIndex crop) {
    final isUp = crop.trendDirection == 'up';
    final trendColor = isUp ? const Color(0xFF16A34A) : const Color(0xFFEF4444);
    final trendIcon = isUp ? Icons.trending_up : Icons.trending_down;

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  crop.cropName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111827),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: trendColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(trendIcon, size: 16, color: trendColor),
                    const SizedBox(width: 4),
                    Text(
                      '${crop.trendPercentage.toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: trendColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _buildStatBox(
                'Current',
                '₹${crop.basePrice.toStringAsFixed(2)}',
                AppColors.primary,
              ),
              const SizedBox(width: 6),
              _buildStatBox(
                'Highest',
                '₹${controller.highestPrice.value.toStringAsFixed(2)}',
                const Color(0xFF16A34A),
              ),
              const SizedBox(width: 6),
              _buildStatBox(
                'Lowest',
                '₹${controller.lowestPrice.value.toStringAsFixed(2)}',
                const Color(0xFFEF4444),
              ),
              const SizedBox(width: 6),
              _buildStatBox(
                'Average',
                '₹${controller.averagePrice.value.toStringAsFixed(2)}',
                const Color(0xFF4338CA),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildAnalysisFilters(),
        ],
      ),
    );
  }

  /// Website parity: Price Analysis controls (market select + from/to dates + Go).
  Widget _buildAnalysisFilters() => Obx(() {
    final selectedId = controller.selectedDepotId.value;
    final depots = controller.depots;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              flex: 3,
              child: SearchableDropdown<int>(
                value: depots.any((d) => d.id == selectedId)
                    ? selectedId
                    : null,
                displayItem: (v) => v == -1
                    ? 'All Markets'
                    : (depots.firstWhereOrNull((d) => d.id == v)?.name ??
                          v.toString()),
                hint: const Text(
                  'Market',
                  style: TextStyle(fontSize: 11, color: Color(0xFF9CA3AF)),
                ),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.5,
                    ),
                  ),
                ),
                items: [
                  const DropdownMenuItem<int>(
                    value: -1,
                    child: Text('All Markets'),
                  ),
                  ...depots.map(
                    (d) => DropdownMenuItem<int>(
                      value: d.id,
                      child: Text(d.name, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ],
                onChanged: (v) {
                  controller.selectedDepotId.value = (v == null || v == -1)
                      ? null
                      : v;
                },
              ),
            ),
            const SizedBox(width: 4),
            InkWell(
              onTap: () {
                controller.resetAnalysisFilters();
                controller.applyPriceFilters();
              },
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
                child: const Icon(
                  Icons.refresh,
                  size: 14,
                  color: Color(0xFF6B7280),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: Get.context!,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) {
                    controller.fromDate.value = picked
                        .toIso8601String()
                        .substring(0, 10);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 12,
                        color: Color(0xFF6B7280),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          controller.fromDate.value.isEmpty
                              ? 'From'
                              : controller.fromDate.value,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF374151),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              flex: 3,
              child: InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: Get.context!,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) {
                    controller.toDate.value = picked
                        .toIso8601String()
                        .substring(0, 10);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 12,
                        color: Color(0xFF6B7280),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          controller.toDate.value.isEmpty
                              ? 'To'
                              : controller.toDate.value,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF374151),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            InkWell(
              onTap: () => controller.applyPriceFilters(),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Go',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  });

  Widget _buildStatBox(String label, String value, Color color) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _buildDetailContent(MarketPriceIndex crop) => Obx(() {
    if (controller.isLoadingHistory.value) {
      return const Center(child: CircularProgressIndicator());
    }
    final history = controller.priceHistory;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'DAILY PRICE HISTORY',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF6B7280),
                  letterSpacing: 0.5,
                ),
              ),
              Text(
                '${history.length} entries',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: history.isEmpty
              ? const Center(
                  child: Text(
                    'No price history available',
                    style: TextStyle(color: Color(0xFF9CA3AF)),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: history.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1, color: Color(0xFFF3F4F6)),
                  itemBuilder: (_, i) => _buildHistoryRow(history[i], i),
                ),
        ),
      ],
    );
  });

  Widget _buildHistoryRow(DailyPriceHistory entry, int index) => Container(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Row(
      children: [
        Expanded(
          flex: 3,
          child: Text(
            entry.date,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF374151),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(
            '₹${entry.price.toStringAsFixed(2)}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
          ),
        ),
        Expanded(flex: 2, child: _buildChangeBadge(entry.price, index)),
      ],
    ),
  );

  Widget _buildChangeBadge(double price, int index) {
    final history = controller.priceHistory;
    if (index < history.length - 1) {
      final prev = history[index + 1].price;
      final change = price - prev;
      final isPos = change >= 0;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: isPos ? const Color(0xFFDCFCE7) : const Color(0xFFFEE2E2),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          '${isPos ? '+' : ''}${change.toStringAsFixed(2)}',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: isPos ? const Color(0xFF16A34A) : const Color(0xFFEF4444),
          ),
        ),
      );
    }
    return const Text(
      '—',
      textAlign: TextAlign.center,
      style: TextStyle(color: Color(0xFF9CA3AF)),
    );
  }
}
