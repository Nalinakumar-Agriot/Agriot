import 'package:argiot/src/app/modules/auth/controller/walkthrough_controller.dart';
import 'package:argiot/src/core/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProgressDots extends StatelessWidget {
  final WalkthroughController controller;

  const ProgressDots({super.key, required this.controller});

  @override
  Widget build(BuildContext context) => Obx(
    () => Row(
      children: List.generate(
        controller.pages.length,
        (index) => AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: controller.currentPage.value == index ? 24 : 8,
          height: 8,
          margin: const EdgeInsets.only(right: 6),
          decoration: BoxDecoration(
            color: controller.currentPage.value == index
                ? AppColors.primary
                : AppColors.border,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    ),
  );
}
