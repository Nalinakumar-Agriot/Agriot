class ManagerPermissions {
  final int isManager;
  final String role;
  final List<String> permissions;
  final String status;

  ManagerPermissions({
    this.isManager = 0,
    this.role = 'farmer',
    this.permissions = const [],
    this.status = '0',
  });

  bool get isManagerUser => isManager == 1;
  bool get hasFullAccess =>
      permissions.contains('ALL') ||
      (isManagerUser && permissions.isEmpty);

  bool canAccess(String permission) {
    if (!isManagerUser) return true; // farmers: no gating
    if (hasFullAccess) return true;
    return permissions.contains(permission);
  }

  String get permissionsCsv => permissions.join(',');

  factory ManagerPermissions.fromJson(Map<String, dynamic> json) =>
      ManagerPermissions(
        isManager: json['is_manager'] is int
            ? json['is_manager']
            : int.tryParse('${json['is_manager'] ?? 0}') ?? 0,
        role: json['role']?.toString() ?? 'farmer',
        permissions: (json['permissions'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        status: json['status']?.toString() ?? '0',
      );
}
