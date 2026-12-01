import 'package:flutter/material.dart';
import '../../model/dashboard_data.dart';

class HeroSection extends StatelessWidget {
  final DashboardData data;
  const HeroSection({super.key, required this.data});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFF12172B), Color(0xFF1C2444), Color(0xFF232B52)],
            stops: [0, 0.55, 1],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF12172B).withValues(alpha: 0.4),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -60,
              top: -60,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF0F9D6C).withValues(alpha: 0.35),
                      const Color(0xFF0F9D6C).withValues(alpha: 0),
                    ],
                    stops: const [0, 0.7],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 30,
              bottom: -90,
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF4338CA).withValues(alpha: 0.30),
                      const Color(0xFF4338CA).withValues(alpha: 0),
                    ],
                    stops: const [0, 0.7],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'TOTAL BUSINESS VALUE',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFE5EAFF),
                      letterSpacing: 0.9,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '₹${_formatCurrency(data.totalBusinessValue)}',
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: -0.6,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      _buildMiniStat(
                        'Net Profit',
                        '₹${_formatCurrency(data.netProfit)}',
                        data.netProfit >= 0
                            ? const Color(0xFF0F9D6C)
                            : const Color(0xFFD1436B),
                      ),
                      const SizedBox(width: 12),
                      _buildMiniStat(
                        'Inventory',
                        '₹${_formatCurrency(data.inventoryValue)}',
                        Colors.white,
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      _buildMiniStat(
                        'Receivables',
                        '₹${_formatCurrency(data.receivables)}',
                        Colors.white,
                      ),
                      const SizedBox(width: 12),
                      _buildMiniStat(
                        'Payables',
                        '₹${_formatCurrency(data.payables)}',
                        Colors.white,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _buildMiniStat(String label, String value, Color valueColor) =>
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: Color(0xFFC7CBE8),
              ),
            ),
            // const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: valueColor,
              ),
            ),
          ],
        ),
      );

  static String _formatCurrency(double value) {
    if (value >= 10000000) {
      return '${(value / 10000000).toStringAsFixed(2)}Cr';
    } else if (value >= 100000) {
      return '${(value / 100000).toStringAsFixed(2)}L';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}K';
    }
    return value.toStringAsFixed(0);
  }
}
