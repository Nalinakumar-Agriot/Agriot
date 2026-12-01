class InventoryItemModel {
  final int id;
  final String itemName;
  final String category;
  final int quantity;
  final String unit;
  final int safetyStock;
  final String location;
  final String status;
  final String? licensePlate;
  final String? fuelType;
  final String? lastServiceDate;
  final String? purchaseDate;
  final String? nextServiceDate;
  final String? description;
  final String unitPrice;
  final double totalPrice;
  final bool rentalAvailable;
  final String? rentalPrice;
  final String? rentalUnit;
  final String? insuranceFile;
  final String? insuranceExpiry;
  final String? rcFile;
  final String? rcExpiry;
  final String? pollutionFile;
  final String? pollutionExpiry;
  final String createdAt;
  final int farmer;
  final int? farm;

  InventoryItemModel({
    this.id = 0,
    required this.itemName,
    required this.category,
    this.quantity = 0,
    this.unit = 'Units',
    this.safetyStock = 0,
    required this.location,
    this.status = 'Operational',
    this.licensePlate,
    this.fuelType,
    this.lastServiceDate,
    this.purchaseDate,
    this.nextServiceDate,
    this.description,
    this.unitPrice = '0.00',
    this.totalPrice = 0,
    this.rentalAvailable = false,
    this.rentalPrice,
    this.rentalUnit,
    this.insuranceFile,
    this.insuranceExpiry,
    this.rcFile,
    this.rcExpiry,
    this.pollutionFile,
    this.pollutionExpiry,
    required this.createdAt,
    this.farmer = 0,
    this.farm,
  });

  factory InventoryItemModel.fromJson(Map<String, dynamic> json) {
    // API may return numbers as int/double OR as strings (e.g. "1200.00"),
    // so parse through a string instead of casting directly to num.
    final qty = num.tryParse('${json['quantity'] ?? 0}') ?? 0;
    final price = double.tryParse('${json['unit_price'] ?? 0}') ?? 0;
    return InventoryItemModel(
      id: num.tryParse('${json['id'] ?? 0}')?.toInt() ?? 0,
      itemName: json['item_name'] ?? '',
      category: json['category'] ?? '',
      quantity: qty.toInt(),
      unit: json['unit'] ?? 'Units',
      safetyStock: num.tryParse('${json['safety_stock'] ?? 0}')?.toInt() ?? 0,
      location: json['location'] ?? '',
      status: json['status'] ?? 'Operational',
      licensePlate: json['license_plate'],
      fuelType: json['fuel_type'],
      lastServiceDate: json['last_service_date'],
      purchaseDate: json['purchase_date'],
      nextServiceDate: json['next_service_date'],
      description: json['description'],
      unitPrice: '${json['unit_price'] ?? '0.00'}',
      totalPrice: num.tryParse('${json['total_price']}')?.toDouble() ??
          (qty.toDouble() * price),
      rentalAvailable: json['rental_available'] ?? false,
      rentalPrice: json['rental_price']?.toString(),
      rentalUnit: json['rental_unit'],
      insuranceFile: json['insurance_file'],
      insuranceExpiry: json['insurance_expiry'],
      rcFile: json['rc_file'],
      rcExpiry: json['rc_expiry'],
      pollutionFile: json['pollution_file'],
      pollutionExpiry: json['pollution_expiry'],
      createdAt: json['created_at'] ?? '',
      farmer: num.tryParse('${json['farmer'] ?? 0}')?.toInt() ?? 0,
      farm: num.tryParse('${json['farm']}')?.toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
      'item_name': itemName,
      'category': category,
      'quantity': quantity,
      'unit': unit,
      'safety_stock': safetyStock,
      'location': location,
      'status': status,
      'license_plate': licensePlate,
      'fuel_type': fuelType,
      'last_service_date': lastServiceDate,
      'purchase_date': purchaseDate,
      'next_service_date': nextServiceDate,
      'description': description,
      'unit_price': unitPrice,
      'total_price': totalPrice,
      'rental_available': rentalAvailable,
      'rental_price': rentalPrice,
      'rental_unit': rentalUnit,
      'insurance_expiry': insuranceExpiry,
      'rc_expiry': rcExpiry,
      'pollution_expiry': pollutionExpiry,
      'farm': farm,
    };

  InventoryItemModel copyWith({
    int? id,
    String? itemName,
    String? category,
    int? quantity,
    String? unit,
    int? safetyStock,
    String? location,
    String? status,
    String? licensePlate,
    String? fuelType,
    String? lastServiceDate,
    String? purchaseDate,
    String? nextServiceDate,
    String? description,
    String? unitPrice,
    double? totalPrice,
    bool? rentalAvailable,
    String? rentalPrice,
    String? rentalUnit,
    String? insuranceFile,
    String? insuranceExpiry,
    String? rcFile,
    String? rcExpiry,
    String? pollutionFile,
    String? pollutionExpiry,
    String? createdAt,
    int? farmer,
    int? farm,
  }) =>
      InventoryItemModel(
      id: id ?? this.id,
      itemName: itemName ?? this.itemName,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      safetyStock: safetyStock ?? this.safetyStock,
      location: location ?? this.location,
      status: status ?? this.status,
      licensePlate: licensePlate ?? this.licensePlate,
      fuelType: fuelType ?? this.fuelType,
      lastServiceDate: lastServiceDate ?? this.lastServiceDate,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      nextServiceDate: nextServiceDate ?? this.nextServiceDate,
      description: description ?? this.description,
      unitPrice: unitPrice ?? this.unitPrice,
      totalPrice: totalPrice ?? this.totalPrice,
      rentalAvailable: rentalAvailable ?? this.rentalAvailable,
      rentalPrice: rentalPrice ?? this.rentalPrice,
      rentalUnit: rentalUnit ?? this.rentalUnit,
      insuranceFile: insuranceFile ?? this.insuranceFile,
      insuranceExpiry: insuranceExpiry ?? this.insuranceExpiry,
      rcFile: rcFile ?? this.rcFile,
      rcExpiry: rcExpiry ?? this.rcExpiry,
      pollutionFile: pollutionFile ?? this.pollutionFile,
      pollutionExpiry: pollutionExpiry ?? this.pollutionExpiry,
      createdAt: createdAt ?? this.createdAt,
      farmer: farmer ?? this.farmer,
      farm: farm ?? this.farm,
    );

  bool get isWarehouse =>
      category != 'Machinery & Fleet' &&
      category != 'Tools' &&
      category != 'Tool & Implements';

  bool get isMachinery => category == 'Machinery & Fleet';

  bool get isTools =>
      category == 'Tools' || category == 'Tool & Implements';

  /// Website-computed warehouse stock status (inventory.html status column).
  String get stockStatus {
    if (quantity == 0) return 'Out of Stock';
    if (quantity <= safetyStock) return 'Low Stock';
    return 'In Stock';
  }

  /// ₹ formatted unit price like website.
  String get unitPriceDisplay => '₹$unitPrice';

  /// ₹ formatted total price like website (quantity × unit price).
  String get totalPriceDisplay =>
      '₹${totalPrice.toStringAsFixed(2)}';
}

class InventoryPaginatedResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<InventoryItemModel> results;

  InventoryPaginatedResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  factory InventoryPaginatedResponse.fromJson(Map<String, dynamic> json) =>
      InventoryPaginatedResponse(
      count: num.tryParse('${json['count'] ?? 0}')?.toInt() ?? 0,
      next: json['next'],
      previous: json['previous'],
      results: (json['results'] as List<dynamic>?)
              ?.map((item) => InventoryItemModel.fromJson(item))
              .toList() ??
          [],
    );
}
