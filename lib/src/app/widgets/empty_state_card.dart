import 'package:argiot/src/app/routes/app_routes.dart';
import 'package:argiot/src/core/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EmptyStateCard extends StatelessWidget {
  final String screenName;

  final String desctiption;

  final String actionName;

  final void Function()? onPressed;
 final IconData icon;
  const EmptyStateCard({
    super.key,
    required this.screenName,
    required this.desctiption,
    required this.actionName,
    this.onPressed,
    required  this.icon,
  });

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(top: 80),
    padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
    // decoration: AppStyle.decoration,
    child: Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: AppColors.disable,
            shape: BoxShape.circle,
          ),
          child:   Icon(icon, size: 36, color: Colors.white),
        ),
        const SizedBox(height: 16),
        Text(
          screenName,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          desctiption,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
        ),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: onPressed ?? () => Get.toNamed(Routes.newSales),
          icon: const Icon(Icons.add, color: Colors.white, size: 18),
          label: Text(
            actionName,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ],
    ),
  );
}
