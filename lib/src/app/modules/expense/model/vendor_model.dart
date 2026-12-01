class Vendor {
  final int id;
  final String vendorName;
  final String businessName;
  final String mobileNumber;
  final String shopName;
  final String state;
  final String district;
  final String pincode;
  final String gstNumber;
  final String documentType;
  final String address;
  final String? documentFile;
  final String createdAt;
  final int farmer;

  Vendor({
    required this.id,
    required this.vendorName,
    required this.businessName,
    required this.mobileNumber,
    this.shopName = '',
    required this.state,
    required this.district,
    required this.pincode,
    this.gstNumber = '',
    this.documentType = '',
    this.address = '',
    this.documentFile,
    required this.createdAt,
    required this.farmer,
  });

  factory Vendor.fromJson(Map<String, dynamic> json) => Vendor(
        id: json['id'] ?? 0,
        vendorName: json['vendor_name'] ?? '',
        businessName: json['business_name'] ?? '',
        mobileNumber: json['mobile_number'] ?? '',
        shopName: json['shop_name'] ?? '',
        state: json['state'] ?? '',
        district: json['district'] ?? '',
        pincode: json['pincode'] ?? '',
        gstNumber: json['gst_number'] ?? '',
        documentType: json['document_type'] ?? '',
        address: json['address'] ?? '',
        documentFile: json['document_file'],
        createdAt: json['created_at'] ?? '',
        farmer: json['farmer'] ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'vendor_name': vendorName,
        'business_name': businessName,
        'mobile_number': mobileNumber,
        'shop_name': shopName,
        'state': state,
        'district': district,
        'pincode': pincode,
        'gst_number': gstNumber,
        'document_type': documentType,
        'address': address,
      };
}

class VendorListResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<Vendor> results;

  VendorListResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  bool get hasMore => next != null;

  factory VendorListResponse.fromJson(Map<String, dynamic> json) =>
      VendorListResponse(
        count: json['count'] ?? 0,
        next: json['next'],
        previous: json['previous'],
        results: (json['results'] as List<dynamic>?)
                ?.map((x) => Vendor.fromJson(x))
                .toList() ??
            [],
      );
}
