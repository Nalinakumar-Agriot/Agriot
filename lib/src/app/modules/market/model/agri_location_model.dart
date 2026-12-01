class AgriLocation {
  final int id;
  final String name;
  final String serviceClass;
  final String contactPerson;
  final String designation;
  final String email;
  final String website;
  final String notes;
  final String serviceRating;
  final String address;
  final String distanceKm;
  final String contactNumber;
  final String createdAt;

  AgriLocation({
    required this.id,
    required this.name,
    this.serviceClass = '',
    this.contactPerson = '',
    this.designation = '',
    this.email = '',
    this.website = '',
    this.notes = '',
    this.serviceRating = '',
    this.address = '',
    this.distanceKm = '',
    this.contactNumber = '',
    this.createdAt = '',
  });

  double get ratingValue => double.tryParse(serviceRating) ?? 0;

  factory AgriLocation.fromJson(Map<String, dynamic> json) => AgriLocation(
    id: json['id'],
    name: json['name'] ?? '',
    serviceClass: json['service_class'] ?? '',
    contactPerson: json['contact_person'] ?? '',
    designation: json['designation'] ?? '',
    email: json['email'] ?? '',
    website: json['website'] ?? '',
    notes: json['notes'] ?? '',
    serviceRating: json['service_rating'] ?? '',
    address: json['address'] ?? '',
    distanceKm: json['distance_km'] ?? '',
    contactNumber: json['contact_number'] ?? '',
    createdAt: json['created_at'] ?? '',
  );
}

class AgriLocationListResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<AgriLocation> results;

  AgriLocationListResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  bool get hasMore => next != null;

  factory AgriLocationListResponse.fromJson(Map<String, dynamic> json) =>
      AgriLocationListResponse(
        count: json['count'] ?? 0,
        next: json['next'],
        previous: json['previous'],
        results: (json['results'] as List<dynamic>?)
                ?.map((x) => AgriLocation.fromJson(x))
                .toList() ??
            [],
      );
}
