import 'package:argiot/src/core/app_colors.dart';
import 'package:argiot/src/core/app_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_avif/flutter_avif.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:argiot/src/app/widgets/custom_app_bar.dart';
import 'package:argiot/src/app/widgets/empty_state_card.dart';
import '../../binding/labour_force_detail_binding.dart';
import '../../controller/labour_force_controller.dart';
import '../../binding/add_employee_binding.dart';
import '../../model/staff_model.dart';
import 'labour_force_detail_screen.dart';
import 'add_employee_screen.dart';

class LabourForceScreen extends GetView<LabourForceController> {
  const LabourForceScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: const CustomAppBar(titleText: 'User', showBackButton: true),
    body: Obx(() {
      if (controller.isLoading.value && controller.staffList.isEmpty) {
        return const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        );
      }
      return RefreshIndicator(
        onRefresh: () => controller.fetchStaff(),
        child: Column(
          children: [
            // _buildStatsCards(),
            _buildSearchAndFilter(),
            Expanded(child: _buildStaffList()),
          ],
        ),
      );
    }),
    floatingActionButton: FloatingActionButton(
      onPressed: () async {
        await Get.to(
          () => const AddEmployeeScreen(),
          binding: AddEmployeeBinding(),
        );
        controller.fetchStaff();
      },
      backgroundColor: AppColors.primary,
      child: const Icon(Icons.add_rounded, color: Colors.white),
    ),
  );
  Widget _buildSearchAndFilter() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller.searchController,
            onChanged: controller.setSearch,
            style: const TextStyle(fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Search by name or phone...',
              hintStyle: const TextStyle(
                color: Color(0xFF94A3B8),
                fontSize: 13,
              ),
              prefixIcon: const Icon(
                Icons.search,
                size: 18,
                color: Color(0xFF94A3B8),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.primary),
              ),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
        ),

        // const SizedBox(width: 8),
        // Container(
        //   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        //   decoration: BoxDecoration(
        //     color: Colors.white,
        //     borderRadius: BorderRadius.circular(8),
        //     border: Border.all(color: const Color(0xFFE2E8F0)),
        //   ),
        //   child: const Row(
        //     children: [
        //       Icon(Icons.filter_list, size: 16, color: Color(0xFF64748B)),
        //       SizedBox(width: 4),
        //       Text(
        //         'Filter',
        //         style: TextStyle(
        //           fontSize: 12,
        //           color: Color(0xFF64748B),
        //           fontWeight: FontWeight.w600,
        //         ),
        //       ),
        //     ],
        //   ),
        // ),
      ],
    ),
  );

  Widget _buildStaffList() => Obx(() {
    final query = controller.searchQuery.value.toLowerCase().trim();
    final filteredList = controller.staffList;

    if (filteredList.isEmpty) {
      final filtered = query.isNotEmpty;
      return EmptyStateCard(
        icon: filtered
            ? Icons.filter_alt_off_outlined
            : Icons.people_outline_rounded,
        screenName: filtered
            ? 'No workers match your search'
            : 'No workers yet',
        desctiption: filtered
            ? 'Try adjusting or clearing your search.'
            : 'No workers in your labour force yet. Add your first worker to get started.',
        actionName: filtered ? 'Clear Search' : 'Add Worker',
        onPressed: filtered
            ? controller.clearSearch
            : () async {
                await Get.to(
                  () => const AddEmployeeScreen(),
                  binding: AddEmployeeBinding(),
                );
                controller.fetchStaff();
              },
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        // Lazy loading: fetch the next page near the bottom.
        if (notification.metrics.axis == Axis.vertical) {
          final metrics = notification.metrics;
          if (metrics.pixels >= metrics.maxScrollExtent - 400) {
            controller.loadMoreStaff();
          }
        }
        return false;
      },
      child: ListView.builder(
        itemCount:
            filteredList.length + (controller.isLoadingMore.value ? 1 : 0),
        padding: const EdgeInsets.only(
          top: 8,
          left: 16,
          right: 16,
          bottom: 100,
        ),
        itemBuilder: (context, index) {
          if (index == filteredList.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                ),
              ),
            );
          }
          final staff = filteredList[index];
          return _StaffCard(
            staff: staff,
            onEdit: () async {
              await Get.to(
                () => const AddEmployeeScreen(),
                binding: AddEmployeeBinding(),
                arguments: staff,
              );
              controller.fetchStaff();
            },
            onDelete: () => _confirmDelete(staff),
            onCall: () => _callEmployee(staff.mobileNumber),
          );
        },
      ),
    );
  });

  void _confirmDelete(StaffModel staff) {
    Get.defaultDialog(
      title: 'Remove Worker',
      middleText:
          'Are you sure you want to remove ${staff.name} from the labour force?',
      textConfirm: 'Remove',
      textCancel: 'Cancel',
      confirmTextColor: Colors.white,
      buttonColor: Colors.redAccent,
      onConfirm: () async {
        try {
          await controller.deleteStaff(staff.id);
          Get.back();
          Get.snackbar(
            'Removed',
            '${staff.name} has been removed.',
            backgroundColor: const Color(0xFF1E293B),
            colorText: Colors.white,
            snackPosition: SnackPosition.BOTTOM,
          );
        } catch (e) {
          Get.back();
          Get.snackbar(
            'Error',
            e.toString(),
            backgroundColor: Colors.redAccent,
            colorText: Colors.white,
            snackPosition: SnackPosition.BOTTOM,
          );
        }
      },
    );
  }

  Future<void> _callEmployee(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }
}

class _StaffCard extends StatelessWidget {
  final StaffModel staff;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onCall;

  const _StaffCard({
    required this.staff,
    required this.onEdit,
    required this.onDelete,
    required this.onCall,
  });

  String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    if (parts.isNotEmpty && parts[0].isNotEmpty) {
      return parts[0][0].toUpperCase();
    }
    return '?';
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => Get.to(
      () => const LabourForceDetailScreen(),
      binding: LabourForceDetailBinding(),
      arguments: staff.id,
    ),
    child: Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: AppStyle.decoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: Colors.deepOrangeAccent.withAlpha(200),
                child:
                    (staff.profileImage != null &&
                        staff.profileImage!.isNotEmpty)
                    ? ClipOval(
                        child: SizedBox(
                          width: 44,
                          height: 44,
                          child:
                              staff.profileImage!
                                  .toLowerCase()
                                  .split('?')
                                  .first
                                  .endsWith('.avif')
                              ? AvifImage.network(
                                  staff.profileImage!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Center(
                                        child: Text(
                                          _initials(staff.name),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                )
                              : Image.network(
                                  staff.profileImage!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Center(
                                        child: Text(
                                          _initials(staff.name),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                ),
                        ),
                      )
                    : Text(
                        _initials(staff.name),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            staff.name.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.heading,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _statusBadge(staff),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        if (staff.isRoleManager)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1,
                            ),
                            margin: const EdgeInsets.only(right: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEDE9F6),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: const Color(
                                  0xFF7C3AED,
                                ).withValues(alpha: 0.3),
                              ),
                            ),
                            child: const Text(
                              'Manager',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF7C3AED),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.phone_outlined,
                          size: 12,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          staff.mobileNumber,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    if (staff.designation != null) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(
                            Icons.badge_outlined,
                            size: 12,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            staff.role,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          // const SizedBox(height: 3),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // InkWell(
              //   onTap: () => Get.to(
              //     () => const LabourForceDetailScreen(),
              //     binding: LabourForceDetailBinding(),
              //     arguments: staff,
              //   ),
              //   borderRadius: BorderRadius.circular(8),
              //   child: Container(
              //     width: 36,
              //     height: 36,
              //     decoration: BoxDecoration(
              //       border: Border.all(color: const Color(0xFFE2E8F0)),
              //       borderRadius: BorderRadius.circular(8),
              //     ),
              //     child: const Icon(
              //       Icons.visibility_outlined,
              //       size: 16,
              //       color: AppColors.slateMid,
              //     ),
              //   ),
              // ),
              // const SizedBox(width: 8),
              InkWell(
                onTap: onEdit,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.edit_outlined,
                    size: 16,
                    color: AppColors.slateMid,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: onCall,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.phone_outlined,
                    size: 16,
                    color: Colors.green,
                  ),
                ),
              ),
              // const SizedBox(width: 8),
              // InkWell(
              //   onTap: onDelete,
              //   borderRadius: BorderRadius.circular(8),
              //   child: Container(
              //     width: 36,
              //     height: 36,
              //     decoration: BoxDecoration(
              //       border: Border.all(color: const Color(0xFFFECACA)),
              //       borderRadius: BorderRadius.circular(8),
              //       color: const Color(0xFFFFF5F5),
              //     ),
              //     child: const Icon(
              //       Icons.delete_outline_rounded,
              //       size: 16,
              //       color: Color(0xFFDC2626),
              //     ),
              //   ),
              // ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _statusBadge(StaffModel staff) {
    final isActive = staff.isActive;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFFDCFCE7) : const Color(0xFFFEE2E2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        staff.statusLabel,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: isActive ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
        ),
      ),
    );
  }
}
