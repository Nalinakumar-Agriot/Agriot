class Consumption {
  final int id;
  final String activityType;
  final String assetName;
  final String quantityMetric;
  final String operatorName;
  final String? notes;
  final String amount;
  final String createdAt;
  final int farm;

  Consumption({
    required this.id,
    required this.activityType,
    required this.assetName,
    required this.quantityMetric,
    required this.operatorName,
    this.notes,
    required this.amount,
    required this.createdAt,
    required this.farm,
  });

  double get amountValue => double.tryParse(amount) ?? 0;

  factory Consumption.fromJson(Map<String, dynamic> json) => Consumption(
    id: json['id'],
    activityType: json['activity_type'] ?? '',
    assetName: json['asset_name'] ?? '',
    quantityMetric: json['quantity_metric'] ?? '',
    operatorName: json['operator_name'] ?? '',
    notes: json['notes'],
    amount: json['amount'] ?? '0.00',
    createdAt: json['created_at'] ?? '',
    farm: json['farm'] ?? 0,
  );
}

class ConsumptionListResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<Consumption> results;

  ConsumptionListResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  bool get hasMore => next != null;

  factory ConsumptionListResponse.fromJson(Map<String, dynamic> json) =>
      ConsumptionListResponse(
        count: json['count'] ?? 0,
        next: json['next'],
        previous: json['previous'],
        results: (json['results'] as List<dynamic>?)
                ?.map((x) => Consumption.fromJson(x))
                .toList() ??
            [],
      );
}
