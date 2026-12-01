import 'package:flutter/material.dart';

import 'package:argiot/src/core/app_colors.dart';

/// Soft gradient blobs behind the registration form.
class RegistrationBackgroundDecorations extends StatelessWidget {
  const RegistrationBackgroundDecorations({super.key});

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned(
        top: -100,
        left: -100,
        child: Container(
          width: 350,
          height: 350,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                AppColors.primary.withAlpha(180),
                AppColors.primary.withAlpha(0),
              ],
            ),
          ),
        ),
      ),
      Positioned(
        right: -150,
        top: -50,
        child: Container(
          width: 400,
          height: 400,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                const Color(0xFFE8F5E9).withAlpha(200),
                const Color(0xFFE8F5E9).withAlpha(0),
              ],
            ),
          ),
        ),
      ),
      Positioned(
        right: -80,
        bottom: -80,
        child: Container(
          width: 250,
          height: 250,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                AppColors.primary.withAlpha(120),
                AppColors.primary.withAlpha(0),
              ],
            ),
          ),
        ),
      ),
      Positioned(
        left: -80,
        bottom: 100,
        child: Container(
          width: 200,
          height: 200,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                AppColors.primary.withAlpha(120),
                AppColors.primary.withAlpha(0),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}
