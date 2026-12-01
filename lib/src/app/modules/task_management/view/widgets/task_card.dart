import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/app_colors.dart';
import '../../../../../core/app_style.dart';
import '../../../../routes/app_routes.dart';
import '../../model/task_model.dart';

class TaskCard extends StatelessWidget {
  final TaskModel task;
  final VoidCallback onDelete;
  final VoidCallback? onEdit;
  final void Function(int taskId, String status)? onStatusUpdate;

  const TaskCard({
    super.key,
    required this.task,
    required this.onDelete,
    this.onEdit,
    this.onStatusUpdate,
  });

  String get _assignedWorkerLabel {
    if (task.assignedWorkersNames?.isNotEmpty == true) {
      return task.assignedWorkersNames!.join(', ');
    }
    if (task.assignedWorkerName?.isNotEmpty == true) {
      return task.assignedWorkerName!;
    }
    return 'Unassigned';
  }

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () =>
        Get.toNamed(Routes.taskDetail, arguments: int.tryParse(task.id) ?? 0),
    child: Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: AppStyle.decoration,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
                if (task.description.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    task.description,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6B7280),
                      height: 1.4,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 2),
              ],
            ),
            Row(
              spacing: 12,

              children: [
                if (task.farmName.isNotEmpty)
                  Expanded(
                    child: _buildMetaIcon(
                      Icons.location_on_outlined,
                      task.farmName,
                    ),
                  ),
                if (task.cropName != null && task.cropName!.isNotEmpty)
                  _buildMetaIcon(Icons.eco_outlined, task.cropName!),
                // _buildMetaIcon(
                //   Icons.calendar_month,
                //   _formatDate(
                //     task.startDate ?? task.taskDate ?? task.endDate ?? "-",
                //   ),
                // ),
              ],
            ),
            const SizedBox(height: 5),
            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            const SizedBox(height: 5),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      // Container(
                      //   width: 32,
                      //   height: 32,
                      //   decoration: BoxDecoration(
                      //     color: _hasAssignedWorker
                      //         ? const Color(0xFF3B82F6).withValues(alpha: 0.1)
                      //         : const Color(0xFFE5E7EB),
                      //     shape: BoxShape.circle,
                      //   ),
                      //   child: _hasAssignedWorker
                      //       ? Center(
                      //           child: Text(
                      //             _assignedWorkerLabel[0].toUpperCase(),
                      //             style: const TextStyle(
                      //               fontSize: 13,
                      //               fontWeight: FontWeight.w600,
                      //               color: Color(0xFF3B82F6),
                      //             ),
                      //           ),
                      //         )
                      //       : const Icon(
                      //           Icons.person_off_outlined,
                      //           size: 16,
                      //           color: Color(0xFF9CA3AF),
                      //         ),
                      // ),
                      // const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'ASSIGNED TO',
                              style: TextStyle(
                                fontSize: 8,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF9CA3AF),
                                letterSpacing: 0.6,
                              ),
                            ),
                            Text(
                              _assignedWorkerLabel,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1F2937),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    _buildStatusDropdown(context),
                    // Completed tasks are final: no edit / delete.
                    if (task.status != 'Completed') ...[
                      const SizedBox(width: 6),
                      if (onEdit != null)
                        _buildIconButton(
                          Icons.edit_outlined,
                          const Color(0xFF3B82F6),
                          onEdit!,
                        ),
                      if (onEdit != null) const SizedBox(width: 6),
                      _buildIconButton(
                        Icons.delete_outline,
                        const Color(0xFFEF4444),
                        onDelete,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  Widget _buildMetaIcon(IconData icon, String text) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 13, color: AppColors.warning),
      const SizedBox(width: 4),
      Flexible(
        child: Text(
          text,
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFF6B7280),
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    ],
  );

  Widget _buildIconButton(IconData icon, Color color, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 16, color: color),
        ),
      );
 
  Widget _buildStatusDropdown(BuildContext context) {
    if (task.status == 'Completed') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.taskStatusColor(task.status).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.check_circle,
              size: 14,
              color: AppColors.taskStatusColor(task.status),
            ),
            const SizedBox(width: 4),
            Text(
              task.status,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.taskStatusColor(task.status),
              ),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: () => _showStatusMenu(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.taskStatusColor(task.status).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (task.status == 'In Progress')
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(right: 4),
                decoration: BoxDecoration(
                  color: AppColors.taskStatusColor(task.status),
                  shape: BoxShape.circle,
                ),
              )
            else
              Icon(
                task.status == 'Scheduled'
                    ? Icons.calendar_today
                    : Icons.access_time,
                size: 14,
                color: AppColors.taskStatusColor(task.status),
              ),
            const SizedBox(width: 4),
            Text(
              task.status,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.taskStatusColor(task.status),
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              Icons.keyboard_arrow_down,
              size: 14,
              color: AppColors.taskStatusColor(task.status),
            ),
          ],
        ),
      ),
    );
  }

  void _showStatusMenu(BuildContext context) {
    final items = [
      {
        'label': 'Pending',
        'icon': Icons.access_time,
        'color': const Color(0xFFF59E0B),
      },
      {
        'label': 'In Progress',
        'icon': Icons.play_circle_outline,
        'color': const Color(0xFF3B82F6),
      },
      {
        'label': 'Completed',
        'icon': Icons.check_circle_outline,
        'color': const Color(0xFF22C55E),
      },
    ];

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Update Status',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A2E),
              ),
            ),
            const SizedBox(height: 12),
            ...items.map(
              (item) => ListTile(
                leading: Icon(
                  item['icon'] as IconData,
                  color: item['color'] as Color,
                ),
                title: Text(item['label'] as String),
                trailing: task.status == item['label']
                    ? Icon(Icons.check_circle, color: item['color'] as Color)
                    : null,
                onTap: () {
                  Navigator.pop(ctx);
                  final id = int.tryParse(task.id);
                  if (id != null) {
                    onStatusUpdate?.call(id, item['label'] as String);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TaskActionButton extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color color;
  final void Function()? onTap;
  const TaskActionButton({
    super.key,
    required this.text,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 2),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}
