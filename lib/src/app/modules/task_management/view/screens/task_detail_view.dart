import 'package:argiot/src/core/app_style.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/app_colors.dart';
import '../../../../routes/app_routes.dart';
import '../../../../widgets/custom_app_bar.dart';
import '../../../../modules/forming/model/crew_task_model.dart';
import '../../../../modules/forming/repository/forming_repository.dart';
import '../../model/task_model.dart';

class TaskDetailView extends StatefulWidget {
  final int taskId;
  const TaskDetailView({super.key, required this.taskId});

  @override
  State<TaskDetailView> createState() => _TaskDetailViewState();
}

class _TaskDetailViewState extends State<TaskDetailView> {
  final _repository = FormingRepository();
  CrewTask? _task;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadTask();
  }

  Future<void> _loadTask() async {
    try {
      final task = await _repository.getTaskDetails(widget.taskId);
      setState(() {
        _task = task;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Color _priorityColor(String p) {
    switch (p) {
      case 'High':
      case 'High Priority':
        return AppColors.error;
      case 'Medium':
      case 'Medium Priority':
        return AppColors.warning;
      case 'Low':
      case 'Low Priority':
        return AppColors.success;
      default:
        return AppColors.textSecondary;
    }
  }

  Color _priorityBgColor(String p) {
    switch (p) {
      case 'High':
      case 'High Priority':
        return AppColors.error.withAlpha(26);
      case 'Medium':
      case 'Medium Priority':
        return AppColors.warning.withAlpha(26);
      case 'Low':
      case 'Low Priority':
        return AppColors.success.withAlpha(26);
      default:
        return AppColors.border;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        appBar: CustomAppBar(titleText: 'Task Details', showBackButton: true),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppColors.primary),
              SizedBox(height: 16),
              Text(
                'Loading task details...',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    if (_error != null || _task == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: const CustomAppBar(
          titleText: 'Task Details',
          showBackButton: true,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 48,
                color: AppColors.error.withAlpha(100),
              ),
              const SizedBox(height: 16),
              Text(
                _error ?? 'Task not found',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _loading = true;
                    _error = null;
                  });
                  _loadTask();
                },
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final task = _task!;
    final allWorkerNames = <String>[];
    if (task.assignedWorkerName != null &&
        task.assignedWorkerName!.isNotEmpty) {
      allWorkerNames.add(task.assignedWorkerName!);
    }
    if (task.assignedWorkersNames != null) {
      for (final name in task.assignedWorkersNames!) {
        if (!allWorkerNames.contains(name)) {
          allWorkerNames.add(name);
        }
      }
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        titleText: 'Task Details',
        showBackButton: true,
        actions: [
          // Completed tasks are final: no edit.
          if (task.status != 'Completed')
            IconButton(
              icon: const Icon(
                Icons.edit_outlined,
                size: 22,
                color: AppColors.primary,
              ),
              tooltip: 'Edit Task',
              onPressed: () async {
                await Get.toNamed(
                  Routes.addTask,
                  arguments: TaskModel.fromCrewTask(task),
                );
                _loadTask();
              },
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadTask,
        color: AppColors.primary,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // const SizedBox(height: 10),
                // ── Header Card: Title, Priority, Status, Description ──
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: AppStyle.decoration,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _priorityBgColor(task.priority),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              task.priority.replaceAll(' Priority', ''),
                              style: TextStyle(
                                color: _priorityColor(task.priority),
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.taskStatusColor(
                                task.status,
                              ).withAlpha(20),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              task.status,
                              style: TextStyle(
                                color: AppColors.taskStatusColor(task.status),
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          if (task.taskCategoryName != null) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withAlpha(20),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                task.taskCategoryName!,
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        task.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (task.description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          task.description,
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // ── Schedule Section ──
                _buildSectionHeader(Icons.schedule, 'Schedule'),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: AppStyle.decoration,
                  child: Column(
                    children: [
                      _buildDetailRow(
                        Icons.calendar_today_outlined,
                        'Task Date',
                        task.taskDate ?? task.createdAt.substring(0, 10),
                      ),
                      const Divider(height: 18),
                      _buildDetailRow(
                        Icons.date_range_outlined,
                        'Start Date',
                        task.startDate ?? 'Not set',
                      ),
                      const Divider(height: 18),
                      _buildDetailRow(
                        Icons.date_range_outlined,
                        'End Date',
                        task.endDate ?? 'Not set',
                      ),
                      const Divider(height: 18),
                      _buildDetailRow(
                        Icons.access_time_outlined,
                        'Start Time',
                        task.startTime ?? 'Not set',
                      ),
                      const Divider(height: 18),
                      _buildDetailRow(
                        Icons.access_time_outlined,
                        'End Time',
                        task.endTime ?? 'Not set',
                      ),
                      // const Divider(height: 18),
                      // _buildDetailRow(
                      //   Icons.timelapse_outlined,
                      //   'Work Timeline',
                      //   task.workTimeline,
                      // ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // ── Hours Section ──
                _buildSectionHeader(Icons.hourglass_bottom_rounded, 'Hours'),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: AppStyle.decoration,
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          Icons.timer_outlined,
                          'Total Hours',
                          task.totalHours != null
                              ? '${task.totalHours!.toStringAsFixed(1)} hrs'
                              : '—',
                          AppColors.info,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                          Icons.punch_clock_outlined,
                          'Actual Hours',
                          task.actualHours != null
                              ? '${task.actualHours!.toStringAsFixed(1)} hrs'
                              : '—',
                          AppColors.success,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // ── Assigned Workers Section ──
                _buildSectionHeader(Icons.people_outline, 'Assigned Workers'),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: AppStyle.decoration,
                  child: allWorkerNames.isNotEmpty
                      ? Column(
                          children: [
                            for (int i = 0; i < allWorkerNames.length; i++) ...[
                              if (i > 0) const Divider(height: 20),
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 16,
                                    backgroundColor: AppColors.primary
                                        .withAlpha(26),
                                    child: Text(
                                      allWorkerNames[i].isNotEmpty
                                          ? allWorkerNames[i][0].toUpperCase()
                                          : '?',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      allWorkerNames[i],
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  if (i == 0 && task.assignedWorker != null)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary.withAlpha(20),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Text(
                                        'Primary',
                                        style: TextStyle(
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ],
                        )
                      : const Row(
                          children: [
                            Icon(
                              Icons.person_off_outlined,
                              size: 20,
                              color: AppColors.textSecondary,
                            ),
                            SizedBox(width: 12),
                            Text(
                              'Unassigned',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                ),

                const SizedBox(height: 10),

                // ── Location Section ──
                _buildSectionHeader(Icons.location_on_outlined, 'Location'),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: AppStyle.decoration,
                  child: Column(
                    children: [
                      _buildDetailRow(
                        Icons.agriculture_outlined,
                        'Farm',
                        task.farmName.isNotEmpty
                            ? task.farmName
                            : 'Farm #${task.farm}',
                      ),
                      if (task.cropName != null) ...[
                        const Divider(height: 20),
                        _buildDetailRow(
                          Icons.eco_outlined,
                          'Crop',
                          task.cropName!,
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // // ── Meta Section ──
                // _buildSectionHeader(Icons.info_outline, 'Details'),
                // const SizedBox(height: 10),
                // Container(
                //   padding: const EdgeInsets.all(14),
                //   decoration: BoxDecoration(
                //     color: Colors.white,
                //     borderRadius: BorderRadius.circular(12),
                //     border: Border.all(color: const Color(0xFFE5E7EB)),
                //   ),
                //   child: _buildDetailRow(
                //     Icons.access_time,
                //     'Created',
                //     task.createdAt.length >= 10
                //         ? task.createdAt.substring(0, 10)
                //         : task.createdAt,
                //   ),
                // ),

                // ── Action Buttons ──
                if (task.status != 'Completed') ...[
                  const SizedBox(height: 24),
                  if (task.status == 'Pending') ...[
                    Row(
                      children: [
                        Expanded(
                          child: _buildActionButton(
                            label: 'Completed',
                            icon: Icons.check_circle_outline,
                            color: AppColors.success,
                            onPressed: () => _updateStatus('Completed'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildActionButton(
                            label: 'Start',
                            icon: Icons.play_arrow,
                            color: AppColors.info,
                            onPressed: () => _updateStatus('In Progress'),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (task.status == 'In Progress')
                    _buildActionButton(
                      label: 'Mark Completed',
                      icon: Icons.check_circle_outline,
                      color: AppColors.success,
                      fullWidth: true,
                      onPressed: () => _updateStatus('Completed'),
                    ),
                ],
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _updateStatus(String status) async {
    try {
      await _repository.updateTaskStatus(taskId: widget.taskId, status: status);
      _loadTask();
      Get.snackbar(
        'Success',
        'Task marked as ${status.toLowerCase()}',
        backgroundColor: AppColors.success,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (_) {}
  }

  Widget _buildSectionHeader(IconData icon, String title) => Row(
    children: [
      Icon(icon, size: 18, color: AppColors.primary),
      const SizedBox(width: 8),
      Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
    ],
  );

  Widget _buildStatCard(
    IconData icon,
    String label,
    String value,
    Color color,
  ) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: color.withAlpha(13),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Column(
      children: [
        Icon(icon, size: 22, color: color),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
        ),
      ],
    ),
  );

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
    bool fullWidth = false,
  }) {
    final btn = SizedBox(
      height: 46,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        label: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
    return fullWidth
        ? SizedBox(width: double.infinity, child: btn)
        : Expanded(child: btn);
  }

  Widget _buildDetailRow(IconData icon, String label, String value) => Row(
    children: [
      Icon(icon, size: 18, color: AppColors.primary.withAlpha(180)),
      const SizedBox(width: 12),
      Text(
        label,
        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
      ),
      const Spacer(),
      Flexible(
        child: Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          textAlign: TextAlign.end,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ],
  );
}
