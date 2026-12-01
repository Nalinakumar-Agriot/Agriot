class Labour {
  final int id;
  final String name;
  final String designation;
  final String workforceClass;
  final String specialtySkill;
  final String wageRate;
  final String wageUnit;
  final String contactPhone;
  final String rating;
  final String status;
  final String state;
  final String city;
  final String address;
  final String notes;
  final String createdAt;

  Labour({
    required this.id,
    required this.name,
    this.designation = '',
    this.workforceClass = '',
    this.specialtySkill = '',
    this.wageRate = '',
    this.wageUnit = '',
    this.contactPhone = '',
    this.rating = '',
    this.status = '',
    this.state = '',
    this.city = '',
    this.address = '',
    this.notes = '',
    this.createdAt = '',
  });

  double get ratingValue => double.tryParse(rating) ?? 0;
  double get wageValue => double.tryParse(wageRate) ?? 0;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  factory Labour.fromJson(Map<String, dynamic> json) => Labour(
    id: json['id'],
    name: json['name'] ?? '',
    designation: json['designation'] ?? '',
    workforceClass: json['workforce_class'] ?? '',
    specialtySkill: json['specialty_skill'] ?? '',
    wageRate: json['wage_rate'] ?? '',
    wageUnit: json['wage_unit'] ?? '',
    contactPhone: json['contact_phone'] ?? '',
    rating: json['rating'] ?? '',
    status: json['status'] ?? '',
    state: json['state'] ?? '',
    city: json['city'] ?? '',
    address: json['address'] ?? '',
    notes: json['notes'] ?? '',
    createdAt: json['created_at'] ?? '',
  );
}

class LabourListResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<Labour> results;

  LabourListResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  bool get hasMore => next != null;

  factory LabourListResponse.fromJson(Map<String, dynamic> json) =>
      LabourListResponse(
        count: json['count'] ?? 0,
        next: json['next'],
        previous: json['previous'],
        results: (json['results'] as List<dynamic>?)
                ?.map((x) => Labour.fromJson(x))
                .toList() ?? [],
      );
}
