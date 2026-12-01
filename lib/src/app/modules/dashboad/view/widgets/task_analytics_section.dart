import 'package:flutter/material.dart';
import '../../model/dashboard_data.dart';

class TaskAnalyticsSection extends StatelessWidget {
  final DashboardData data;
  const TaskAnalyticsSection({super.key, required this.data});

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
                  colors: [Color(0xFF4338CA), Color(0xFF2D2A8C)],
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF4338CA).withValues(alpha: 0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              // child: const Icon(Icons.task_alt_outlined, size: 21, color: Colors.white),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Task Analytics',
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
                color: const Color(0x1F4338CA),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Total: ${data.totalTasks}',
                style: const TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2D2A8C),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _buildTaskDonut()),
            const SizedBox(width: 12),
            Expanded(child: _buildTaskLegend()),
          ],
        ),
        if (data.taskCategories.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Text(
            'By Category',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF12172B),
            ),
          ),
          const SizedBox(height: 8),
          ...data.taskCategories.asMap().entries.map(
            (entry) => _buildCategoryRow(entry.value, entry.key),
          ),
        ],
      ],
    ),
  );

  Widget _buildTaskDonut() {
    final total = data.totalTasks.toDouble();
    final completed = data.completedTasks.toDouble();

    return Column(
      children: [
        SizedBox(
          width: 100,
          height: 100,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 100,
                height: 100,
                child: CircularProgressIndicator(
                  value: total > 0 ? completed / total : 0,
                  strokeWidth: 12,
                  backgroundColor: const Color(
                    0xFF0F9D6C,
                  ).withValues(alpha: 0.15),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFF0F9D6C),
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${data.completedTasks}',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF12172B),
                    ),
                  ),
                  const Text(
                    'Done',
                    style: TextStyle(fontSize: 10, color: Color(0xFF8790B3)),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${data.totalTasks} total tasks',
          style: const TextStyle(fontSize: 11, color: Color(0xFF8790B3)),
        ),
      ],
    );
  }

  Widget _buildTaskLegend() => Column(
    children: [
      _buildLegendItem(
        'Pending',
        data.pendingTasks,
        data.totalTasks,
        const Color(0xFFE18B1F),
      ),
      const SizedBox(height: 6),
      _buildLegendItem(
        'In Progress',
        data.inProgressTasks,
        data.totalTasks,
        const Color(0xFF4338CA),
      ),
      const SizedBox(height: 6),
      _buildLegendItem(
        'Completed',
        data.completedTasks,
        data.totalTasks,
        const Color(0xFF0F9D6C),
      ),
    ],
  );

  Widget _buildLegendItem(String label, int count, int total, Color color) {
    final pct = total > 0 ? (count / total * 100) : 0.0;
    return Container(
      margin: const EdgeInsets.only(bottom: 5),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8FC),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF12172B),
              ),
            ),
          ),
          Text(
            '$count',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF12172B),
            ),
          ),
          Text(
            ' ${pct.toStringAsFixed(0)}%',
            style: const TextStyle(fontSize: 10, color: Color(0xFF8790B3)),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryRow(DashboardTaskCategory cat, int index) {
    final colors = [
      const Color(0xFF4338CA),
      const Color(0xFFE18B1F),
      const Color(0xFF0F9D6C),
      const Color(0xFFD1436B),
      const Color(0xFF7C3AED),
    ];
    final color = colors[index % colors.length];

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
                  '${cat.count} tasks',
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
}
