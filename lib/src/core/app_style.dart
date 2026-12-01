import 'package:argiot/src/core/app_colors.dart';
import 'package:flutter/material.dart';

class AppStyle {
  static const double iconSize = 32;
  static const double iconSize2 = 25;
  static const double iconSize3 = 15;
  static const double borderRadiusBox = 10;
  static const double borderRadiusClip = 5;
  static const double borderRadiusBottom = 50;

  static const double borderRadiusCard = 14;
  static const double borderRadiusChip = 20;
  static const double borderRadiusInput = 12;
  static const double borderRadiusButton = 14;

  static const double widgetsGap = 10;
  static const double listGap = 10;
  static const double sectionGap = 16;
  static const double cardPadding = 12;
  static const double screenPadding = 16;

  static const List<BoxShadow> boxShadow = [
    BoxShadow(
      color: Color.fromRGBO(0, 0, 0, 0.1),
      blurRadius: 3,
      spreadRadius: 0,
      offset: Offset(0, 1),
    ),
    BoxShadow(
      color: Color.fromRGBO(0, 0, 0, 0.06),
      blurRadius: 2,
      spreadRadius: 0,
      offset: Offset(0, 1),
    ),
  ];

  static const List<BoxShadow> modernShadow = [
    BoxShadow(
      color: Color.fromRGBO(0, 0, 0, 0.04),
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
  ];

  static BoxDecoration decoration = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: AppColors.border),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.02),
        blurRadius: 6,
        offset: const Offset(0, 1),
      ),
    ],
  );
  static const BoxDecoration modernCard = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.all(Radius.circular(borderRadiusCard)),
    boxShadow: AppStyle.modernShadow,
  );

  static BoxDecoration inputDecoration = const BoxDecoration(
    borderRadius: BorderRadius.all(Radius.circular(borderRadiusBox)),
  );
}
