import 'package:argiot/src/core/app_colors.dart';
import 'package:argiot/src/core/app_text_theme.dart';
import 'package:flutter/material.dart';

class StartButton extends StatelessWidget {
  final VoidCallback onPressed;

  const StartButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) => ElevatedButton(
    onPressed: onPressed,
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 0,
    ),
    child: const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text("Let's Start!", style: AppTextTheme.button),
        SizedBox(width: 6),
        Icon(Icons.arrow_forward_rounded, size: 18),
      ],
    ),
  );
}
