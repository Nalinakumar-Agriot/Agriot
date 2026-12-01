import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/app_colors.dart';
import '../../controller/profile_switch_controller.dart';
import '../../model/available_profiles_model.dart';

/// Profile page section that lists the linked farmer/manager profiles and
/// lets the user switch between them without an OTP round trip.
/// Hidden automatically when fewer than two profiles are available.
class ProfileSwitchSection extends GetView<ProfileSwitchController> {
  final bool isLoginSelection;

  const ProfileSwitchSection({super.key, this.isLoginSelection = false});

  @override
  Widget build(BuildContext context) => Obx(() {
    if (controller.isSwitching.value) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    final response = controller.availableProfiles.value;
    if (response == null || response.profiles.length < 2) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 6,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          isLoginSelection
              ? const Text(
                  'Choose account',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                )
              : const Text(
                  'Switch Profile',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
          const SizedBox(height: 10),
          for (final profile in response.profiles) ...[
            _ProfileTile(
              profile: profile,
              isSwitching: controller.isSwitching.value,
              allowActiveSelection: isLoginSelection,
              onTap: () => _confirmSwitch(context, profile),
            ),
            if (profile != response.profiles.last) const SizedBox(height: 6),
          ],
        ],
      ),
    );
  });

  void _confirmSwitch(BuildContext context, AvailableProfile target) {
    if ((target.isActive && !isLoginSelection) ||
        controller.isSwitching.value) {
      return;
    }
    final action = target.isActive ? 'Continue as' : 'Switch to';
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Switch Profile',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        content: Text(
          '$action ${target.name} '
          '(${target.role ?? (target.profileType == 'farmer' ? 'Farmer' : 'Manager')})?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              controller.switchToProfile(target);
            },
            child: Text(target.isActive ? 'Continue' : 'Switch'),
          ),
        ],
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final AvailableProfile profile;
  final bool isSwitching;
  final bool allowActiveSelection;
  final VoidCallback onTap;

  const _ProfileTile({
    required this.profile,
    required this.isSwitching,
    required this.allowActiveSelection,
    required this.onTap,
  });

  bool get _isFarmer => profile.profileType == 'farmer';

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: (profile.isActive && !allowActiveSelection) || isSwitching
        ? null
        : onTap,
    borderRadius: BorderRadius.circular(10),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: profile.isActive
            ? AppColors.primary.withValues(alpha: 0.06)
            : AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: profile.isActive ? AppColors.primary : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: profile.isActive
                ? AppColors.primary
                : AppColors.slate.withValues(alpha: 0.2),
            child: Icon(
              _isFarmer ? Icons.agriculture_rounded : Icons.badge_rounded,
              size: 18,
              color: profile.isActive ? AppColors.white : AppColors.slate,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    if (profile.role != null && profile.role!.isNotEmpty)
                      profile.role!,
                    if (profile.mobile.isNotEmpty) profile.mobile,
                  ].join(' • '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (profile.isActive)
            const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  size: 18,
                  color: AppColors.success,
                ),
                SizedBox(width: 4),
                Text(
                  'Active',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.success,
                  ),
                ),
              ],
            )
          else
            const Icon(Icons.chevron_right_rounded, size: 20),
        ],
      ),
    ),
  );
}
