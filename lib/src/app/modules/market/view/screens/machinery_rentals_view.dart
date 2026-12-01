import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/app_colors.dart';
import '../../../../widgets/page_loading.dart';
import '../../../../widgets/searchable_dropdown.dart';
import '../../../../widgets/custom_app_bar.dart';
import '../../controller/equipment_controller.dart';
import '../../model/equipment_model.dart';

class MachineryRentalsView extends StatelessWidget {
  final controller = Get.put(EquipmentController());

  MachineryRentalsView({super.key});

  Color _typeColor(String cls) {
    switch (cls.toLowerCase()) {
      case 'harvester':
        return const Color(0xFF7C3AED);
      case 'sprayer drone':
        return const Color(0xFF2563EB);
      case 'tractor':
        return const Color(0xFFEA580C);
      default:
        return const Color(0xFF6B7280);
    }
  }

  Color _typeBg(String cls) {
    switch (cls.toLowerCase()) {
      case 'harvester':
        return const Color(0xFFF3E8FF);
      case 'sprayer drone':
        return const Color(0xFFEFF6FF);
      case 'tractor':
        return const Color(0xFFFFF7ED);
      default:
        return const Color(0xFFF3F4F6);
    }
  }

  Color _conditionColor(String condition) {
    switch (condition.toLowerCase()) {
      case 'excellent':
        return const Color(0xFF16A34A);
      case 'good':
        return const Color(0xFF2563EB);
      case 'fair':
        return const Color(0xFFEA580C);
      default:
        return const Color(0xFF6B7280);
    }
  }

  Color _conditionBg(String condition) {
    switch (condition.toLowerCase()) {
      case 'excellent':
        return const Color(0xFFDCFCE7);
      case 'good':
        return const Color(0xFFEFF6FF);
      case 'fair':
        return const Color(0xFFFFF7ED);
      default:
        return const Color(0xFFF3F4F6);
    }
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'available':
        return const Color(0xFF16A34A);
      case 'rented':
        return const Color(0xFFF69C55);
      case 'maintenance':
        return const Color(0xFFDC2626);
      default:
        return const Color(0xFFDC2626);
    }
  }

  Color _statusBg(String status) {
    switch (status.toLowerCase()) {
      case 'available':
        return const Color(0xFFDCFCE7);
      case 'rented':
        return const Color(0xFFFDF0E6);
      case 'maintenance':
        return const Color(0xFFFEF2F2);
      default:
        return const Color(0xFFFEF2F2);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: const CustomAppBar(
      titleText: 'Machinery Rentals',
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
                  onPressed: () => controller.fetchEquipment(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }
        return _buildContent();
      }),
    ),
  );

  Widget _buildContent() {
    final filtered = controller.filteredEquipment;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        _buildFilters(),
        const SizedBox(height: 8),
        Expanded(
          child: filtered.isEmpty
              ? RefreshIndicator(
                  onRefresh: () => controller.fetchEquipment(),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 200),
                      Center(
                        child: Text(
                          'No rental machinery available at this time.',
                          style: TextStyle(
                            color: Colors.blueGrey,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () => controller.fetchEquipment(),
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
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
                                side: const BorderSide(
                                  color: AppColors.primary,
                                ),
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
                        child: _buildMachineryCard(filtered[index]),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildFilters() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
    child: Obx(() {
      final classes = controller.uniqueHardwareClasses;
      return Column(
        children: [
          TextField(
            onChanged: (val) => controller.setSearch(val),
            style: const TextStyle(fontSize: 13, color: Color(0xFF1F2937)),
            decoration: InputDecoration(
              hintText: 'Search equipment model name or owner...',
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
          SizedBox(
            width: double.infinity,
            child: SearchableDropdown<String>(
              value: controller.selectedHardware.value,
              displayItem: (v) => v,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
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
              items: classes
                  .map(
                    (item) =>
                        DropdownMenuItem(value: item, child: Text(item)),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) controller.selectedHardware.value = val;
              },
            ),
          ),
        ],
      );
    }),
  );

  Widget _buildMachineryCard(Equipment machine) {
    final tColor = _typeColor(machine.hardwareClass);
    final tBg = _typeBg(machine.hardwareClass);
    final cColor = _conditionColor(machine.conditionRating);
    final cBg = _conditionBg(machine.conditionRating);
    final sColor = _statusColor(machine.status);
    final sBg = _statusBg(machine.status);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    machine.equipmentName,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF111827),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.phone_rounded,
                        size: 10,
                        color: Color(0xFF6B7280),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        machine.contactPhone,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF374151),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    'Owner: ${machine.ownerName}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: machine.isOwn
                          ? FontWeight.w700
                          : FontWeight.w400,
                      color: machine.isOwn
                          ? AppColors.primary
                          : const Color(0xFF6B7280),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: tBg,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          machine.hardwareClass,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: tColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: cBg,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '${machine.conditionRating} Condition',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            color: cColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'RENTAL RATE',
                      style: TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF9CA3AF),
                        letterSpacing: 0.5,
                      ),
                    ),
                    Text(
                      '₹${machine.priceValue.toStringAsFixed(0)}/${machine.unitShort}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF111827),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: sBg,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    machine.status,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: sColor,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
