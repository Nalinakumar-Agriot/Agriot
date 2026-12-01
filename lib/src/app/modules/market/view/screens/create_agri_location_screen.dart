import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/app_colors.dart';
import '../../../../widgets/custom_app_bar.dart';
import '../../controller/create_agri_location_controller.dart';
import '../widgets/agri_location_form_fields.dart';

/// Full-screen "Create New Agri Location" form
/// (website parity: Add Locations modal on the Market page).
class CreateAgriLocationScreen
    extends GetView<CreateAgriLocationController> {
  const CreateAgriLocationScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: const CustomAppBar(
      titleText: 'Create New Agri Location',
      showBackButton: true,
    ),
    body: SafeArea(
      child: Column(
        children: [
          Expanded(child: AgriLocationFormFields(controller: controller)),
          
        ],
      ),
     
    ), bottomNavigationBar: _buildSubmitBar()
  );

  Widget _buildSubmitBar() => SafeArea(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Expanded(child: TextButton(onPressed: () => Get.back(), child: const Text('Cancel'))),
          const SizedBox(width: 8),
          Expanded(
            child: Obx(() {
              final saving = controller.isSaving.value;
              return ElevatedButton(
                onPressed: saving ? null : controller.save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: saving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Register Location'),
              );
            }),
          ),
        ],
      ),
    ),
  );
}
