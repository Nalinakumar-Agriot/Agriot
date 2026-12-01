import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:argiot/src/core/app_colors.dart';

import '../../controller/registration_controller.dart';

/// Two-step progress indicator (Personal details / Location details).
class RegistrationStepIndicator extends StatelessWidget {
  final RegistrationController controller;

  const RegistrationStepIndicator({super.key, required this.controller});

  @override
  Widget build(BuildContext context) => Obx(() {
    final step = controller.currentStep.value;
    return Row(
      children: [
        _step(index: 0, label: 'Personal details', step: step),
        _connector(isDone: step > 0),
        _step(index: 1, label: 'Location details', step: step),
      ],
    );
  });

  Widget _step({
    required int index,
    required String label,
    required int step,
  }) {
    final active = step >= index;
    final current = step == index;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active ? AppColors.primary : Colors.white.withAlpha(220),
            border: Border.all(
              color: active ? AppColors.primary : AppColors.border,
            ),
          ),
          child: active && !current
              ? const Icon(Icons.check, size: 16, color: Colors.white)
              : Text(
                  '${index + 1}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: active ? Colors.white : AppColors.slate,
                  ),
                ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: current ? FontWeight.w700 : FontWeight.w500,
            color: active ? AppColors.textPrimary : AppColors.slate,
          ),
        ),
      ],
    );
  }

  Widget _connector({required bool isDone}) => Expanded(
    child: Container(
      height: 2,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      color: isDone ? AppColors.primary : AppColors.border,
    ),
  );
}
