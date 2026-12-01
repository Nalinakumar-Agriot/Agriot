class TradeCustomer {
  final int id;
  final String name;
  final String companyName;
  final String contactNumber;
  final String? email;
  final String state;
  final String district;
  final String pincode;
  final String gstNumber;
  final String documentType;
  final String address;
  final String? documentFile;
  final String status;
  final String market;
  final num outstanding;
  final int? documentId;
  final String stateName;
  final String districtName;
  final String formattedAddress;

  TradeCustomer({
    required this.id,
    required this.name,
    required this.companyName,
    required this.contactNumber,
    this.email,
    this.state = '',
    this.district = '',
    this.pincode = '',
    this.gstNumber = '',
    this.documentType = '',
    required this.address,
    this.documentFile,
    required this.status,
    required this.market,
    required this.outstanding,
    this.documentId,
    this.stateName = '',
    this.districtName = '',
    this.formattedAddress = '',
  });

  factory TradeCustomer.fromJson(Map<String, dynamic> json) => TradeCustomer(
        id: json['id'] ?? 0,
        name: json['name'] ?? '',
        companyName: json['company_name'] ?? '',
        contactNumber: json['contact_number'] ?? '',
        email: json['email'],
        state: json['state'] ?? '',
        district: json['district'] ?? '',
        pincode: json['pincode'] ?? '',
        gstNumber: json['gst_number'] ?? '',
        documentType: json['document_type'] ?? '',
        address: json['address'] ?? '',
        documentFile: json['document_file'],
        status: json['status'] ?? '',
        market: json['market'] ?? '',
        outstanding: json['outstanding'] ?? 0,
        documentId: json['document'] is int
            ? json['document']
            : (json['document'] is num ? (json['document'] as num).toInt() : null),
        stateName: json['state_name'] ?? '',
        districtName: json['district_name'] ?? '',
        formattedAddress: json['formatted_address'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'company_name': companyName,
        'contact_number': contactNumber,
        'email': email,
        'state': state,
        'district': district,
        'pincode': pincode,
        'gst_number': gstNumber,
        'document_type': documentType,
        'address': address,
        'status': status,
        'market': market,
        'document': documentId,
      };
}

class TradeCustomerListResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<TradeCustomer> results;

  TradeCustomerListResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  bool get hasMore => next != null;

  factory TradeCustomerListResponse.fromJson(Map<String, dynamic> json) =>
      TradeCustomerListResponse(
        count: json['count'] ?? 0,
        next: json['next'],
        previous: json['previous'],
        results: (json['results'] as List<dynamic>?)
                ?.map((x) => TradeCustomer.fromJson(x))
                .toList() ??
            [],
      );
}
