class FarmActivity {
  final int id;
  final String activityType;
  final String assetName;
  final String quantityMetric;
  final String operatorName;
  final String? notes;
  final String createdAt;
  final int farm;

  FarmActivity({
    required this.id,
    required this.activityType,
    required this.assetName,
    required this.quantityMetric,
    required this.operatorName,
    this.notes,
    required this.createdAt,
    required this.farm,
  });

  factory FarmActivity.fromJson(Map<String, dynamic> json) => FarmActivity(
    id: json['id'],
    activityType: json['activity_type'] ?? '',
    assetName: json['asset_name'] ?? '',
    quantityMetric: json['quantity_metric'] ?? '',
    operatorName: json['operator_name'] ?? '',
    notes: json['notes'],
    createdAt: json['created_at'] ?? '',
    farm: json['farm'] ?? 0,
  );
}

class FarmActivityListResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<FarmActivity> results;

  FarmActivityListResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  bool get hasMore => next != null;

  factory FarmActivityListResponse.fromJson(Map<String, dynamic> json) =>
      FarmActivityListResponse(
        count: json['count'] ?? 0,
        next: json['next'],
        previous: json['previous'],
        results: (json['results'] as List<dynamic>?)
                ?.map((x) => FarmActivity.fromJson(x))
                .toList() ??
            [],
      );
}
