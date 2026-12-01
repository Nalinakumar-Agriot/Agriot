import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class PageLoading extends StatelessWidget {
  const PageLoading({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Lottie.asset('assets/lottie/plant.json', height: 120, width: 120),
  );
}
