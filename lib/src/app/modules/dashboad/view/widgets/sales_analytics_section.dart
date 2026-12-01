import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../../../core/app_colors.dart';
import '../../model/dashboard_data.dart';

class SalesAnalyticsSection extends StatelessWidget {
  final DashboardData data;
  const SalesAnalyticsSection({super.key, required this.data});

  static const List<Color> _palette = [
    Color(0xFF0F9D6C),
    Color(0xFF4338CA),
    Color(0xFFE18B1F),
    Color(0xFF0E7FB8),
    Color(0xFFD1436B),
    Color(0xFF0A6E4C),
    Color(0xFF7C3AED),
    Color(0xFF2D6CDF),
  ];

  List<DashboardSalesCategory> get _categories =>
      data.salesCategories.isNotEmpty ? data.salesCategories : [];

  @override
  Widget build(BuildContext context) {
    final categories = _categories;

    return Container(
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
                    colors: [Color(0xFF0F9D6C), Color(0xFF0A6E4C)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0F9D6C).withValues(alpha: 0.25),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Sales Analytics',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF12172B),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0x1F0F9D6C),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Total: ₹${_formatAmount(data.totalSales)}',
                  style: const TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0A6E4C),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildDonutChart(categories),
          const SizedBox(height: 8),
          ...categories.asMap().entries.map(
            (entry) => _buildLegendRow(entry.value, entry.key),
          ),
        ],
      ),
    );
  }

  Widget _buildDonutChart(List<DashboardSalesCategory> categories) {
    final amountTotal = categories.fold<double>(
      0,
      (sum, cat) => sum + cat.amount,
    );
    final useAmounts = amountTotal > 0;

    return SizedBox(
      height: 190,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sectionsSpace: 3,
              centerSpaceRadius: 58,
              centerSpaceColor: Colors.white,
              sections: [
                for (var i = 0; i < categories.length; i++)
                  PieChartSectionData(
                    value: useAmounts
                        ? categories[i].amount
                        : (categories[i].pct > 0 ? categories[i].pct : 1),
                    color: _palette[i % _palette.length],
                    radius: 34,
                    showTitle: false,
                    borderSide: const BorderSide(color: Colors.white, width: 2),
                  ),
              ],
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '₹${_formatAmount(data.totalSales)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF12172B),
                ),
              ),
              const Text(
                'Total',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendRow(DashboardSalesCategory cat, int index) {
    final color = _palette[index % _palette.length];

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FD),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cat.name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF12172B),
                  ),
                ),
                Text(
                  '₹${_formatAmount(cat.amount)}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF8790B3),
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${cat.pct.toStringAsFixed(1)}%',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 56,
            child: LinearProgressIndicator(
              value: cat.pct / 100,
              backgroundColor: const Color(0xFFEEF0F6),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  static String _formatAmount(double value) {
    if (value >= 10000000) return '${(value / 10000000).toStringAsFixed(2)}Cr';
    if (value >= 100000) return '${(value / 100000).toStringAsFixed(2)}L';
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}K';
    return value.toStringAsFixed(0);
  }
}
