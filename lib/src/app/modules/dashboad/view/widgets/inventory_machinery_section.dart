import 'package:flutter/material.dart';
import '../../model/dashboard_data.dart';

class InventoryMachinerySection extends StatelessWidget {
  final DashboardData data;
  const InventoryMachinerySection({super.key, required this.data});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      _buildInventory(),
      const SizedBox(height: 12),
      _buildMachinery(),
    ],
  );

  Widget _buildInventory() => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: const [
        BoxShadow(
          color: Color(0x2E141432),
          blurRadius: 18,
          spreadRadius: -10,
          offset: Offset(0, 6),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Inventory & Stock Value',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF12172B),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (data.inventoryItems.isNotEmpty)
          ...data.inventoryItems.take(3).map((item) => _buildStockRow(item)),
      ],
    ),
  );

  Widget _buildStockRow(DashboardInventoryItem item) => Container(
    margin: const EdgeInsets.only(bottom: 6),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    decoration: BoxDecoration(
      color: const Color(0xFFF8F9FD),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.name,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF12172B),
                ),
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                '${item.quantity.toStringAsFixed(0)} ${item.unit}',
                style: const TextStyle(fontSize: 10, color: Color(0xFF8790B3)),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: item.isLow
                ? const Color(0x1FD1436B)
                : const Color(0x1F0F9D6C),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            item.isLow ? 'Low' : 'OK',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: item.isLow
                  ? const Color(0xFF9C2E4F)
                  : const Color(0xFF0A6E4C),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _buildMachinery() => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: const [
        BoxShadow(
          color: Color(0x2E141432),
          blurRadius: 18,
          spreadRadius: -10,
          offset: Offset(0, 6),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Machinery & Maintenance Status',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF12172B),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (data.fleetItems.isNotEmpty)
          ...data.fleetItems
              .take(3)
              .map(
                (item) => _buildMachineRow(
                  item.name,
                  '${item.category} · ${item.location}',
                  item.statusLabel,
                  item.badgeClass == 'ok',
                ),
              ),
      ],
    ),
  );

  Widget _buildMachineRow(
    String name,
    String meta,
    String status,
    bool isOk,
  ) => Container(
    margin: const EdgeInsets.only(bottom: 6),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    decoration: BoxDecoration(
      color: const Color(0xFFF8F9FD),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isOk
                  ? [const Color(0xFF0F9D6C), const Color(0xFF0A6E4C)]
                  : [const Color(0xFFD1436B), const Color(0xFF9C2E4F)],
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.agriculture_outlined,
            size: 17,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF12172B),
                ),
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                meta,
                style: const TextStyle(fontSize: 10, color: Color(0xFF8790B3)),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: isOk ? const Color(0x1F0F9D6C) : const Color(0x1FD1436B),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            status,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: isOk ? const Color(0xFF0A6E4C) : const Color(0xFF9C2E4F),
            ),
          ),
        ),
      ],
    ),
  );
}
