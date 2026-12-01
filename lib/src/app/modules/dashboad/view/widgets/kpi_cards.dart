import 'package:flutter/material.dart';
import '../../model/dashboard_data.dart';

class KpiCards extends StatelessWidget {
  final DashboardData data;
  const KpiCards({super.key, required this.data});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: _KpiCard(
          label: 'Total Farms',
          // Website-style usage gauge: acres used / package acre limit (75/100).
          value: "${data.totalFarms}",
          sub: '${data.totalAcres.toStringAsFixed(1)} acres',
          color: const Color(0xFF0F9D6C),
          icon: Icons.foundation_outlined,
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: _KpiCard(
          label: 'Active Crops',
          value: '${data.activeCrops}',
          sub: '${data.harvestedCrops} harvested',
          color: const Color(0xFF4338CA),
          icon: Icons.eco_outlined,
        ),
      ),
    ],
  );
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final String sub;
  final Color color;
  final IconData icon;

  const _KpiCard({
    required this.label,
    required this.value,
    required this.sub,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(12),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [color, color.withValues(alpha: 0.8)],
      ),
      boxShadow: [
        BoxShadow(
          color: color.withValues(alpha: 0.3),
          blurRadius: 12,
          offset: const Offset(0, 6),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label.toUpperCase(),
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  letterSpacing: 0.8,
                ),
              ),
            ),
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 17, color: Colors.white),
            ),
          ],
        ),

        // const SizedBox(height: 1),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          sub,
          style: TextStyle(
            fontSize: 11,
            color: Colors.white.withValues(alpha: 0.85),
          ),
        ),
      ],
    ),
  );
}

class SecondaryKpiCards extends StatelessWidget {
  final DashboardData data;
  const SecondaryKpiCards({super.key, required this.data});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: _KpiCard(
          label: 'Pending Tasks',
          value: '${data.pendingTasks}',
          sub: '${data.completedTasks}/${data.totalTasks} completed',
          color: const Color(0xFFE18B1F),
          icon: Icons.task_alt_outlined,
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: _KpiCard(
          label: 'Employees',
          value: '${data.totalStaff}',
          sub: '${data.presentToday} present today',
          color: const Color(0xFF0E7FB8),
          icon: Icons.people_outline,
        ),
      ),
    ],
  );
}
