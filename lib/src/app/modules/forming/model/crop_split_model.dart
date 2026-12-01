class HarvestBatch {
  final double yieldAmount;
  final double price;
  final double saleValue;
  final String quality;
  final String unit;
  final String priceUnit;
  final String status;
  final int flushNo;
  final int? batchNo;
  final String? soldTo;
  final double? soldAtPrice;
  final double? soldTotal;
  final String? paymentMethod;
  final String? paymentStatus;
  final String? soldDate;
  final double? paid;
  final double? pending;

  HarvestBatch({
    required this.yieldAmount,
    required this.price,
    required this.saleValue,
    this.quality = '',
    this.unit = 'MT',
    this.priceUnit = '',
    this.status = 'Ready',
    this.flushNo = 1,
    this.batchNo,
    this.soldTo,
    this.soldAtPrice,
    this.soldTotal,
    this.paymentMethod,
    this.paymentStatus,
    this.soldDate,
    this.paid,
    this.pending,
  });

  factory HarvestBatch.fromJson(Map<String, dynamic> json) {
    // The API writes numbers, but older records stored them as strings.
    double? asDouble(dynamic value) =>
        value == null ? null : num.tryParse('$value')?.toDouble();
    return HarvestBatch(
      yieldAmount: asDouble(json['yield']) ?? 0,
      price: asDouble(json['price']) ?? 0,
      saleValue: asDouble(json['saleValue']) ?? 0,
      quality: json['quality'] ?? '',
      unit: json['unit'] ?? 'MT',
      priceUnit: json['priceUnit'] ?? json['price_unit'] ?? '',
      status: json['status'] ?? 'Ready',
      flushNo: asDouble(json['flush_no'])?.toInt() ?? 1,
      batchNo: asDouble(json['batch_no'] ?? json['batch_num'])?.toInt(),
      soldTo: json['sold_to'],
      soldAtPrice: asDouble(json['sold_at_price']),
      soldTotal: asDouble(json['sold_total']),
      paymentMethod: json['payment_method'],
      paymentStatus: json['payment_status'],
      soldDate: json['sold_date'],
      paid: asDouble(json['paid']),
      pending: asDouble(json['pending']),
    );
  }

  Map<String, dynamic> toJson() => {
    'yield': yieldAmount,
    'price': price,
    'saleValue': saleValue,
    'quality': quality,
    'unit': unit,
    if (priceUnit.isNotEmpty) 'priceUnit': priceUnit,
    'status': status,
    'flush_no': flushNo,
    if (batchNo != null) 'batch_no': batchNo,
    if (soldTo != null) 'sold_to': soldTo,
    if (soldAtPrice != null) 'sold_at_price': soldAtPrice,
    if (soldTotal != null) 'sold_total': soldTotal,
    if (paymentMethod != null) 'payment_method': paymentMethod,
    if (paymentStatus != null) 'payment_status': paymentStatus,
    if (soldDate != null) 'sold_date': soldDate,
    if (paid != null) 'paid': paid,
    if (pending != null) 'pending': pending,
  };

  /// Web `bVal`: `sold_total || saleValue || (yield * price)`.
  double get totalSale {
    if (soldTotal != null && soldTotal! > 0) return soldTotal!;
    if (saleValue > 0) return saleValue;
    return yieldAmount * price;
  }

  /// Web `bPaid`: stored `paid`, else 0 when unpaid, else the full value.
  double get paidAmount => paid ?? (paymentStatus == 'Pending' ? 0 : totalSale);

  /// Web `bPending`: stored `pending`, else whatever is left of the total.
  double get pendingAmount {
    final value = pending ?? (totalSale - paidAmount);
    return value > 0 ? value : 0;
  }

  /// Web `effectiveUnitPrice`: what the buyer actually paid per unit.
  double get effectiveUnitPrice => yieldAmount > 0 && totalSale > 0
      ? double.parse((totalSale / yieldAmount).toStringAsFixed(2))
      : price;

  /// Web `bQuality`: `b.quality || 'Grade 1'`.
  String get qualityLabel => quality.isEmpty ? 'Grade 1' : quality;

  bool get isFullyPaid => pendingAmount <= 0;
  bool get isPartiallyPaid => pendingAmount > 0 && paidAmount > 0;
}

class CropSplitModel {
  final int id;
  final String cropName;
  final String acreage;
  final int growthDuration;
  final String cultivationMethod;
  final String startDate;
  final String stage;
  final String? yieldTons;
  final String? pricePerMt;
  final String? totalSaleValue;
  final String createdAt;
  final String updatedAt;
  final int farm;
  final int crop;
  final int? supervisor;
  final List<int> supervisors;
  final String? cropCategory;
  final String? cropPattern;
  final String? cropVariety;
  final String? harvestType;
  final int? totalFlushes;
  final int? currentFlush;
  final int? rowCount;
  final int? plantCount;
  final int? durationMin;
  final int? durationMax;
  final String? expectedYield;
  final String? expectedYieldUnit;
  final String? seedDetails;
  final String? plantSpacing;
  final String? cropNotes;
  final String? cropLatitude;
  final String? cropLongitude;
  final List? geoMarks;
  final List<HarvestBatch> harvestBatches;
  final bool canDelete;
  final String? deleteBlockReason;
  final bool hasActions;
  final List<String> actionReasons;
  final bool isPermanentlyInactive;
  final bool canReactivate;

  CropSplitModel({
    required this.id,
    required this.cropName,
    required this.acreage,
    required this.growthDuration,
    required this.cultivationMethod,
    required this.startDate,
    required this.stage,
    this.yieldTons,
    this.pricePerMt,
    this.totalSaleValue,
    required this.createdAt,
    required this.updatedAt,
    required this.farm,
    required this.crop,
    this.supervisor,
    this.supervisors = const [],
    this.cropCategory,
    this.cropPattern,
    this.cropVariety,
    this.harvestType,
    this.totalFlushes,
    this.currentFlush,
    this.rowCount,
    this.plantCount,
    this.durationMin,
    this.durationMax,
    this.expectedYield,
    this.expectedYieldUnit,
    this.seedDetails,
    this.plantSpacing,
    this.cropNotes,
    this.cropLatitude,
    this.cropLongitude,
    this.geoMarks,
    this.harvestBatches = const [],
    this.canDelete = true,
    this.deleteBlockReason,
    this.hasActions = false,
    this.actionReasons = const [],
    this.isPermanentlyInactive = false,
    this.canReactivate = true,
  });

  factory CropSplitModel.fromJson(Map<String, dynamic> json) => CropSplitModel(
    id: json['id'],
    cropName: json['crop_name'] ?? '',
    acreage: json['acreage']?.toString() ?? '0',
    growthDuration: json['growth_duration'] ?? 0,
    cultivationMethod: json['cultivation_method']?.toString() ?? '',
    startDate: json['start_date'] ?? '',
    stage: json['stage'] ?? '',
    yieldTons: json['yield_tons']?.toString(),
    pricePerMt: json['market_price']?.toString(),
    totalSaleValue: json['total_sale_value']?.toString(),
    createdAt: json['created_at'] ?? '',
    updatedAt: json['updated_at'] ?? '',
    farm: json['farm'] ?? 0,
    crop: json['crop'] ?? 0,
    supervisor: json['supervisor'],
    supervisors:
        (json['supervisor_ids'] as List<dynamic>?)
            ?.map((id) => int.tryParse('$id') ?? 0)
            .where((id) => id > 0)
            .toList() ??
        (json['supervisors'] as List<dynamic>?)
            ?.map(
              (item) => item is Map
                  ? int.tryParse('${item['id']}') ?? 0
                  : int.tryParse('$item') ?? 0,
            )
            .where((id) => id > 0)
            .toList() ??
        const [],
    cropCategory: json['crop_category'],
    cropPattern: json['crop_pattern'],
    cropVariety: json['crop_variety'],
    harvestType: json['harvest_type'],
    totalFlushes: json['total_flushes'],
    currentFlush: int.tryParse(json['current_flush']?.toString() ?? ''),
    rowCount: json['row_count'],
    plantCount: json['plant_count'],
    durationMin: json['duration_min'],
    durationMax: json['duration_max'],
    expectedYield: json['expected_yield']?.toString(),
    expectedYieldUnit: json['expected_yield_unit'],
    seedDetails: json['seed_details'],
    plantSpacing: json['plant_spacing'],
    cropNotes: json['crop_notes'],
    cropLatitude: json['crop_latitude']?.toString(),
    cropLongitude: json['crop_longitude']?.toString(),
    geoMarks: json['geo_marks'] ?? [],
    harvestBatches:
        (json['harvest_batches'] as List<dynamic>?)
            ?.map((b) => HarvestBatch.fromJson(b))
            .toList() ??
        [],
    canDelete: json['can_delete'] as bool? ?? true,
    deleteBlockReason: json['delete_block_reason']?.toString(),
    hasActions: json['has_actions'] as bool? ?? false,
    actionReasons:
        (json['action_reasons'] as List<dynamic>?)
            ?.map((value) => value.toString())
            .toList() ??
        const [],
    isPermanentlyInactive: json['is_permanently_inactive'] as bool? ?? false,
    canReactivate: json['can_reactivate'] as bool? ?? true,
  );
}

class CropSplitListResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<CropSplitModel> results;

  CropSplitListResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  bool get hasMore => next != null;

  factory CropSplitListResponse.fromJson(Map<String, dynamic> json) =>
      CropSplitListResponse(
        count: json['count'] ?? 0,
        next: json['next'],
        previous: json['previous'],
        results:
            (json['results'] as List<dynamic>?)
                ?.map((x) => CropSplitModel.fromJson(x))
                .toList() ??
            [],
      );
}

class CropHistoryEntry {
  final int id;
  final String type;
  final String eventLabel;
  final String title;
  final String description;
  final String date;
  final String dateLabel;
  final String status;
  final double? quantity;
  final String unit;
  final double? amount;
  final double? paid;
  final double? pending;
  final String paymentMethod;
  final String operatorName;

  CropHistoryEntry({
    required this.id,
    required this.type,
    required this.eventLabel,
    required this.title,
    required this.description,
    required this.date,
    required this.dateLabel,
    required this.status,
    this.quantity,
    required this.unit,
    this.amount,
    this.paid,
    this.pending,
    required this.paymentMethod,
    required this.operatorName,
  });

  factory CropHistoryEntry.fromJson(Map<String, dynamic> json) {
    double? parseNumber(dynamic value) {
      if (value is num) return value.toDouble();
      return double.tryParse(value?.toString() ?? '');
    }

    final id = json['id'];
    return CropHistoryEntry(
      id: id is int ? id : int.tryParse(id?.toString() ?? '') ?? 0,
      type: json['type']?.toString() ?? '',
      eventLabel: json['event_label']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      dateLabel: json['date_label']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      quantity: parseNumber(json['quantity']),
      unit: json['unit']?.toString() ?? '',
      amount: parseNumber(json['amount']),
      paid: parseNumber(json['paid']),
      pending: parseNumber(json['pending']),
      paymentMethod: json['payment_method']?.toString() ?? '',
      operatorName: json['operator_name']?.toString() ?? '',
    );
  }
}
