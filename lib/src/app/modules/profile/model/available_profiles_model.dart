class AvailableProfile {
  final String profileType; // 'farmer' | 'manager'
  final int profileId;
  final int? staffId;
  final String name;
  final String? role;
  final String mobile;
  final bool isActive; // currently selected profile type
  final bool isAccountActive; // false when the account was deactivated

  AvailableProfile({
    required this.profileType,
    required this.profileId,
    this.staffId,
    required this.name,
    this.role,
    this.mobile = '',
    this.isActive = false,
    this.isAccountActive = true,
  });

  factory AvailableProfile.fromJson(Map<String, dynamic> json) =>
      AvailableProfile(
        profileType: json['profile_type']?.toString() ?? '',
        profileId: json['profile_id'] ?? 0,
        staffId: json['staff_id'],
        name: json['name']?.toString() ?? '',
        role: json['role']?.toString(),
        mobile: json['mobile']?.toString() ?? '',
        isActive: json['is_active'] == true,
        isAccountActive: json['is_account_active'] != false,
      );
}

class AvailableProfilesResponse {
  final bool success;
  final String currentProfile;
  final int? activeStaffId;
  final List<AvailableProfile> profiles;

  AvailableProfilesResponse({
    required this.success,
    required this.currentProfile,
    this.activeStaffId,
    required this.profiles,
  });

  factory AvailableProfilesResponse.fromJson(Map<String, dynamic> json) =>
      AvailableProfilesResponse(
        success: json['success'] == true,
        currentProfile: json['current_profile']?.toString() ?? '',
        activeStaffId: int.tryParse(json['active_staff_id']?.toString() ?? ''),
        profiles: (json['profiles'] as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(AvailableProfile.fromJson)
            .toList(),
      );
}

class SwitchProfileResult {
  final bool success;
  final String? message;
  final String? token;
  final AvailableProfile? activeProfile;

  SwitchProfileResult({
    required this.success,
    this.message,
    this.token,
    this.activeProfile,
  });

  factory SwitchProfileResult.fromJson(Map<String, dynamic> json) =>
      SwitchProfileResult(
        success: json['success'] == true,
        message: json['message']?.toString(),
        token: json['token']?.toString(),
        activeProfile: json['active_profile'] is Map<String, dynamic>
            ? AvailableProfile.fromJson(
                json['active_profile'] as Map<String, dynamic>,
              )
            : null,
      );
}
