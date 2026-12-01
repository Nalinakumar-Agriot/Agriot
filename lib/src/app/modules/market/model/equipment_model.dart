class Equipment {
  final int id;
  final String equipmentName;
  final String hardwareClass;
  final String pricePerDay;
  final String rentalUnit;
  final String unitShort;
  final String ownerName;
  final String contactPhone;
  final String conditionRating;
  final String status;
  final bool isOwn;
  final bool isFarmer;
  final String createdAt;
  final String updatedAt;

  Equipment({
    required this.id,
    required this.equipmentName,
    this.hardwareClass = '',
    this.pricePerDay = '',
    this.rentalUnit = 'Per Day',
    this.unitShort = 'day',
    this.ownerName = '',
    this.contactPhone = '',
    this.conditionRating = '',
    this.status = '',
    this.isOwn = false,
    this.isFarmer = false,
    this.createdAt = '',
    this.updatedAt = '',
  });

  double get priceValue => double.tryParse(pricePerDay) ?? 0;

  factory Equipment.fromJson(Map<String, dynamic> json) => Equipment(
    id: json['id'],
    equipmentName: json['equipment_name'] ?? '',
    hardwareClass: json['hardware_class'] ?? '',
    pricePerDay: json['price_per_day'] ?? '',
    rentalUnit: json['rental_unit'] ?? 'Per Day',
    unitShort: json['unit_short'] ?? 'day',
    ownerName: json['owner_name'] ?? '',
    contactPhone: json['contact_phone'] ?? '',
    conditionRating: json['condition_rating'] ?? '',
    status: json['status'] ?? '',
    isOwn: json['is_own'] ?? false,
    isFarmer: json['is_farmer'] ?? false,
    createdAt: json['created_at'] ?? '',
    updatedAt: json['updated_at'] ?? '',
  );
}

class EquipmentListResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<Equipment> results;

  EquipmentListResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  bool get hasMore => next != null;

  factory EquipmentListResponse.fromJson(Map<String, dynamic> json) =>
      EquipmentListResponse(
        count: json['count'] ?? 0,
        next: json['next'],
        previous: json['previous'],
        results: (json['results'] as List<dynamic>?)
                ?.map((x) => Equipment.fromJson(x))
                .toList() ??
            [],
      );
}
