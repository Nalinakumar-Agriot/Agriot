import 'package:flutter/material.dart';
import '../../model/dashboard_data.dart';

class MandiPriceSection extends StatelessWidget {
  final DashboardData data;
  const MandiPriceSection({super.key, required this.data});

  @override
  Widget build(BuildContext context) => Container(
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
        Row(
          children: [
            Container(
              width: 5,
              height: 20,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF0E7FB8), Color(0xFF0A5C86)],
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0E7FB8).withValues(alpha: 0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              // child: const Icon(Icons.store_outlined, size: 21, color: Colors.white),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Market Price',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF12172B),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0x1F0E7FB8),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${data.mandiPrices.length} Markets',
                style: const TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0A5C86),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (data.mandiPrices.isNotEmpty)
          ...data.mandiPrices.take(5).map((p) => _buildPriceRow(p)),
      ],
    ),
  );

  Widget _buildPriceRow(DashboardMandiPrice price) => Container(
    margin: const EdgeInsets.only(bottom: 6),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    decoration: BoxDecoration(
      color: const Color(0xFFF7F8FC),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                price.crop,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF12172B),
                ),
              ),
              Text(
                price.name,
                style: const TextStyle(fontSize: 10, color: Color(0xFF8790B3)),
              ),
            ],
          ),
        ),
        Text(
          '₹${price.amount.toStringAsFixed(0)}',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0A6E4C),
          ),
        ),
      ],
    ),
  );
}
