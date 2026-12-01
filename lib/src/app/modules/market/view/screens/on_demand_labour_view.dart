import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/app_colors.dart';
import '../../../../routes/app_routes.dart';
import '../../../../widgets/page_loading.dart';
import '../../../../widgets/searchable_dropdown.dart';
import '../../../../widgets/custom_app_bar.dart';
import '../../controller/labour_controller.dart';
import '../../model/labour_model.dart';

class OnDemandLabourView extends StatelessWidget {
  final controller = Get.put(LabourController());

  OnDemandLabourView({super.key});

  static const List<String> _statusOptions = [
    'Available',
    'Booked',
    'On Leave',
  ];

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'available':
        return const Color(0xFF16A34A);
      case 'booked':
        return const Color(0xFFEA580C);
      default:
        return const Color(0xFF6B7280);
    }
  }

  Color _statusBg(String status) {
    switch (status.toLowerCase()) {
      case 'available':
        return const Color(0xFFDCFCE7);
      case 'booked':
        return const Color(0xFFFFF7ED);
      default:
        return const Color(0xFFF3F4F6);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: const CustomAppBar(
      titleText: "On Demand Labour",
      showBackButton: true,
    ),
    body: SafeArea(
      child: Obx(() {
        if (controller.isLoading.value) {
          return const PageLoading();
        }
        if (controller.error.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  controller.error.value,
                  style: const TextStyle(color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => controller.fetchWorkers(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }
        return _buildContent();
      }),
    ),
    floatingActionButton: FloatingActionButton(
      onPressed: () {
        Get.toNamed(Routes.workerForm);
      },
      backgroundColor: AppColors.primary,
      child: const Icon(Icons.add),
    ),
  );

  Widget _buildContent() {
    final filtered = controller.filteredWorkers;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [ 
        _buildFilters(),
        const SizedBox(height: 8),
        Expanded(
          child: filtered.isEmpty
              ? const Center(
                  child: Text(
                    'No workers found.',
                    style: TextStyle(color: Colors.blueGrey, fontSize: 14),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: filtered.length + (controller.hasMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == filtered.length) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Center(
                          child: ElevatedButton(
                            onPressed: controller.isLoadingMore.value
                                ? null
                                : () => controller.loadMore(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppColors.primary,
                              side: const BorderSide(color: AppColors.primary),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              elevation: 0,
                            ),
                            child: controller.isLoadingMore.value
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.primary,
                                    ),
                                  )
                                : const Text('Load More'),
                          ),
                        ),
                      );
                    }
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _buildWorkerCard(filtered[index]),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildFilters() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
    child: Obx(() {
      final statuses = controller.uniqueStatuses;
      final classes = controller.uniqueClasses;
      return Column(
        children: [
          TextField(
            onChanged: (val) => controller.setSearch(val),
            style: const TextStyle(fontSize: 13, color: Color(0xFF1F2937)),
            decoration: InputDecoration(
              hintText: 'Search workers by name or specialty...',
              hintStyle: const TextStyle(
                color: Color(0xFF9CA3AF),
                fontSize: 13,
              ),
              prefixIcon: const Icon(
                Icons.search,
                color: Color(0xFF9CA3AF),
                size: 20,
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildDropdownFilter(
                  value: controller.selectedStatus.value,
                  items: statuses,
                  label: 'Status',
                  onChanged: (val) {
                    if (val != null) controller.selectedStatus.value = val;
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildDropdownFilter(
                  value: controller.selectedClass.value,
                  items: classes,
                  label: 'Designation',
                  onChanged: (val) {
                    if (val != null) controller.selectedClass.value = val;
                  },
                ),
              ),
            ],
          ),
        ],
      );
    }),
  );

  Widget _buildDropdownFilter({
    required String value,
    required List<String> items,
    required String label,
    required ValueChanged<String?> onChanged,
  }) => SearchableDropdown<String>(
    value: items.contains(value)
        ? value
        : (items.isNotEmpty ? items.first : null),
    displayItem: (v) => v,
    decoration: InputDecoration(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    ),
    items: items
        .map((item) => DropdownMenuItem(value: item, child: Text(item)))
        .toList(),
    onChanged: onChanged,
  );

  Widget _buildWorkerCard(Labour worker) {
    final sColor = _statusColor(worker.status);
    final sBg = _statusBg(worker.status);
    final location = [
      if (worker.address.isNotEmpty) worker.address,
      if (worker.city.isNotEmpty) worker.city,
      if (worker.state.isNotEmpty) worker.state,
    ].join(', ');
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          Text(
                            worker.name,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF111827),
                            ),
                          ),
                          if (worker.designation.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF6FF),
                                border: Border.all(
                                  color: const Color(0xFF2563EB),
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                worker.designation,
                                style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF2563EB),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      if (worker.contactPhone.isNotEmpty)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.phone_rounded,
                              size: 11,
                              color: Color(0xFF16A34A),
                            ),
                            const SizedBox(width: 3),
                            Text(
                              worker.contactPhone,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF374151),
                              ),
                            ),
                          ],
                        ),
                      if (worker.specialtySkill.isNotEmpty)
                        Row(
                          children: [
                            const Icon(
                              Icons.work_outline_rounded,
                              size: 12,
                              color: Color(0xFF6B7280),
                            ),
                            const SizedBox(width: 3),
                            Expanded(
                              child: Text(
                                worker.specialtySkill,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF6B7280),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      if (location.isNotEmpty)
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 12,
                              color: Color(0xFF6B7280),
                            ),
                            const SizedBox(width: 3),
                            Expanded(
                              child: Text(
                                location,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFF6B7280),
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      if (worker.notes.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF9FAFB),
                            border: Border.all(color: const Color(0xFFF3F4F6)),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            worker.notes,
                            style: const TextStyle(
                              fontSize: 10,
                              fontStyle: FontStyle.italic,
                              color: Color(0xFF6B7280),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'WAGE RATE',
                      style: TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF9CA3AF),
                        letterSpacing: 0.5,
                      ),
                    ),
                    Text(
                      '₹${worker.wageValue.toStringAsFixed(0)} /${worker.wageUnit.isNotEmpty ? worker.wageUnit : 'Day'}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF111827),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: sBg,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    worker.status,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: sColor,
                    ),
                  ),
                ),
                const Spacer(),
                PopupMenuButton<String>(
                  padding: EdgeInsets.zero,
                  tooltip: 'Set Status',
                  onSelected: (val) => controller.setStatus(worker, val),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFF9CA3AF)),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'SET STATUS',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                  ),
                  itemBuilder: (context) => _statusOptions
                      .map(
                        (s) => PopupMenuItem(
                          value: s,
                          child: Text(s, style: const TextStyle(fontSize: 12)),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(width: 6),
                _cardAction(
                  icon: Icons.edit_outlined,
                  color: const Color(0xFF2563EB),
                  onTap: () =>
                      Get.toNamed(Routes.workerForm, arguments: worker),
                ),
                const SizedBox(width: 6),
                _cardAction(
                  icon: Icons.delete_outline,
                  color: const Color(0xFFDC2626),
                  onTap: () => _confirmDelete(worker),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _cardAction({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
    child: Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        border: Border.all(color: color.withValues(alpha: 0.4)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, size: 15, color: color),
    ),
  );

  void _confirmDelete(Labour worker) {
    Get.dialog(
      AlertDialog(
        title: const Text('Remove Worker'),
        content: Text('Remove ${worker.name} from labour list?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Get.back();
              controller.deleteLabour(worker.id);
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Color(0xFFDC2626)),
            ),
          ),
        ],
      ),
    );
  }
}
