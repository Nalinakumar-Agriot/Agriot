class DailyPriceHistory {
  final int id;
  final int depot;
  final int cropIndex;
  final double price;
  final String date;

  DailyPriceHistory({
    required this.id,
    required this.depot,
    required this.cropIndex,
    required this.price,
    required this.date,
  });

  factory DailyPriceHistory.fromJson(Map<String, dynamic> json) =>
      DailyPriceHistory(
        id: json['id'] ?? 0,
        depot: json['depot'] ?? 0,
        cropIndex: json['crop_index'] ?? 0,
        price: double.tryParse(json['price']?.toString() ?? '0') ?? 0,
        date: json['date'] ?? '',
      );
}

class DailyPriceHistoryListResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<DailyPriceHistory> results;

  DailyPriceHistoryListResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  bool get hasMore => next != null;

  factory DailyPriceHistoryListResponse.fromJson(Map<String, dynamic> json) =>
      DailyPriceHistoryListResponse(
        count: json['count'] ?? 0,
        next: json['next'],
        previous: json['previous'],
        results: (json['results'] as List<dynamic>?)
                ?.map((x) => DailyPriceHistory.fromJson(x))
                .toList() ?? [],
      );
}
