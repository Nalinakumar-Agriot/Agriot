class MarketPriceIndex {
  final int id;
  final String cropName;
  final double basePrice;
  final String unit;
  final double trendPercentage;
  final String trendDirection;

  MarketPriceIndex({
    required this.id,
    required this.cropName,
    required this.basePrice,
    this.unit = 'Ton',
    this.trendPercentage = 0,
    this.trendDirection = 'up',
  });

  factory MarketPriceIndex.fromJson(Map<String, dynamic> json) =>
      MarketPriceIndex(
        id: json['id'] ?? 0,
        cropName: json['crop_name'] ?? '',
        basePrice: double.tryParse(json['base_price']?.toString() ?? '0') ?? 0,
        unit: json['unit'] ?? 'Ton',
        trendPercentage:
            double.tryParse(json['trend_percentage']?.toString() ?? '0') ?? 0,
        trendDirection: json['trend_direction'] ?? 'up',
      );
}

class MarketPriceIndexListResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<MarketPriceIndex> results;

  MarketPriceIndexListResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  bool get hasMore => next != null;

  factory MarketPriceIndexListResponse.fromJson(Map<String, dynamic> json) =>
      MarketPriceIndexListResponse(
        count: json['count'] ?? 0,
        next: json['next'],
        previous: json['previous'],
        results: (json['results'] as List<dynamic>?)
                ?.map((x) => MarketPriceIndex.fromJson(x))
                .toList() ?? [],
      );
}
