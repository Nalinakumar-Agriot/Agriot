import 'package:argiot/src/core/app_colors.dart';
import 'package:flutter/material.dart';
import '../service/utils/utils.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? titleText;
  final Widget? title;
  final List<Widget>? actions;
  final bool showBackButton;
  final bool centerTitle;
  final PreferredSizeWidget? bottom;
  final Color? backgroundColor;
  final double? scrolledUnderElevation;

  const CustomAppBar({
    super.key,
    this.titleText,
    this.title,
    this.actions,
    this.showBackButton = true,
    this.centerTitle = false,
    this.bottom,
    this.backgroundColor,
    this.scrolledUnderElevation,
  });

  @override
  Widget build(BuildContext context) => AppBar(
    title: title ?? Text(capitalizeFirstLetter(titleText ?? "")),
    backgroundColor: backgroundColor ?? AppColors.background,
    centerTitle: centerTitle,
    actions: actions,
    bottom: bottom,
    scrolledUnderElevation: scrolledUnderElevation,
    leading: (showBackButton && Navigator.of(context).canPop())
        ? IconButton(
            icon: const Icon(Icons.arrow_back_ios_new),
            onPressed: () => Navigator.of(context).pop(),
          )
        : null,
  );

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0));
}
