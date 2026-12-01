import 'package:argiot/src/app/widgets/searchable_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/app_colors.dart';
import 'package:argiot/src/app/widgets/custom_app_bar.dart';
import '../../controller/add_activity_controller.dart';

class AddActivityView extends StatefulWidget {
  const AddActivityView({super.key});

  @override
  State<AddActivityView> createState() => _AddActivityViewState();
}

class _AddActivityViewState extends State<AddActivityView> {
  final _assetNameController = TextEditingController();
  final _quantityController = TextEditingController();
  final _notesController = TextEditingController();

  final _controller = Get.put(AddActivityController());

  String? _selectedActivityType;
  String? _selectedAssignee;
  late final int _landId;

  static const _activityTypes = [
    'Vehicle Usage',
    'Seeds Sowing',
    'Fertilizers Feeding',
    'Pesticides Protection',
    'Other Land Care',
  ];

  @override
  void initState() {
    super.initState();
    _landId = Get.arguments as int;
  }

  @override
  void dispose() {
    _assetNameController.dispose();
    _quantityController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor:AppColors.background,
    appBar: const CustomAppBar(
      titleText: 'Record Operational Action Chore',
      showBackButton: true,
    ),
    body: Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLabel('Activity Type'),
                const SizedBox(height: 6),
                _buildActivityTypeDropdown(),
                const SizedBox(height: 16),

                _buildLabel('Asset Nominee / Item Name'),
                const SizedBox(height: 6),
                _buildTextField(
                  hint: 'e.g. Kubota Diesel Tractor',
                  controller: _assetNameController,
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Quantity / Metric Applied'),
                          const SizedBox(height: 6),
                          _buildTextField(
                            hint: 'e.g. 3.5 Hours',
                            controller: _quantityController,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Assignee / Lead Operator'),
                          const SizedBox(height: 6),
                          _buildAssigneeDropdown(),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                _buildLabel('Execution Log Notes'),
                const SizedBox(height: 6),
                _buildTextField(
                  hint: '',
                  controller: _notesController,
                  maxLines: 4,
                ),
              ],
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _controller.isSubmitting.value ? null : _onSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AppColors.primary.withValues(
                    alpha: 0.5,
                  ),
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _controller.isSubmitting.value
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Append Active Execution To Timeline',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          letterSpacing: 0.5,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Future<void> _onSubmit() async {
    if (_selectedActivityType == null) {
      _showError('Please select an activity type');
      return;
    }
    if (_assetNameController.text.trim().isEmpty) {
      _showError('Please enter an asset name');
      return;
    }
    if (_quantityController.text.trim().isEmpty) {
      _showError('Please enter quantity / metric');
      return;
    }

    final success = await _controller.submitActivity(
      farmId: _landId,
      activityType: _selectedActivityType!,
      assetName: _assetNameController.text.trim(),
      quantityMetric: _quantityController.text.trim(),
      operatorName: _selectedAssignee ?? '',
      notes: _notesController.text.trim(),
    );

    if (success) {
      Get.back();
      Get.snackbar(
        'Success',
        'Activity recorded successfully',
        backgroundColor: const Color(0xFF4CAF50),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void _showError(String message) {
    Get.snackbar(
      'Error',
      message,
      backgroundColor: const Color(0xFFE53935),
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  Widget _buildLabel(String text) => Text(
    text,
    style: const TextStyle(
      fontSize: 11,
      color: AppColors.textPrimary,
      fontWeight: FontWeight.w600,
    ),
  );

  Widget _buildTextField({
    required String hint,
    required TextEditingController controller,
    int maxLines = 1,
  }) => TextField(
    controller: controller,
    maxLines: maxLines,
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFFA0AAB4), fontSize: 12),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: AppColors.primary),
      ),
      fillColor: Colors.white,
      filled: true,
    ),
  );

  Widget _buildActivityTypeDropdown() => SearchableDropdown<String>(
    value: _selectedActivityType,
    decoration: InputDecoration(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: AppColors.primary),
      ),
      fillColor: Colors.white,
      filled: true,
    ),
    items: _activityTypes
        .map((t) => DropdownMenuItem(value: t, child: Text(t)))
        .toList(),
    onChanged: (val) => setState(() => _selectedActivityType = val),
    displayItem: (t) => t,
    hint: const Text(
      'Select Activity Type',
      style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
    ),
  );

  Widget _buildAssigneeDropdown() => Obx(() {
    final names = _controller.userNames;
    final validValue = names.contains(_selectedAssignee)
        ? _selectedAssignee
        : null;
    return SearchableDropdown<String>(
      value: validValue,
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
        fillColor: Colors.white,
        filled: true,
      ),
      items: names
          .map((n) => DropdownMenuItem(value: n, child: Text(n)))
          .toList(),
      onChanged: (val) => setState(() => _selectedAssignee = val),
      displayItem: (n) => n,
      hint: const Text(
        'Select Assignee...',
        style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
      ),
    );
  });
}
