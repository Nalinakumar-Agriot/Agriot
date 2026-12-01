import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import '../../core/app_colors.dart';

class Loading extends StatelessWidget {
  final double size;
  final Color? color;

  const Loading({super.key, this.size = 40, this.color});

  @override
  Widget build(BuildContext context) => Center(
      child: LoadingAnimationWidget.fourRotatingDots(
        color: color ?? AppColors.primary,
        size: size,
      ),
    );
}
