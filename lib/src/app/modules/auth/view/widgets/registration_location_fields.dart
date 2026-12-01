import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:argiot/src/core/app_colors.dart';
import 'package:argiot/src/app/modules/registration/model/dropdown_item.dart';
import 'package:argiot/src/app/widgets/searchable_dropdown.dart';

import '../../../../service/utils/utils.dart';
import '../../controller/registration_controller.dart';
import 'registration_text_field.dart';

/// State / district / taluk / village / pincode / address fields of the
/// registration form.
class RegistrationLocationFields extends StatelessWidget {
  final RegistrationController controller;

  const RegistrationLocationFields({super.key, required this.controller});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Location details ',
        style: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
      const SizedBox(height: 20),
      _buildStateDropdown(),
      const SizedBox(height: 10),
      _buildDistrictDropdown(),
      const SizedBox(height: 10),
      _buildTalukDropdown(),
      const SizedBox(height: 10),
      RegistrationTextField(
        controller: controller.villageController,
        label: 'Village / Town (optional)',
        icon: Icons.location_on_outlined,
        textCapitalization: TextCapitalization.words,
      ),
      const SizedBox(height: 10),
      RegistrationTextField(
        controller: controller.pincodeController,
        label: 'Pincode *',
        icon: Icons.pin,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(6),
        ],
        validator: validatePincode,
      ),
      const SizedBox(height: 10),
      RegistrationTextField(
        controller: controller.addressController,
        label: 'Address (optional)',
        icon: Icons.home_outlined,
        textCapitalization: TextCapitalization.sentences,
        maxLines: 3,
      ),
      Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Obx(
          () => controller.isLoadingLocations.value
              ? const SizedBox(
                  height: 2,
                  child: LinearProgressIndicator(
                    minHeight: 2,
                    color: AppColors.primary,
                    backgroundColor: AppColors.trackInactive,
                  ),
                )
              : const SizedBox(height: 2),
        ),
      ),
    ],
  );

  Widget _buildStateDropdown() => Obx(
    () => SearchableDropdown<AppDropdownItem>(
      items: controller.states
          .map(
            (item) => DropdownMenuItem(
              value: item,
              child: Text(
                item.name,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          )
          .toList(),
      value: controller.selectedState.value,
      displayItem: (item) => item.name,
      onChanged: controller.onStateChanged,
      validator: (value) => value == null ? 'Please select your state.' : null,
      decoration: _dropdownDecoration('State *', Icons.public_outlined),
    ),
  );

  Widget _buildDistrictDropdown() => Obx(
    () => SearchableDropdown<AppDropdownItem>(
      items: controller.districts
          .map(
            (item) => DropdownMenuItem(
              value: item,
              child: Text(
                item.name,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          )
          .toList(),
      value: controller.selectedDistrict.value,
      displayItem: (item) => item.name,
      onChanged: controller.onDistrictChanged,
      validator: (value) =>
          value == null ? 'Please select your district.' : null,
      decoration: _dropdownDecoration(
        'District *',
        Icons.location_city_outlined,
      ),
    ),
  );

  Widget _buildTalukDropdown() => Obx(
    () => SearchableDropdown<AppDropdownItem>(
      items: controller.taluks
          .map(
            (item) => DropdownMenuItem(
              value: item,
              child: Text(
                item.name,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          )
          .toList(),
      value: controller.selectedTaluk.value,
      displayItem: (item) => item.name,
      onChanged: controller.onTalukChanged,
      decoration: _dropdownDecoration('Taluk (optional)', Icons.place_outlined),
    ),
  );

  InputDecoration _dropdownDecoration(String label, IconData icon) =>
      InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.primary),
        filled: true,
        fillColor: Colors.white.withAlpha(220),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      );
}
