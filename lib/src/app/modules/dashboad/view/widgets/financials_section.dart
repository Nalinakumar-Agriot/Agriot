import 'package:flutter/material.dart';
import '../../model/dashboard_data.dart';

class FinancialsSection extends StatelessWidget {
  final DashboardData data;
  const FinancialsSection({super.key, required this.data});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      _buildPayrollSection(),
      const SizedBox(height: 12),
      _buildRecentOrders(),
    ],
  );

  Widget _buildPayrollSection() => Container(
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
                'Labour Payroll & Attendance',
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
        const SizedBox(height: 10),
        Row(
          children: [
            _buildPayrollStat(
              'Total',
              '₹${_fmt(data.monthlyPayrollTotal)}',
              const Color(0xFF12172B),
            ),
            const SizedBox(width: 8),
            _buildPayrollStat(
              'Paid',
              '₹${_fmt(data.payrollPaid)}',
              const Color(0xFF0F9D6C),
            ),
            const SizedBox(width: 8),
            _buildPayrollStat(
              'Pending',
              '₹${_fmt(data.payrollPending)}',
              const Color(0xFFD1436B),
            ),
            const SizedBox(width: 8),
            _buildPayrollStat(
              'Attendance',
              '${data.presentToday}/${data.totalStaff}',
              const Color(0xFF4338CA),
            ),
          ],
        ),
        if (data.payrollByRole.isNotEmpty) ...[
          const SizedBox(height: 12),
          const Text(
            'PAYROLL BY ROLE',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Color(0xFF8790B3),
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),
          ...data.payrollByRole.take(4).map((role) => _buildRoleRow(role)),
        ],
        const SizedBox(height: 8),
        const Divider(color: Color(0xFFE2E8F0)),
        const SizedBox(height: 8),
        const Text(
          'Attendance Breakdown',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Color(0xFF12172B),
          ),
        ),
        const SizedBox(height: 12),
        _buildAttendanceBreakdown(),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Next payroll run',
              style: TextStyle(fontSize: 12, color: Color(0xFF8790B3)),
            ),
            Text(
              _getNextPayrollDate(),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF12172B),
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _buildPayrollStat(String label, String value, Color color) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FD),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Color(0xFF8790B3),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _buildRoleRow(DashboardPayrollRole role) => Container(
    margin: const EdgeInsets.only(bottom: 6),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: BoxDecoration(
      color: const Color(0xFFF8F9FD),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                role.roleName,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF12172B),
                ),
              ),
              Text(
                '${role.workerCount} workers · ${role.presentCount} present',
                style: const TextStyle(fontSize: 10, color: Color(0xFF8790B3)),
              ),
            ],
          ),
        ),
        Text(
          role.totalFmt,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Color(0xFF12172B),
          ),
        ),
      ],
    ),
  );

  Widget _buildAttendanceBreakdown() => Row(
    children: [
      Expanded(
        child: _buildAttendanceItem(
          'Present',
          data.presentToday,
          data.totalStaff,
          const Color(0xFF0F9D6C),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: _buildAttendanceItem(
          'On Leave',
          data.leaveToday,
          data.totalStaff,
          const Color(0xFFE18B1F),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: _buildAttendanceItem(
          'Absent',
          data.absentToday,
          data.totalStaff,
          const Color(0xFFD1436B),
        ),
      ),
    ],
  );

  Widget _buildAttendanceItem(String label, int count, int total, Color color) {
    final pct = total > 0 ? (count / total * 100) : 0.0;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FD),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$count',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF12172B),
            ),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 10, color: Color(0xFF8790B3)),
          ),
          Text(
            '${pct.toStringAsFixed(0)}%',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentOrders() => Container(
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
          children: [
            Icon(
              Icons.shopping_cart_outlined,
              size: 20,
              color: Color(0xFF0F9D6C),
            ),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Live Sales & Recent Orders',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF12172B),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            // Container(
            //   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            //   decoration: BoxDecoration(
            //     color: const Color(0x1F4338CA),
            //     borderRadius: BorderRadius.circular(20),
            //   ),
            //   child: const Text(
            //     'View All Orders',
            //     style: TextStyle(
            //       fontSize: 10,
            //       fontWeight: FontWeight.w700,
            //       color: Color(0xFF2D2A8C),
            //     ),
            //   ),
            // ),
          ],
        ),
        const SizedBox(height: 12),
        if (data.recentOrders.isNotEmpty)
          ...data.recentOrders.take(3).map((order) => _buildOrderRow(order))
        else
          _buildDefaultOrderRow(),
      ],
    ),
  );

  Widget _buildOrderRow(DashboardRecentOrder order) => Container(
    margin: const EdgeInsets.only(bottom: 6),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: BoxDecoration(
      color: const Color(0xFFF8F9FD),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: const Color(0xFF0F9D6C).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(
            Icons.shopping_cart_outlined,
            size: 16,
            color: Color(0xFF0F9D6C),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                order.title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF12172B),
                ),
                overflow: TextOverflow.ellipsis,
              ),
              if (order.buyer.isNotEmpty)
                Text(
                  order.buyer,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF8790B3),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              order.amountFmt,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0F9D6C),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: order.badgeClass == 'ok'
                    ? const Color(0xFF0F9D6C).withValues(alpha: 0.1)
                    : const Color(0xFFE18B1F).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                order.status,
                style: TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.w600,
                  color: order.badgeClass == 'ok'
                      ? const Color(0xFF0F9D6C)
                      : const Color(0xFFE18B1F),
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _buildDefaultOrderRow() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
    decoration: BoxDecoration(
      color: const Color(0xFFF8F9FD),
      borderRadius: BorderRadius.circular(8),
    ),
    child: const Center(
      child: Text(
        'No recent sales found',
        style: TextStyle(fontSize: 12, color: Color(0xFF8790B3)),
      ),
    ),
  );

  static String _fmt(double v) {
    if (v >= 10000000) return '${(v / 10000000).toStringAsFixed(1)}Cr';
    if (v >= 100000) return '${(v / 100000).toStringAsFixed(1)}L';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
    return v.toStringAsFixed(0);
  }

  String _getNextPayrollDate() {
    final now = DateTime.now();
    final nextMonth = DateTime(now.year, now.month + 1, 0);
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[nextMonth.month - 1]} ${nextMonth.day}, ${nextMonth.year}';
  }
}
