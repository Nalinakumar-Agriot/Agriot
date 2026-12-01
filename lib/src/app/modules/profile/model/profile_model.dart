class ProfileModel {
  final int id;
  final String mobileNumber;
  final String email;
  final String status;
  final String stateName;
  final String districtName;
  final String pincode;
  final int landCount;
  final int cropCount;
  final String profile;
  final String name;
  final String farmerId;
  final String mainHarvestCrop;
  final String activeAcreage;
  final String soilHealthIndex;
  final String dateRegistered;

  // Personal KYC details
  final String fatherName;
  final String gender;
  final String dateOfBirth;
  final String educationalQualification;
  final String farmerType;
  final String companyName;
  final String companyMobileNumber;
  final String aadhaarNumber;
  final String panNumber;
  final String pmkisanId;
  final String msmeNumber;
  final String msmeCertificate;
  final String taluka;
  final String village;
  final String address;
  final String role;
  final String designation;
  final String dateOfJoining;
  final bool isManager;

  ProfileModel({
    required this.id,
    required this.mobileNumber,
    required this.email,
    required this.status,
    required this.stateName,
    required this.districtName,
    required this.pincode,
    required this.landCount,
    required this.cropCount,
    required this.profile,
    required this.name,
    required this.farmerId,
    required this.mainHarvestCrop,
    required this.activeAcreage,
    required this.soilHealthIndex,
    required this.dateRegistered,
    this.fatherName = '',
    this.gender = '',
    this.dateOfBirth = '',
    this.educationalQualification = '',
    this.farmerType = 'individual',
    this.companyName = '',
    this.companyMobileNumber = '',
    this.aadhaarNumber = '',
    this.panNumber = '',
    this.pmkisanId = '',
    this.msmeNumber = '',
    this.msmeCertificate = '',
    this.taluka = '',
    this.village = '',
    this.address = '',
    this.role = '',
    this.designation = '',
    this.dateOfJoining = '',
    this.isManager = false,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) => ProfileModel(
    id: json['id'] ?? 0,
    mobileNumber: json['mobile_number'] ?? '',
    email: json['email'] ?? '',
    status: json['status'] ?? '',
    stateName: json['state_name'] ?? '',
    districtName: json['district_name'] ?? '',
    pincode: json['pincode'] ?? '',
    landCount: json['land_count'] ?? 0,
    cropCount: json['crop_count'] ?? 0,
    profile: json['profile'] ?? '',
    name: json['name'] ?? '',
    farmerId: json['farmer_id'] ?? '',
    mainHarvestCrop: json['main_harvest_crop'] ?? '',
    activeAcreage: json['active_acreage'] ?? '',
    soilHealthIndex: json['soil_health_index'] ?? '',
    dateRegistered: json['date_registered'] ?? '',
    fatherName: json['father_name'] ?? '',
    gender: json['gender'] ?? '',
    dateOfBirth: json['date_of_birth'] ?? '',
    educationalQualification: json['educational_qualification'] ?? '',
    farmerType: json['farmer_type'] ?? 'individual',
    companyName: json['company_name'] ?? '',
    companyMobileNumber: json['company_mobile_number'] ?? '',
    aadhaarNumber: json['aadhaar_number'] ?? '',
    panNumber: json['pan_number'] ?? '',
    pmkisanId: json['pmkisan_id'] ?? '',
    msmeNumber: json['msme_number'] ?? '',
    msmeCertificate: json['msme_certificate'] ?? '',
    taluka: json['taluka'] ?? '',
    village: json['village'] ?? '',
    address: json['address'] ?? '',
    role: json['role'] ?? '',
    designation: json['designation'] ?? '',
    dateOfJoining: json['date_of_joining'] ?? '',
    isManager: json['is_manager'] ?? false,
  );
}
