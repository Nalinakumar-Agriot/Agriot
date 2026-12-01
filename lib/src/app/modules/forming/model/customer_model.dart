class Customer {
  final int id;
  final String name;
  final String companyName;
  final String contactNumber;

  Customer({
    required this.id,
    required this.name,
    required this.companyName,
    required this.contactNumber,
  });

  factory Customer.fromJson(Map<String, dynamic> json) => Customer(
    id: json['id'],
    name: json['name'] ?? '',
    companyName: json['company_name'] ?? '',
    contactNumber: json['contact_number'] ?? '',
  );
}

class CustomerListResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<Customer> results;

  CustomerListResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  factory CustomerListResponse.fromJson(Map<String, dynamic> json) =>
      CustomerListResponse(
        count: json['count'] ?? 0,
        next: json['next'],
        previous: json['previous'],
        results: (json['results'] as List<dynamic>?)
                ?.map((x) => Customer.fromJson(x))
                .toList() ??
            [],
      );

  bool get hasMore => next != null;
}
