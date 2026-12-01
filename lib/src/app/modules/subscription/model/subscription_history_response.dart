import 'package:argiot/src/app/modules/subscription/model/subscription_model.dart';

class SubscriptionHistoryResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<SubscriptionModel> results;

  SubscriptionHistoryResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  factory SubscriptionHistoryResponse.fromJson(dynamic json) {
    if (json is List) {
      return SubscriptionHistoryResponse(
        count: json.length,
        results: json
            .map((item) => SubscriptionModel.fromJson(item as Map<String, dynamic>))
            .toList(),
      );
    }
    final map = json as Map<String, dynamic>;
    return SubscriptionHistoryResponse(
      count: map['count'] ?? 0,
      next: map['next'],
      previous: map['previous'],
      results: (map['results'] as List)
          .map((item) => SubscriptionModel.fromJson(item))
          .toList(),
    );
  }
}
