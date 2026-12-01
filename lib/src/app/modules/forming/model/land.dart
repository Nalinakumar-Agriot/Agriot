import 'package:argiot/src/app/modules/forming/model/crop_card_model.dart';

class LandListResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<Land> results;

  LandListResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  bool get hasMore => next != null;

  factory LandListResponse.fromJson(Map<String, dynamic> json) =>
      LandListResponse(
        count: json['count'] ?? 0,
        next: json['next'],
        previous: json['previous'],
        results:
            (json['results'] as List<dynamic>?)
                ?.map((x) => Land.fromJson(x))
                .toList() ??
            [],
      );
}

class Land {
  final int id;
  final String name;
  final String address;
  final double measurementValue;
  final String measurementUnit;
  final int landCropCount;
  final List<CropCardModel> crops;
  final String? soilPh;
  final String? healthIndicator;
  final String? cropTypeName;
  final String? latitude;
  final String? longitude;
  final String? pincode;
  final String? talukName;
  final String? districtName;
  final String? stateName;
  final List? geoMarks;

  /// Total acreage allocated across crop splits (server-computed).
  final double allocatedAcres;
  final bool canDelete;
  final String? deleteBlockReason;
  final bool isInactive;
  final bool isEmpty;
  final bool canFarmerReactivate;
  final List<String> farmActionReasons;

  Land({
    required this.id,
    required this.name,
    required this.address,
    required this.measurementValue,
    required this.measurementUnit,
    required this.landCropCount,
    required this.crops,
    this.soilPh,
    this.healthIndicator,
    this.cropTypeName,
    this.latitude,
    this.longitude,
    this.pincode,
    this.talukName,
    this.districtName,
    this.stateName,
    this.geoMarks,
    this.allocatedAcres = 0.0,
    this.canDelete = true,
    this.deleteBlockReason,
    this.isInactive = false,
    this.isEmpty = true,
    this.canFarmerReactivate = true,
    this.farmActionReasons = const [],
  });

  String get locations => address;

  int get lStatus {
    switch (healthIndicator?.toLowerCase()) {
      case 'excellent':
        return 1;
      case 'needs attention':
        return 2;
      default:
        return 0;
    }
  }

  factory Land.fromJson(Map<String, dynamic> json) {
    // Handle /farms/ API response format
    if (json.containsKey('land_name')) {
      final stateName = json['state_name'] ?? '';
      final districtName = json['district_name'] ?? '';
      final talukName = json['taluk_name'] ?? '';
      final addressParts = [
        talukName,
        districtName,
        stateName,
      ].where((s) => s.toString().isNotEmpty).join(', ');

      return Land(
        id: json['id'],
        name: json['land_name'] ?? '',
        address: addressParts,
        measurementValue:
            double.tryParse(json['total_area']?.toString() ?? '0') ?? 0.0,
        measurementUnit: 'Acres',
        landCropCount: json['crop_count'] ?? 0,
        crops: [],
        soilPh: json['soil_ph']?.toString(),
        healthIndicator: json['health_indicator']?.toString(),
        cropTypeName: json['crop_type_name']?.toString(),
        latitude: json['latitude']?.toString(),
        longitude: json['longitude']?.toString(),
        pincode: json['pincode']?.toString(),
        talukName: talukName,
        districtName: districtName,
        stateName: stateName,
        geoMarks: json['geo_marks'] ?? [],
        allocatedAcres: (json['allocated_acres'] as num?)?.toDouble() ?? 0.0,
        canDelete: json['can_delete'] as bool? ?? true,
        deleteBlockReason: json['delete_block_reason']?.toString(),
        isInactive:
            json['is_inactive'] as bool? ??
            (json['health_indicator']?.toString().toLowerCase() == 'inactive'),
        isEmpty: json['is_empty'] as bool? ?? true,
        canFarmerReactivate: json['can_farmer_reactivate'] as bool? ?? true,
        farmActionReasons:
            (json['farm_action_reasons'] as List<dynamic>?)
                ?.map((value) => value.toString())
                .toList() ??
            const [],
      );
    }

    // Fallback to old format (mock /land-and-crop-details)
    return Land(
      id: json['id'],
      name: json['name'],
      address: json['address'] ?? '',
      measurementValue: (json['measurement_value'] as num).toDouble(),
      measurementUnit: json['measurement_unit']?['name'] ?? '',
      landCropCount: json['land_crop_count'] ?? 0,
      crops: json['crops'] != null
          ? List<CropCardModel>.from(
              (json['crops'] as List).map((x) => CropCardModel.fromJson(x)),
            )
          : [],
      canDelete: json['can_delete'] as bool? ?? true,
      deleteBlockReason: json['delete_block_reason']?.toString(),
    );
  }
}
