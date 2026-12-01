import 'package:argiot/src/app/modules/auth/controller/walkthrough_controller.dart';
import 'package:argiot/src/app/modules/auth/view/widgets/walkthrough_card.dart';
import 'package:argiot/src/app/modules/auth/view/widgets/next_button.dart';
import 'package:argiot/src/app/modules/auth/view/widgets/progress_dots.dart';
import 'package:argiot/src/app/modules/auth/view/widgets/start_button.dart';
import 'package:argiot/src/core/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class WalkthroughPage extends GetView<WalkthroughController> {
  const WalkthroughPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    body: Stack(
      children: [
        _buildBackgroundDecorations(),
        SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 30),
              Expanded(
                child: PageView.builder(
                  controller: controller.pageController,
                  onPageChanged: controller.onPageChanged,
                  itemCount: controller.pages.length,
                  itemBuilder: (context, index) {
                    final page = controller.pages[index];
                    return WalkthroughCard(
                      imagePath: page.imagePath,
                      title: page.title,
                      description: page.description,
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 42, left: 24, right: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ProgressDots(controller: controller),
                    Obx(
                      () =>
                          controller.currentPage.value <
                              controller.pages.length - 1
                          ? NextButton(onPressed: controller.navigateToNextPage)
                          : StartButton(onPressed: controller.navigateToLogin),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _buildBackgroundDecorations() => Stack(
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
                AppColors.primary.withAlpha(100),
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
                const Color(0xFF81C784).withAlpha(100),
                const Color(0xFF81C784).withAlpha(0),
              ],
            ),
          ),
        ),
      ),
      Positioned(
        right: -50,
        bottom: -50,
        child: Container(
          width: 250,
          height: 250,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                const Color(0xFFFFD54F).withAlpha(80),
                const Color(0xFFFFD54F).withAlpha(0),
              ],
            ),
          ),
        ),
      ),
      Positioned(
        left: -50,
        bottom: 100,
        child: Container(
          width: 200,
          height: 200,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                const Color(0xFF4DD0E1).withAlpha(80),
                const Color(0xFF4DD0E1).withAlpha(0),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}
