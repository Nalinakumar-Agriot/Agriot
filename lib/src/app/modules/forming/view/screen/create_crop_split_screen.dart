import 'dart:math';

import 'package:argiot/src/app/widgets/searchable_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import '../../../../../core/app_colors.dart';
import '../../../../../core/app_style.dart';
import '../../../../widgets/inputfiled_lable_text.dart';
import '../../../../widgets/safe_google_map.dart';
import '../../../../widgets/custom_app_bar.dart';
import '../../controller/crop_split_controller.dart';
import '../../../registration/model/dropdown_item.dart';

class CreateCropSplitScreen extends GetView<CropSplitController> {
  final int farmId;
  final double unallocated;
  final double totalArea;
  final double allocated;
  final bool embedded;
  final VoidCallback? onCreated;
  final int? cropSplitId;

  const CreateCropSplitScreen({
    super.key,
    required this.farmId,
    required this.unallocated,
    this.totalArea = 0,
    this.allocated = 0,
    this.embedded = false,
    this.onCreated,
    this.cropSplitId,
  });

  @override
  Widget build(BuildContext context) {
    // Load the farm boundary once so the crop picker can restrict
    // geo-marks to inside the farm polygon.
    controller.ensureFarmBoundary(farmId);

    final formContent = Form(
      key: controller.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCropSelectionSection(),
          const SizedBox(height: 8),
          _buildPlantingSection(),
          const SizedBox(height: 8),
          _buildAdvancedSection(),
          const SizedBox(height: 8),
          _buildNotesSection(),
        ],
      ),
    );

    if (embedded) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: formContent,
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Obx(
          () => CustomAppBar(
            titleText: controller.isEditMode.value
                ? 'Edit Crop'
                : 'Add New Crop',
            showBackButton: true,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: formContent,
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10),
          child: _buildSubmitButton(),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // SECTION 1 · CROP SELECTION
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildCropSelectionSection() => _buildSection(
    title: 'Crop Selection & Variety',
    icon: Icons.eco_rounded,
    children: [
      Obx(
        () => _buildDropdownWithQuickAdd(
          label: 'Crop Category',
          value: controller.selectedCropCategory.value,
          items: controller.cropCategories,
          isLoading: controller.isLoadingCropCategories.value,
          onChanged: (val) => controller.selectedCropCategory.value = val,
          onQuickAdd: controller.showQuickAddCropCategory,
        ),
      ),
      const SizedBox(height: 14),
      Obx(
        () => _buildDropdownWithQuickAdd(
          label: 'Crop Name',
          isRequired: true,
          value: controller.selectedCrop.value,
          items: controller.cropTypes,
          isLoading: controller.isLoadingCropTypes.value,
          onChanged: (val) {
            controller.selectedCrop.value = val;
          },
          onQuickAdd: controller.showQuickAddCrop,
          errorText: controller.cropError.value,
        ),
      ),
      const SizedBox(height: 14),
      Obx(
        () => _buildDropdownWithQuickAdd(
          label: 'Crop Pattern',
          value: controller.selectedCropPattern.value,
          items: controller.cropPatterns,
          isLoading: controller.isLoadingCropPatterns.value,
          onChanged: (val) => controller.selectedCropPattern.value = val,
          onQuickAdd: controller.showQuickAddCropPattern,
        ),
      ),
      const SizedBox(height: 14),
      Obx(
        () => _buildTextField(
          label: 'Crop Area (Acres)',
          isRequired: true,
          controller: controller.acreageController,
          hint: !controller.isAcreageLimitReady.value
              ? 'Checking farm area...'
              : (controller.maxCropAcreage.value > 0
                    ? 'Maximum: ${controller.maxCropAcreage.value.toStringAsFixed(2)} acres'
                    : 'No acreage is available for a new crop'),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          errorText: controller.acreageError.value,
          onChanged: (v) => controller.validateAcreage(unallocated, v),
        ),
      ),
    ],
  );

  // ═══════════════════════════════════════════════════════════════════
  // SECTION 2 · PLANTING & ACREAGE
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildPlantingSection() => _buildSection(
    title: 'Planting Details',
    icon: Icons.grass_rounded,
    children: [
      Row(
        children: [
          Expanded(
            child: _buildDateField(
              label: 'Date of Sowing',
              controller: controller.sowingDateController,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Obx(
              () => _buildStringDropdown(
                label: 'Harvest Type',
                items: const ['single', 'multiple'],
                selectedItem: controller.selectedHarvestType.value,
                onChanged: (val) => controller.setHarvestType(val),
              ),
            ),
          ),
        ],
      ),

      // Obx(() {
      //   final isMultiple =
      //       controller.selectedHarvestType.value == 'multiple' ||
      //       controller.selectedHarvestType.value == 'Multiple Harvest';
      //   if (!isMultiple) return const SizedBox.shrink();
      //   return Padding(
      //     padding: const EdgeInsets.only(top: 14),
      //     child: Column(
      //       crossAxisAlignment: CrossAxisAlignment.start,
      //       children: [
      //         _buildTextField(
      //           label: 'Total Planned Flushes / Pickings',
      //           controller: controller.totalFlushesController,
      //           hint: 'e.g. 5',
      //           keyboardType: TextInputType.number,
      //           helperText:
      //               'Maximum harvest cycles / flushes allowed for this crop (1 - 50)',
      //         ),
      //       ],
      //     ),
      //   );
      // }),
    ],
  );

  // ═══════════════════════════════════════════════════════════════════
  // SECTION 4 · ADVANCED SPECS (Collapsible)
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildAdvancedSection() => Container(
    padding: const EdgeInsets.all(10),
    decoration: AppStyle.decoration,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.info.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.tune_rounded,
                size: 18,
                color: AppColors.info,
              ),
            ),
            const SizedBox(width: 6),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Advanced Details',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Crop area, variety, yield, GPS, and more',
                    style: TextStyle(
                      fontSize: 10,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Obx(
              () => Switch.adaptive(
                value: controller.hasAdvancedDetails.value,
                onChanged: (val) => controller.hasAdvancedDetails.value = val,
                activeTrackColor: AppColors.primary,
              ),
            ),
          ],
        ),

        Obx(
          () => controller.hasAdvancedDetails.value
              ? Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              label: 'Row Count',
                              controller: controller.rowCountController,
                              hint: 'e.g. 75',
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildTextField(
                              label: 'Plant Count',
                              controller: controller.plantCountController,
                              hint: 'e.g. 5000',
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: Obx(
                              () => _buildDropdownWithQuickAdd(
                                label: 'Crop Variety',
                                value: controller.selectedCropVariety.value,
                                items: controller.cropVarieties,
                                isLoading:
                                    controller.isLoadingCropVarieties.value,
                                onChanged: (val) =>
                                    controller.selectedCropVariety.value = val,
                                onQuickAdd: controller.showQuickAddCropVariety,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Obx(
                              () => _buildDropdownWithQuickAdd(
                                label: 'Crop Quality',
                                value: controller.selectedCropQuality.value,
                                items: controller.cropQualities,
                                isLoading:
                                    controller.isLoadingCropQualities.value,
                                onChanged: (val) =>
                                    controller.selectedCropQuality.value = val,
                                onQuickAdd: controller.showQuickAddCropQuality,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              label: 'Duration Min (Days)',
                              controller: controller.durationMinController,
                              hint: 'e.g. 80',
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildTextField(
                              label: 'Duration Max (Days)',
                              controller: controller.durationMaxController,
                              hint: 'e.g. 85',
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: _buildTextField(
                              label: 'Expected Yield',
                              controller: controller.expectedYieldController,
                              hint: 'e.g. 4',
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Obx(
                              () => _buildDropdownWithQuickAdd(
                                label: 'Yield Unit',
                                value: controller.selectedYieldUnit.value,
                                items: controller.yieldUnits,
                                isLoading: controller.isLoadingYieldUnits.value,
                                onChanged: (val) =>
                                    controller.selectedYieldUnit.value = val,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _buildTextField(
                        label: 'Cultivation Method',
                        controller: controller.methodController,
                        hint: 'e.g. Precision Drip, Organic, Hydroponics',
                      ),
                      const SizedBox(height: 10),
                      Obx(() => _buildSupervisorMultiSelect()),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              label: 'Seed Details',
                              controller: controller.seedDetailsController,
                              hint: 'Enter seed details',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildTextField(
                              label: 'Plant Spacing',
                              controller: controller.plantSpacingController,
                              hint: 'e.g. 4 x 2 feet',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              label: 'Sector Latitude',
                              controller: controller.cropLatitudeController,
                              hint: 'e.g. 11.23456',
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                    signed: true,
                                  ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildTextField(
                              label: 'Sector Longitude',
                              controller: controller.cropLongitudeController,
                              hint: 'e.g. 78.90123',
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                    signed: true,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            'Crop Boundary (Map Coordinates)',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Obx(() => _buildMapCoordinatesField()),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _buildDropdownWithQuickAdd(
                              label: 'Crop Variety',
                              value: controller.selectedCropVariety.value,
                              items: controller.cropVarieties,
                              isLoading:
                                  controller.isLoadingCropVarieties.value,
                              onChanged: (val) =>
                                  controller.selectedCropVariety.value = val,
                              onQuickAdd: controller.showQuickAddCropVariety,
                            ),
                          ),
                          // const SizedBox(width: 12),
                          // Expanded(
                          //   child: Obx(
                          //     () => _buildDropdownWithQuickAdd(
                          //       label: 'Crop Quality',
                          //       value: controller.selectedCropQuality.value,
                          //       items: controller.cropQualities,
                          //       isLoading: controller.isLoadingCropQualities.value,
                          //       onChanged: (val) => controller.selectedCropQuality.value = val,
                          //       onQuickAdd: controller.showQuickAddCropQuality,
                          //     ),
                          //   ),
                          // ),
                        ],
                      ),
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    ),
  );

  // ═══════════════════════════════════════════════════════════════════
  // SECTION 5 · NOTES & AUTOMATION
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildNotesSection() => Container(
    padding: const EdgeInsets.all(10),
    decoration: AppStyle.decoration,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.notes_rounded,
                size: 18,
                color: AppColors.warning,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Field Notes & Smart Scheduler',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _buildTextField(
          label: 'Crop Segment Notes',
          controller: controller.cropNotesController,
          hint:
              'Any specific instructions, hybrid seed notes, or soil conditions...',
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Obx(
                () => Switch.adaptive(
                  value: controller.autoGenerateTasks.value,
                  onChanged: (val) => controller.autoGenerateTasks.value = val,
                  activeTrackColor: AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Auto-Generate Task Milestones',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Populate checklist stages automatically from master crop blueprints',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  // ═══════════════════════════════════════════════════════════════════
  // SUBMIT BUTTON
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildSubmitButton() => Obx(() {
    final isInvalid = controller.isAcreageInvalid.value;
    final isBusy = controller.isSubmitting.value;

    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton.icon(
        onPressed: (isBusy || isInvalid)
            ? null
            : () => controller.submit(farmId, onCreated: onCreated),
        style: ElevatedButton.styleFrom(
          backgroundColor: isInvalid
              ? const Color(0xFFCBD5E1)
              : AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        icon: isBusy
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.check_circle_outline, size: 18),
        label: Obx(
          () => Text(
            controller.isSubmitting.value
                ? 'Allocating Acreage...'
                : (controller.isEditMode.value
                      ? 'Update Crop'
                      : 'Plant Crop & Allocate Land'),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.3,
            ),
          ),
        ),
      ),
    );
  });

  // ═══════════════════════════════════════════════════════════════════
  // SECTION CONTAINER HELPER
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) => Container(
    padding: const EdgeInsets.all(10),
    decoration: AppStyle.decoration,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              height: 16,
              width: 4,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ...children,
      ],
    ),
  );

  // ═══════════════════════════════════════════════════════════════════
  // MAP COORDINATES / GEO-MARKS PICKER (restricted to farm boundary)
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildMapCoordinatesField() {
    final hasMarks = controller.geoMarks.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: controller.pickLocation,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: hasMarks
                  ? AppColors.primary.withValues(alpha: 0.05)
                  : AppColors.background,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: hasMarks
                    ? AppColors.primary.withValues(alpha: 0.4)
                    : AppColors.border,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: hasMarks
                        ? AppColors.primary.withValues(alpha: 0.12)
                        : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    hasMarks ? Icons.check_circle_outline : Icons.map_outlined,
                    size: 18,
                    color: hasMarks ? AppColors.primary : AppColors.disable,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasMarks
                            ? 'Crop boundary marked (${controller.geoMarks.length} points)'
                            : 'Mark crop boundary inside the farm',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: hasMarks
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        hasMarks
                            ? '${_formatCoord(controller.geoMarks.first)} — tap to edit'
                            : 'Tap to open map & drop points inside the farm boundary',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: hasMarks ? AppColors.primary : AppColors.disable,
                ),
              ],
            ),
          ),
        ),
        if (controller.farmBoundary.isNotEmpty &&
            (hasMarks || controller.otherCropBoundaries.isNotEmpty)) ...[
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 160,
              width: double.infinity,
              child: _buildBoundaryPreview(),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildBoundaryPreview() {
    final cropPoints = controller.cropCoordinates.whereType<LatLng>().toList();
    final farmPoints = controller.farmBoundary.whereType<LatLng>().toList();
    final otherCrops = controller.otherCropBoundaries;
    final cameraPoints = farmPoints.isNotEmpty ? farmPoints : cropPoints;
    if (cameraPoints.isEmpty) return const SizedBox.shrink();

    // Sibling crops on this land — one distinct color each.
    final otherPolygons = <Polygon>{};
    for (var i = 0; i < otherCrops.length; i++) {
      final points = otherCrops[i];
      if (points.length < 3) continue;
      final color = AppColors.cropPalette[i % AppColors.cropPalette.length];
      otherPolygons.add(
        Polygon(
          polygonId: PolygonId('other_crop_$i'),
          points: points,
          fillColor: color.withValues(alpha: 0.10),
          strokeColor: color,
          strokeWidth: 2,
          geodesic: true,
        ),
      );
    }

    return SafeGoogleMap(
      mapBuilder: (context, mapKey) => GoogleMap(
        key: mapKey,
        mapType: MapType.satellite,
        initialCameraPosition: CameraPosition(
          target: cameraPoints.first,
          zoom: 16,
        ),
        polygons: {
          if (farmPoints.length > 2)
            Polygon(
              polygonId: const PolygonId('farm_boundary'),
              points: farmPoints,
              fillColor: Colors.green.withValues(alpha: 0.10),
              strokeColor: Colors.green,
              strokeWidth: 2,
              geodesic: true,
            ),
          if (cropPoints.length > 2)
            Polygon(
              polygonId: const PolygonId('crop_boundary'),
              points: cropPoints,
              fillColor: AppColors.primary.withValues(alpha: 0.18),
              strokeColor: AppColors.primary,
              strokeWidth: 3,
              geodesic: true,
            ),
          ...otherPolygons,
        },
        markers: {
          if (cropPoints.isNotEmpty)
            Marker(
              markerId: const MarkerId('crop_start'),
              position: cropPoints.first,
            ),
        },
        onMapCreated: (mapController) {
          final lats = cameraPoints.map((p) => p.latitude).toList();
          final lngs = cameraPoints.map((p) => p.longitude).toList();
          final southwest = LatLng(lats.reduce(min), lngs.reduce(min));
          final northeast = LatLng(lats.reduce(max), lngs.reduce(max));
          mapController.animateCamera(
            CameraUpdate.newLatLngBounds(
              LatLngBounds(southwest: southwest, northeast: northeast),
              40,
            ),
          );
        },
        myLocationEnabled: true,
        myLocationButtonEnabled: false,
        zoomControlsEnabled: false,
        onTap: (_) => controller.pickLocation(),
      ),
    );
  }

  String _formatCoord(dynamic point) {
    try {
      final lat = (point[0] as num).toDouble();
      final lng = (point[1] as num).toDouble();
      return '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}';
    } catch (_) {
      return point.toString();
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // FIELD BUILDERS
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    String? errorText,
    String? helperText,
    void Function(String)? onChanged,
    bool isRequired = false,
  }) {
    final hasError = errorText != null && errorText.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InputfiledLableText(label, isRequired: isRequired),
        const SizedBox(height: 5),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          onChanged: onChanged,
          style: TextStyle(
            fontSize: 13,
            color: hasError ? AppColors.danger : AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: hint,
            helperText: helperText,
            helperStyle: const TextStyle(
              color: AppColors.disable,
              fontSize: 10,
            ),
            hintStyle: const TextStyle(color: AppColors.disable, fontSize: 13),
            errorText: hasError ? errorText : null,
            errorStyle: const TextStyle(color: AppColors.danger, fontSize: 11),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 11,
            ),
            fillColor: AppColors.background,
            filled: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: hasError ? AppColors.danger : AppColors.border,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: hasError ? AppColors.danger : AppColors.border,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: hasError ? AppColors.danger : AppColors.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownWithQuickAdd({
    required String label,
    required AppDropdownItem? value,
    required List<AppDropdownItem> items,
    required bool isLoading,
    required void Function(AppDropdownItem?) onChanged,
    VoidCallback? onQuickAdd,
    String? errorText,
    bool isRequired = false,
  }) {
    final hasError = errorText != null && errorText.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            InputfiledLableText(label, isRequired: isRequired),
            if (onQuickAdd != null)
              GestureDetector(
                onTap: onQuickAdd,
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.add_circle_outline,
                      size: 12,
                      color: AppColors.primary,
                    ),
                    SizedBox(width: 3),
                    Text(
                      'Quick Add',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 5),
        SearchableDropdown<AppDropdownItem>(
          value: value,
          displayItem: (item) => item.name,
          hint: isLoading
              ? const Text(
                  'Loading...',
                  style: TextStyle(fontSize: 13, color: AppColors.disable),
                )
              : const Text(
                  'Select',
                  style: TextStyle(fontSize: 13, color: AppColors.disable),
                ),
          items: items
              .map(
                (item) => DropdownMenuItem<AppDropdownItem>(
                  value: item,
                  child: Text(
                    item.name,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          onChanged: isLoading ? null : onChanged,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.background,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: hasError ? AppColors.danger : AppColors.border,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: hasError ? AppColors.danger : AppColors.border,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: hasError ? AppColors.danger : AppColors.border,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSupervisorMultiSelect() {
    final selected = controller.selectedSupervisors;
    final label = selected.isEmpty
        ? 'Select managers'
        : selected.map((item) => item.name).join(', ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Supervisor / Manager',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 5),
        InkWell(
          onTap: controller.isLoadingSupervisors.value
              ? null
              : _showSupervisorSelector,
          borderRadius: BorderRadius.circular(8),
          child: InputDecorator(
            decoration: InputDecoration(
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 13,
              ),
              suffixIcon: const Icon(Icons.arrow_drop_down),
            ),
            child: Text(
              controller.isLoadingSupervisors.value ? 'Loading...' : label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                color: selected.isEmpty
                    ? AppColors.disable
                    : AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showSupervisorSelector() async {
    final selectedIds = controller.selectedSupervisors
        .map((item) => item.id)
        .toSet();
    await showModalBottomSheet<void>(
      context: Get.context!,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Assign Supervisors / Managers',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: controller.supervisors
                        .map(
                          (manager) => CheckboxListTile(
                            value: selectedIds.contains(manager.id),
                            title: Text(manager.name),
                            onChanged: (checked) {
                              setSheetState(() {
                                if (checked == true) {
                                  selectedIds.add(manager.id);
                                } else {
                                  selectedIds.remove(manager.id);
                                }
                              });
                            },
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      controller.selectedSupervisors.assignAll(
                        controller.supervisors.where(
                          (manager) => selectedIds.contains(manager.id),
                        ),
                      );
                      controller.selectedSupervisor.value =
                          controller.selectedSupervisors.isEmpty
                          ? null
                          : controller.selectedSupervisors.first;
                      Navigator.pop(sheetContext);
                    },
                    child: Text('Use ${selectedIds.length} manager(s)'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDateField({
    required String label,
    required TextEditingController controller,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        ),
      ),
      const SizedBox(height: 5),
      TextFormField(
        controller: controller,
        readOnly: true,
        style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
        onTap: () async {
          final date = await showDatePicker(
            context: Get.context!,
            initialDate: DateTime.now(),
            firstDate: DateTime(2020),
            lastDate: DateTime(2030),
          );
          if (date != null) {
            controller.text = DateFormat('yyyy-MM-dd').format(date);
          }
        },
        decoration: InputDecoration(
          hintText: 'Select date',
          hintStyle: const TextStyle(color: AppColors.disable, fontSize: 13),
          isDense: true,
          suffixIcon: const Icon(
            Icons.calendar_today_outlined,
            size: 16,
            color: AppColors.textSecondary,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 11,
          ),
          fillColor: AppColors.background,
          filled: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.primary),
          ),
        ),
      ),
    ],
  );
  Widget _buildStringDropdown({
    required String label,
    required List<String> items,
    required String? selectedItem,
    required ValueChanged<String?> onChanged,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        ),
      ),
      const SizedBox(height: 5),
      SearchableDropdown<String>(
        value: selectedItem,
        displayItem: (item) => item,
        hint: const Text(
          'Select Option',
          style: TextStyle(fontSize: 13, color: AppColors.disable),
        ),
        items: items
            .map(
              (item) => DropdownMenuItem<String>(
                value: item,
                child: Text(
                  item,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            )
            .toList(),
        onChanged: onChanged,
        decoration: InputDecoration(
          filled: true,
          fillColor: AppColors.background,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
        ),
      ),
    ],
  );
}
