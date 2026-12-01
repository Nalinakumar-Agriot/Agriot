import 'package:flutter/material.dart';
import '../../model/dashboard_data.dart';

class WorkforceSection extends StatelessWidget {
  final DashboardData data;
  const WorkforceSection({super.key, required this.data});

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
        const Text(
          'Workforce Snapshot',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF12172B),
          ),
        ),
        const SizedBox(height: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${data.attendancePct.toStringAsFixed(0)}%',
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF12172B),
              ),
            ),
            const Text(
              'Attendance Today',
              style: TextStyle(fontSize: 11, color: Color(0xFF8790B3)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildWorkforceStat(
                'Total',
                '${data.totalStaff}',
                const Color(0xFF64748B),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildWorkforceStat(
                'Present',
                '${data.presentToday}',
                const Color(0xFF0E7FB8),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildWorkforceStat(
                'Absent',
                '${data.absentToday}',
                const Color(0xFFE18B1F),
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _buildWorkforceStat(String label, String value, Color color) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFF7F8FC),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF12172B),
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 11, color: Color(0xFF8790B3)),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );
}
