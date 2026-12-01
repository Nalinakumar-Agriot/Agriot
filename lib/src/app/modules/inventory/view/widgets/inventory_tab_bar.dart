import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/app_colors.dart';
import '../../controller/inventory_controller.dart';

/// Website nav pills: Warehouse Stock / Machinery & Tools / Harvest Produce.
class InventoryTabBar extends GetView<InventoryController> {
  const InventoryTabBar({super.key});

  @override
  Widget build(BuildContext context) => Obx(() {
    final selected = controller.selectedTab.value;
    return Container(
      height: 45,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _TabItem(
              icon: Icons.warehouse_outlined,
              title: 'Warehouse',
              index: 0,
              isSelected: selected == 0,
              onTap: () => controller.changeTab(0),
            ),
            _TabItem(
              icon: Icons.local_shipping_outlined,
              title: 'Machinery / Tools',
              index: 1,
              isSelected: selected == 1,
              onTap: () => controller.changeTab(1),
            ),
            _TabItem(
              icon: Icons.agriculture_outlined,
              title: 'Harvest Stock',
              index: 2,
              isSelected: selected == 2,
              onTap: () => controller.changeTab(2),
            ),
          ],
        ),
      ),
    );
  });
}

class _TabItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final int index;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabItem({
    required this.icon,
    required this.title,
    required this.index,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 13,
              color: isSelected ? Colors.white : AppColors.textSecondary,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
