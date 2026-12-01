class StaffModel {
  final int id;
  final String name;
  final String mobileNumber;
  final String? dateOfBirth;
  final String? joiningDate;
  final String? gender;
  final String? documentType;
  final String? documentFile;
  final String? profileImage;
  final bool isRoleManager;
  final String role;
  final String status;
  final List<dynamic> permissions;
  final String baseDailyRate;
  final String? salaryFrequency;
  final String? salary;
  final int? designation;
  final int? reportingManager;
  final bool clearReportingManager;
  final String? designationName;
  final String? address;
  final String createdAt;

  StaffModel({
    required this.id,
    required this.name,
    required this.mobileNumber,
    this.dateOfBirth,
    this.joiningDate,
    this.gender,
    this.documentType,
    this.documentFile,
    this.profileImage,
    required this.isRoleManager,
    required this.role,
    required this.status,
    this.permissions = const [],
    required this.baseDailyRate,
    this.salaryFrequency,
    this.salary,
    this.designation,
    this.reportingManager,
    this.clearReportingManager = false,
    this.designationName,
    this.address,
    required this.createdAt,
  });

  bool get isActive => status == '0';
  bool get isSuspended => status == '1';
  bool get isManager => role.toLowerCase().contains('manager') || isRoleManager;
  String get statusLabel => status == '0'
      ? 'Active'
      : status == '1'
      ? 'Suspended'
      : status;

  factory StaffModel.fromJson(Map<String, dynamic> json) => StaffModel(
    id: json['id'] ?? 0,
    name: json['name'] ?? '',
    mobileNumber: json['mobile_number'] ?? '',
    dateOfBirth: json['date_of_birth'],
    joiningDate: json['joining_date'] ?? json['date_of_joining'],
    gender: json['gender'],
    documentType: json['document_type'],
    documentFile: json['document_file'],
    profileImage: json['profile_image'],
    isRoleManager: json['is_role_manager'] ?? false,
    role: json['role'] ?? 'Staff',
    status: json['status'] ?? '0',
    permissions: json['permissions'] as List<dynamic>? ?? [],
    baseDailyRate: json['base_daily_rate']?.toString() ?? '500',
    salaryFrequency: json['salary_frequency'],
    salary: json['salary']?.toString(),
    designation: json['designation'] is int
        ? json['designation']
        : int.tryParse(json['designation']?.toString() ?? ''),
    reportingManager: json['reporting_manager'] is int
        ? json['reporting_manager']
        : int.tryParse(json['reporting_manager']?.toString() ?? ''),
    designationName: json['designation_name'],
    address: json['address'],
    createdAt: json['created_at'] ?? '',
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'mobile_number': mobileNumber,
    if (dateOfBirth != null) 'date_of_birth': dateOfBirth,
    if (joiningDate != null) 'joining_date': joiningDate,
    if (gender != null) 'gender': gender,
    if (documentType != null) 'document_type': documentType,
    if (reportingManager != null) 'reporting_manager': reportingManager,
    if (clearReportingManager) 'clear_reporting_manager': true,
    'is_role_manager': isRoleManager,
    'role': role,
    'status': status,
    'base_daily_rate': baseDailyRate,
    if (salaryFrequency != null) 'salary_frequency': salaryFrequency,
    if (salary != null) 'salary': salary,
    if (designation != null) 'designation': designation,
    if (address != null) 'address': address,
    'permissions': permissions,
  };
}

class StaffListResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<StaffModel> results;

  StaffListResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  bool get hasNext => next != null;

  factory StaffListResponse.fromJson(Map<String, dynamic> json) =>
      StaffListResponse(
        count: json['count'] ?? 0,
        next: json['next'],
        previous: json['previous'],
        results:
            (json['results'] as List<dynamic>?)
                ?.map((x) => StaffModel.fromJson(x))
                .toList() ??
            [],
      );
}

class StaffStats {
  final int total;
  final int active;
  final int suspended;
  final int admins;

  StaffStats({
    required this.total,
    required this.active,
    required this.suspended,
    required this.admins,
  });

  factory StaffStats.fromList(List<StaffModel> staff) => StaffStats(
    total: staff.length,
    active: staff.where((s) => s.isActive).length,
    suspended: staff.where((s) => s.isSuspended).length,
    admins: staff.where((s) => s.isManager).length,
  );
}
