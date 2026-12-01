import 'package:argiot/src/app/modules/subscription/model/package.dart';

class PackageListResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<Package> results;

  PackageListResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  factory PackageListResponse.fromJson(dynamic json) {
    if (json is List) {
      return PackageListResponse(
        count: json.length,
        results: json
            .map((item) => Package.fromJson(item as Map<String, dynamic>))
            .toList(),
      );
    }
    final map = json as Map<String, dynamic>;
    return PackageListResponse(
      count: map['count'] ?? 0,
      next: map['next'],
      previous: map['previous'],
      results: (map['results'] as List)
          .map((package) => Package.fromJson(package))
          .toList(),
    );
  }
}
