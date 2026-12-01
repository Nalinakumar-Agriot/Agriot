import 'package:flutter/material.dart';
import '../../../../../core/app_colors.dart';

/// Neutral pulsing placeholder shown while a dashboard section's data loads.
class SectionSkeleton extends StatefulWidget {
  final double height;
  const SectionSkeleton({super.key, this.height = 160});

  @override
  State<SectionSkeleton> createState() => _SectionSkeletonState();
}

class _SectionSkeletonState extends State<SectionSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: Tween<double>(begin: 0.55, end: 1).animate(
      CurvedAnimation(parent: _pulse, curve: Curves.easeInOut),
    ),
    child: Container(
      width: double.infinity,
      height: widget.height,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _SkeletonBar(width: 120, height: 12),
          _SkeletonBar(width: 180, height: 24),
          _SkeletonBar(width: double.infinity, height: 10),
        ],
      ),
    ),
  );
}

class _SkeletonBar extends StatelessWidget {
  final double width;
  final double height;
  const _SkeletonBar({required this.width, required this.height});

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(6),
    ),
  );
}
