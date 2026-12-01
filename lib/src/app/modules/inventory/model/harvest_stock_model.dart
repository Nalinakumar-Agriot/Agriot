class HarvestStockBatch {
  final int batchIndex;
  final int batchNo;
  final int flushNo;
  final double availableQty;
  final String unit;
  final String quality;
  final double price;
  final double saleValue;
  final String status;

  const HarvestStockBatch({
    required this.batchIndex,
    required this.batchNo,
    required this.flushNo,
    required this.availableQty,
    required this.unit,
    required this.quality,
    required this.price,
    required this.saleValue,
    required this.status,
  });

  factory HarvestStockBatch.fromJson(Map<String, dynamic> json) {
    double asDouble(dynamic value) =>
        value is num ? value.toDouble() : double.tryParse('$value') ?? 0;
    int asInt(dynamic value, int fallback) =>
        value is num ? value.toInt() : int.tryParse('$value') ?? fallback;

    return HarvestStockBatch(
      batchIndex: asInt(json['batch_index'], 0),
      batchNo: asInt(json['batch_no'], 1),
      flushNo: asInt(json['flush_no'], 1),
      availableQty: asDouble(json['yield']),
      unit: json['unit']?.toString() ?? 'Tons',
      quality: json['quality']?.toString() ?? 'Grade 1',
      price: asDouble(json['price']),
      saleValue: asDouble(
        json['sale_value'] ??
            (asDouble(json['yield']) * asDouble(json['price'])),
      ),
      status: json['status']?.toString() ?? 'Ready',
    );
  }
}

class HarvestStockGrade {
  final String grade;
  final double quantity;
  final double price;
  final double amount;
  final String unit;

  const HarvestStockGrade({
    required this.grade,
    required this.quantity,
    required this.price,
    required this.amount,
    required this.unit,
  });

  factory HarvestStockGrade.fromJson(Map<String, dynamic> json) =>
      HarvestStockGrade(
        grade: json['grade']?.toString() ?? 'Grade 1',
        quantity: _asDouble(json['yield']),
        price: _asDouble(json['price']),
        amount: _asDouble(json['amount']),
        unit: json['unit']?.toString() ?? 'Tons',
      );
}

double _asDouble(dynamic value) =>
    value is num ? value.toDouble() : double.tryParse('$value') ?? 0;

class HarvestStockItem {
  final int id;
  final int? cropId;
  final String cropName;
  final String cropVariety;
  final String farmName;
  final int? farmId;
  final double initialYield;
  final double soldQty;
  final double lossQty;
  final double lossVal;
  final double availableQty;
  final String unit;
  final double pricePerMt;
  final double estValue;
  final String status;
  final String statusBadge;
  final int batchesCount;
  final List<HarvestStockGrade> gradeSplits;
  final List<HarvestStockBatch> availableBatches;
  final String? updatedAt;

  HarvestStockItem({
    required this.id,
    this.cropId,
    required this.cropName,
    this.cropVariety = '',
    required this.farmName,
    this.farmId,
    this.initialYield = 0,
    this.soldQty = 0,
    this.lossQty = 0,
    this.lossVal = 0,
    this.availableQty = 0,
    this.unit = 'Tons',
    this.pricePerMt = 0,
    this.estValue = 0,
    this.status = '',
    this.statusBadge = '',
    this.batchesCount = 0,
    this.gradeSplits = const [],
    this.availableBatches = const [],
    this.updatedAt,
  });

  factory HarvestStockItem.fromJson(Map<String, dynamic> json) {
    double asDouble(dynamic value) =>
        value is num ? value.toDouble() : double.tryParse('$value') ?? 0;

    return HarvestStockItem(
      id: json['id'] ?? 0,
      cropId: json['crop_id'] is num ? (json['crop_id'] as num).toInt() : null,
      cropName: json['crop_name']?.toString() ?? '',
      cropVariety: json['crop_variety']?.toString() ?? '',
      farmName: json['farm_name']?.toString() ?? '',
      farmId: json['farm_id'] is num ? (json['farm_id'] as num).toInt() : null,
      initialYield: asDouble(json['initial_yield']),
      soldQty: asDouble(json['sold_qty']),
      lossQty: asDouble(json['loss_qty']),
      lossVal: asDouble(json['loss_val']),
      availableQty: asDouble(json['available_qty']),
      unit: json['unit']?.toString() ?? 'Tons',
      pricePerMt: asDouble(json['price_per_mt']),
      estValue: asDouble(json['est_value']),
      status: json['status']?.toString() ?? '',
      statusBadge: json['status_badge']?.toString() ?? '',
      batchesCount: json['batches_count'] ?? 0,
      gradeSplits: (json['grade_splits'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(HarvestStockGrade.fromJson)
          .toList(),
      availableBatches: (json['available_batches'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(HarvestStockBatch.fromJson)
          .toList(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

  List<HarvestStockBatch> get sellableBatches {
    if (availableBatches.isNotEmpty) return availableBatches;
    if (availableQty <= 0.001) return const [];
    return [
      HarvestStockBatch(
        batchIndex: 0,
        batchNo: 1,
        flushNo: 1,
        availableQty: availableQty,
        unit: unit,
        quality: 'Grade 1',
        price: pricePerMt,
        saleValue: availableQty * pricePerMt,
        status: 'Ready',
      ),
    ];
  }
}

class HarvestStockStats {
  final int totalCrops;
  final double totalStockTons;
  final double totalValue;
  final double totalLossTons;
  final int lossIncidents;

  HarvestStockStats({
    this.totalCrops = 0,
    this.totalStockTons = 0,
    this.totalValue = 0,
    this.totalLossTons = 0,
    this.lossIncidents = 0,
  });

  factory HarvestStockStats.fromJson(Map<String, dynamic> json) =>
      HarvestStockStats(
        totalCrops: json['total_crops'] ?? 0,
        totalStockTons: (json['total_stock_tons'] as num?)?.toDouble() ?? 0,
        totalValue: (json['total_value'] as num?)?.toDouble() ?? 0,
        totalLossTons: (json['total_loss_tons'] as num?)?.toDouble() ?? 0,
        lossIncidents: json['loss_incidents'] ?? 0,
      );
}

class HarvestStockPage {
  final int count;
  final List<HarvestStockItem> results;
  final HarvestStockStats stats;

  HarvestStockPage({
    required this.count,
    required this.results,
    required this.stats,
  });

  factory HarvestStockPage.fromJson(Map<String, dynamic> json) =>
      HarvestStockPage(
        count: json['count'] ?? 0,
        results: (json['results'] as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(HarvestStockItem.fromJson)
            .toList(),
        stats: HarvestStockStats.fromJson(
          Map<String, dynamic>.from(json['stats'] ?? {}),
        ),
      );
}

class HarvestLossRecord {
  final int id;
  final String? date;
  final String farm;
  final String crop;
  final double lossQuantity;
  final String unit;
  final String reason;
  final double estimatedValue;
  final String notes;

  HarvestLossRecord({
    required this.id,
    this.date,
    this.farm = '',
    this.crop = '',
    this.lossQuantity = 0,
    this.unit = 'Tons',
    this.reason = '',
    this.estimatedValue = 0,
    this.notes = '',
  });

  factory HarvestLossRecord.fromJson(Map<String, dynamic> json) =>
      HarvestLossRecord(
        id: json['id'] ?? 0,
        date: json['date']?.toString(),
        farm: json['farm']?.toString() ?? '',
        crop: json['crop']?.toString() ?? '',
        lossQuantity: (json['loss_quantity'] as num?)?.toDouble() ?? 0,
        unit: json['unit']?.toString() ?? 'Tons',
        reason: json['reason']?.toString() ?? '',
        estimatedValue: (json['estimated_value'] as num?)?.toDouble() ?? 0,
        notes: json['notes']?.toString() ?? '',
      );
}
