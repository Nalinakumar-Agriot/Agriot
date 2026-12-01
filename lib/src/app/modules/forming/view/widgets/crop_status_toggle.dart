import 'package:argiot/src/app/modules/forming/controller/land_detail_controller.dart';
import 'package:argiot/src/core/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Active/Inactive status switch for a crop split card.
/// Mirrors the web manage_farm.html drawer crop status toggle
/// (action=set_active / set_inactive with subscription limit check).
class CropStatusToggle extends StatelessWidget {
  final int splitId;
  final bool isActive;
  final bool isLocked;
  final List<String> actionReasons;
  final LandDetailController controller;

  const CropStatusToggle({
    super.key,
    required this.splitId,
    required this.isActive,
    this.isLocked = false,
    this.actionReasons = const [],
    required this.controller,
  });

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Obx(() {
        final busy = controller.togglingSplitIds.contains(splitId);
        if (busy) {
          return const SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primary,
            ),
          );
        }
        return Text(
          isLocked ? 'Locked' : (isActive ? 'Active' : 'Inactive'),
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: isActive ? AppColors.success : AppColors.textSecondary,
          ),
        );
      }),
      Obx(() {
        final busy = controller.togglingSplitIds.contains(splitId);
        return Switch(
          value: isActive,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          onChanged: busy || isLocked
              ? null
              : (value) =>
                    controller.toggleCropStatus(splitId, activate: value),
          activeThumbColor: AppColors.primary,
          activeTrackColor: AppColors.primary.withValues(alpha: 0.3),
          inactiveThumbColor: AppColors.white,
          inactiveTrackColor: AppColors.trackInactive,
        );
      }),
    ],
  );
}
