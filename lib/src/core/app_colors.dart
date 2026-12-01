import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color.fromARGB(255, 246, 149, 64);

  static const Color background = Color(0xFFF8F9FF);
  static const Color primaryLight = Color.fromARGB(223, 229, 235, 209);
  static const Color secondary = Color.fromARGB(255, 243, 224, 186);
  static const Color highlight = Color.fromARGB(255, 49, 45, 75);
  static const Color tertiary = Color(0xFFFFC107);
  static const Color danger = Color(0xFFE53935);
  static const Color error = Color(0xFFE53935);
  static const Color success = Color(0xFF4CAF50);
  static const Color green = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color info = Color(0xFF2196F3);
  static const Color card = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color border = Color(0xFFE5E7EB);
  static const Color shadow = Color(0x26000000);
  static const Color shadowSoft = Color(0x08000000);
  static const Color disable = Color(0xFF9CA3AF);
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color transparent = Colors.transparent;

  // Additional colors used across screens (replacing static color variables)
  static const Color surface = Color(0xFFF1F5F9);
  static const Color trackInactive = Color(0xFFE2E8F0);
  static const Color cyan = Color(0xFF06B6D4);
  static const Color indigo = Color(0xFF6366F1);
  static const Color purple = Color(0xFF8B5CF6);
  static const Color slate = Color(0xFF64748B);
  static const Color heading = Color(0xFF0F172A);
  static const Color slateMid = Color(0xFF475569);
  static const Color deepGreen = Color(0xFF1B4332);
  static const Color darkGreen = Color(0xFF2D6A4F);
  static const Color midGreen = Color(0xFF40916C);

  /// Distinct stroke/fill colors used to tell sibling crop boundary
  /// polygons apart on the maps.
  static const List<Color> cropPalette = <Color>[
    Color(0xFFFF9800), // orange
    Color(0xFF8B5CF6), // purple
    Color(0xFF06B6D4), // cyan
    Color(0xFFEC4899), // pink
    Color(0xFF6366F1), // indigo
    Color(0xFF14B8A6), // teal
    Color(0xFFF59E0B), // amber
    Color(0xFFEF4444), // red
  ];

  static   Color taskStatusColor(String status) {
    switch (status) {
      case 'Completed':
        return const Color(0xFF22C55E);
      case 'In Progress':
        return const Color(0xFF3B82F6);
      case 'Scheduled':
        return const Color(0xFF06B6D4);
      case 'Pending':
      default:
        return const Color(0xFFFFC107);
    }
  }
static Color demandColor(String level) {
    switch (level.toLowerCase()) {
      case 'high':
        return const Color(0xFFEF4444);
      case 'medium':
        return const Color(0xFFF59E0B);
      case 'low':
        return const Color(0xFF22C55E);
      default:
        return const Color(0xFF6B7280);
    }
  }
}
