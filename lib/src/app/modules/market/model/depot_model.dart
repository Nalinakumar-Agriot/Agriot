class CropPrice {
  final String name;
  final double price;
  final double? prevPrice;
  final String unit;
  final List<double> priceHistory;

  CropPrice({
    required this.name,
    required this.price,
    this.prevPrice,
    this.unit = 'Ton',
    this.priceHistory = const [],
  });

  double get changePercent {
    if (prevPrice == null || prevPrice == 0) return 0;
    return ((price - prevPrice!) / prevPrice!) * 100;
  }

  bool get isUp => prevPrice != null && price >= prevPrice!;
  bool get isDown => prevPrice != null && price < prevPrice!;

  factory CropPrice.fromJson(dynamic json) {
    if (json is String) return CropPrice(name: json, price: 0);
    final map = json as Map<String, dynamic>;
    return CropPrice(
      name: map['name']?.toString() ?? '',
      price: double.tryParse(map['price']?.toString() ?? '0') ?? 0,
      prevPrice: map['prev_price'] != null
          ? double.tryParse(map['prev_price'].toString())
          : null,
      unit: map['unit']?.toString() ?? 'Ton',
      priceHistory: (map['price_history'] as List<dynamic>?)
              ?.map((e) => double.tryParse(e.toString()) ?? 0)
              .toList() ??
          [],
    );
  }
}

class Depot {
  final int id;
  final String name;
  final String terminalId;
  final String location;
  final String district;
  final String distanceKm;
  final String demandLevel;
  final bool sourcingActive;
  final String contactPerson;
  final String contactPhone;
  final List<CropPrice> cropPrices;
  final List<String> customCrops;

  Depot({
    required this.id,
    required this.name,
    this.terminalId = '',
    this.location = '',
    this.district = '',
    this.distanceKm = '',
    this.demandLevel = '',
    this.sourcingActive = true,
    this.contactPerson = '',
    this.contactPhone = '',
    this.cropPrices = const [],
    this.customCrops = const [],
  });

  double get distanceValue => double.tryParse(distanceKm) ?? 0;

  List<String> get availableCrops => cropPrices.map((c) => c.name).toList();

  factory Depot.fromJson(Map<String, dynamic> json) {
    final rawCrops = json['available_crops'] as List<dynamic>? ?? [];
    return Depot(
      id: json['id'],
      name: json['name'] ?? '',
      terminalId: json['terminal_id'] ?? '',
      location: json['location'] ?? '',
      district: json['district'] ?? '',
      distanceKm: json['distance_km'] ?? '',
      demandLevel: json['demand_level'] ?? '',
      sourcingActive: json['sourcing_active'] ?? true,
      contactPerson: json['contact_person'] ?? '',
      contactPhone: json['contact_phone'] ?? '',
      cropPrices: rawCrops.map((e) => CropPrice.fromJson(e)).toList(),
      customCrops: (json['custom_crops'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ?? [],
    );
  }
}

class DepotListResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<Depot> results;

  DepotListResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  bool get hasMore => next != null;

  factory DepotListResponse.fromJson(Map<String, dynamic> json) =>
      DepotListResponse(
        count: json['count'] ?? 0,
        next: json['next'],
        previous: json['previous'],
        results: (json['results'] as List<dynamic>?)
                ?.map((x) => Depot.fromJson(x))
                .toList() ?? [],
      );
}
