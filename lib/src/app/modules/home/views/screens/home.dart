import 'package:argiot/src/app/widgets/svg_icons.dart';
import 'package:argiot/src/core/app_style.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/app_colors.dart';
import '../../controller/bottombar_controller.dart';
import '../widgets/profile_appbar.dart';
import '../widgets/side_menu.dart';
import '../../../../widgets/app_exit_guard.dart';

class Home extends GetView<BottomBarContoller> {
  const Home({super.key});

  @override
  Widget build(BuildContext context) => AppExitGuard(
    child: Scaffold(
      backgroundColor: AppColors.background,
      appBar: ProfileAppBar(),
      drawer: const SideMenu(),
      body: SafeArea(
        child: PageView.builder(
          controller: controller.pageController,
          itemCount: controller.pages.length,
          itemBuilder: (context, index) => controller.pages[index].screen,
          onPageChanged: (index) {
            controller.selectedIndex.value = index;
          },
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        color: AppColors.background,
        padding: EdgeInsets.zero,
        elevation: 0,
        height: 70,
        child: Obx(
          () => Container(
            // 1. Premium Floating Look: Adds margins to lift it off the edges
            margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
            padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 5),
            decoration: AppStyle.decoration.copyWith(
              // Blends nicely with dark or light modes
              color: Get.theme.colorScheme.surface.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(controller.pages.length, (index) {
                bool isSelected = controller.selectedIndex.value == index;
                return Expanded(
                  child: InkWell(
                    onTap: () {
                      controller.selectedIndex.value = index;
                      controller.pageController.jumpToPage(index);
                    },
                    // Removes the harsh default ink splashes for a cleaner feel
                    splashColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                    child: Center(
                      // 3. Smooth Animation: Smoothly transitions the active pill state
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 350),
                        curve: Curves
                            .easeInOutBack, // Micro-spring effect for a premium app feel
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          // 4. Colorful Premium Look: Linear Gradient for the selected item
                          gradient: isSelected
                              ? LinearGradient(
                                  colors: [
                                    Get.theme.colorScheme.primary,
                                    Get.theme.colorScheme.primary.withAlpha(
                                      200,
                                    ),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                )
                              : null,
                          borderRadius: BorderRadius.circular(12),
                          // Neon ambient glow beneath the active icon
                          boxShadow: [
                            BoxShadow(
                              color: Get.theme.colorScheme.primary.withValues(
                                alpha: isSelected ? 0.3 : 0,
                              ),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: SvgIcons(
                          controller.pages[index].icon,
                          // High-contrast white for selected, subtle muted color for unselected
                          color: isSelected
                              ? Colors.white
                              : Get.theme.colorScheme.onSurfaceVariant
                                    .withValues(alpha: 0.6),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    ),
  );
}
